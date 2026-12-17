#!/bin/sh
set -eu

# =============================================================================
# Anchor+ Docker Entrypoint
# =============================================================================
# Gives the data to the postgres user and goes on as that user, starts the
# embedded Postgres (if enabled), runs database migrations, then runs the
# server. The container stops when Postgres or the server stops (a restart
# policy then starts it again); on stop, the server goes first and Postgres
# last.
# =============================================================================

log() {
  echo "[anchor] $*"
}

# -----------------------------------------------------------------------------
# Environment defaults
# -----------------------------------------------------------------------------
. /app/anchor-env.sh

# Generate JWT_SECRET if not provided (kept with the data, for consistency)
if [ -z "${JWT_SECRET:-}" ]; then
  if [ ! -s "$JWT_SECRET_FILE" ]; then
    mkdir -p "$STATE_DIR"
    (umask 077 && head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$JWT_SECRET_FILE")
    log "Generated new JWT_SECRET"
  fi
  JWT_SECRET=$(cat "$JWT_SECRET_FILE")
fi
export JWT_SECRET

# -----------------------------------------------------------------------------
# Drop root
# -----------------------------------------------------------------------------
# Started as root (no `user:`), the data goes to the postgres user (uid 70)
# and everything runs as that user. Where the owner can't be changed (a
# network share, say), the server runs as root and only Postgres as postgres.
AS_POSTGRES=""
if [ "$(id -u)" = 0 ]; then
  mkdir -p "$DATA_DIR/uploads" "$STATE_DIR"
  set -- "$DATA_DIR"
  [ "$STATE_DIR" = "$DATA_DIR" ] || set -- "$@" "$STATE_DIR"
  find "$@" ! -user postgres -exec chown -h postgres:postgres {} + 2>/dev/null || true

  if [ "$USE_EMBEDDED_POSTGRES" = "1" ]; then
    mkdir -p "$PGDATA"
    find "$PGDATA" ! -user postgres -exec chown -h postgres:postgres {} +
  fi

  # A CA file mounted for root only, for the server's calls out (OIDC, ...)
  if [ -r "${NODE_EXTRA_CA_CERTS:-}" ] && [ -w /tmp ]; then
    install -m 644 "$NODE_EXTRA_CA_CERTS" /tmp/extra-ca.crt
    export NODE_EXTRA_CA_CERTS=/tmp/extra-ca.crt
  fi

  if [ -z "$(find "$@" ! -user postgres | head -n 1)" ]; then
    exec su-exec postgres "$0"
  fi

  log "WARNING: could not make the postgres user the owner of $*, so Anchor+ runs as root. Set 'user:' to the folder's owner to avoid this."
  AS_POSTGRES="su-exec postgres"
fi

# A `restore` that didn't finish leaves its files behind
rm -rf "$RESTORE_STAGE"

# -----------------------------------------------------------------------------
# Processes
# -----------------------------------------------------------------------------
POSTGRES_PID=""
SERVER_PID=""

stop_services() {
  trap '' TERM INT
  log "Stopping services..."
  if [ -n "$SERVER_PID" ]; then
    kill -TERM "$SERVER_PID" 2>/dev/null || true
    # It gets a few seconds, e.g. to end open sync streams
    (sleep 5 && kill -KILL "$SERVER_PID") >/dev/null 2>&1 &
    killer=$!
    wait "$SERVER_PID" || true
    kill "$killer" 2>/dev/null || true
  fi
  if [ -n "$POSTGRES_PID" ]; then
    # SIGINT is Postgres' fast shutdown
    kill -INT "$POSTGRES_PID" 2>/dev/null || true
    wait "$POSTGRES_PID" || true
  fi
}

trap stop_services EXIT
trap 'exit 0' TERM INT

running() {
  [ -n "$1" ] && kill -0 "$1" 2>/dev/null
}

if [ "$USE_EMBEDDED_POSTGRES" = "1" ]; then
  log "Using embedded Postgres in $PGDATA"
else
  log "Using external Postgres: ${PG_HOST}:${PG_PORT}"
fi

# -----------------------------------------------------------------------------
# Start embedded Postgres (if no PG_HOST provided)
# -----------------------------------------------------------------------------
if [ "$USE_EMBEDDED_POSTGRES" = "1" ]; then
  log "Starting embedded Postgres..."

  # A newer Postgres can't open an older one's files. Say so plainly,
  # rather than leaving Postgres to fail on them (they're left untouched).
  if [ -f "$PGDATA/PG_VERSION" ] && [ "$(cat "$PGDATA/PG_VERSION")" != "${PG_MAJOR}" ]; then
    log "ERROR: the database in $PGDATA is from Postgres $(cat "$PGDATA/PG_VERSION"), this image has Postgres ${PG_MAJOR}"
    log "Go back to the previous image, make a backup, then restore it on this one"
    exit 1
  fi

  # A new database, set up as the postgres image's entrypoint did before:
  # PG_USER as the superuser with PG_PASSWORD, password logins from other
  # hosts, and the PG_DATABASE database.
  if [ ! -s "$PGDATA/PG_VERSION" ]; then
    log "Creating the database..."
    mkdir -p "$PGDATA"
    # initdb needs a name for the user it runs as, which the uid a custom
    # `user:` gives may not have
    if ! id -un >/dev/null 2>&1; then
      echo "anchor:x:$(id -u):$(id -g)::/tmp:/bin/sh" > /tmp/passwd
      echo "anchor:x:$(id -g):" > /tmp/group
      export LD_PRELOAD=libnss_wrapper.so NSS_WRAPPER_PASSWD=/tmp/passwd NSS_WRAPPER_GROUP=/tmp/group
    fi
    pwfile=$(mktemp)
    printf '%s\n' "$PG_PASSWORD" > "$pwfile"
    [ -z "$AS_POSTGRES" ] || chown postgres "$pwfile"
    $AS_POSTGRES initdb --username="$PG_USER" --pwfile="$pwfile" >/dev/null
    rm -f "$pwfile"
    printf '\nhost all all all scram-sha-256\n' >> "$PGDATA/pg_hba.conf"
    printf 'CREATE DATABASE "%s"\n' "$(printf '%s' "$PG_DATABASE" | sed 's/"/""/g')" |
      $AS_POSTGRES postgres --single -D "$PGDATA" postgres >/dev/null
    unset LD_PRELOAD NSS_WRAPPER_PASSWD NSS_WRAPPER_GROUP
  fi
  chmod 700 "$PGDATA"

  # TCP only: no socket in /run/postgresql, which a custom `user:` or a
  # read-only container can't write to
  $AS_POSTGRES postgres \
    -c listen_addresses=127.0.0.1 \
    -c unix_socket_directories= \
    -p "${PG_PORT}" &
  POSTGRES_PID=$!

  log "Waiting for Postgres..."
  until pg_isready -h 127.0.0.1 -p "${PG_PORT}" -U "${PG_USER}" -d "${PG_DATABASE}" >/dev/null 2>&1; do
    if ! running "$POSTGRES_PID"; then
      log "ERROR: Postgres stopped while starting"
      exit 1
    fi
    sleep 1
  done
  log "Postgres ready"
fi

# -----------------------------------------------------------------------------
# Run database migrations
# -----------------------------------------------------------------------------
cd /app/server

# Before a release changes the database, dump it to the backups folder, so a
# migration that goes wrong can't take notes with it. The last 3 are kept.
# A fresh database (no migrations table yet) has nothing to save.
pending_migrations() {
  applied=$(psql "$DATABASE_URL" -Atq -c "SELECT migration_name FROM _prisma_migrations WHERE finished_at IS NOT NULL AND rolled_back_at IS NULL" 2>/dev/null) || return 1
  for dir in prisma/migrations/*/; do
    printf '%s\n' "$applied" | grep -qx "$(basename "$dir")" || return 0
  done
  return 1
}
if pending_migrations; then
  dump="$BACKUP_DIR/before-migration-$(date -u +%Y%m%dT%H%M%SZ).dump"
  log "Saving the database to $dump before migrating..."
  mkdir -p "$BACKUP_DIR"
  chmod 700 "$BACKUP_DIR"
  if ! pg_dump --format=custom --no-owner --no-privileges --file="$dump.partial" "$DATABASE_URL"; then
    rm -f "$dump.partial"
    log "ERROR: could not save the database, so it wasn't migrated"
    exit 1
  fi
  mv "$dump.partial" "$dump"
  ls -1 "$BACKUP_DIR"/before-migration-*.dump | sort -r | tail -n +4 | xargs -r rm -f
fi

log "Running migrations..."
./node_modules/.bin/prisma migrate deploy

# -----------------------------------------------------------------------------
# Run the server (API and web app)
# -----------------------------------------------------------------------------
# This shell stays PID 1, so that on `docker stop` (and so on every
# `docker compose up --force-recreate`) it stops the server first, then shuts
# Postgres down cleanly (stop_services above).
log "Starting the server..."
PORT=3000 NODE_ENV=production /usr/local/bin/node /app/server/dist/src/main &
SERVER_PID=$!

while :; do
  # `restore` stops the server and Postgres while it replaces the data
  if [ ! -d "$RESTORE_STAGE" ]; then
    if ! running "$SERVER_PID"; then
      log "ERROR: the server stopped"
      exit 1
    fi
    if [ -n "$POSTGRES_PID" ] && ! running "$POSTGRES_PID"; then
      log "ERROR: Postgres stopped"
      exit 1
    fi
  fi
  sleep 1 &
  wait $! || true
done
