# Where Anchor+ keeps its data, and DATABASE_URL from the PG_* settings.
# Sourced by the entrypoint and by the commands an admin runs with
# `docker exec`, which don't see the variables the entrypoint exports.
: "${PG_HOST:=}"
: "${PG_PORT:=5432}"
: "${PG_USER:=anchor}"
: "${PG_PASSWORD:=password}"
: "${PG_DATABASE:=anchor}"

DATA_DIR="${DATA_DIR:-/data}"
# Earlier versions kept the database and the sign-in secret in /data even
# with another DATA_DIR; an install that has them there keeps them there.
STATE_DIR="$DATA_DIR"
if [ -s /data/postgres/PG_VERSION ] || [ -s /data/.jwt_secret ]; then
  STATE_DIR=/data
fi
PGDATA="${PGDATA:-$STATE_DIR/postgres}"
JWT_SECRET_FILE="$STATE_DIR/.jwt_secret"
# The dumps made before a migration
BACKUP_DIR="$STATE_DIR/backups"
# While `restore` runs, the server is stopped on purpose
RESTORE_STAGE="$DATA_DIR/.anchor-restore"
export DATA_DIR PGDATA

# Decide embedded vs external based on PG_HOST
if [ -z "$PG_HOST" ]; then
  USE_EMBEDDED_POSTGRES=1
  DB_HOST=127.0.0.1
else
  USE_EMBEDDED_POSTGRES=0
  DB_HOST="$PG_HOST"
fi

# User, password and database URL-encoded, so they may hold any character
# (a %XX that's already there is kept as it is)
DATABASE_URL=$(PG_USER="$PG_USER" PG_PASSWORD="$PG_PASSWORD" PG_DATABASE="$PG_DATABASE" \
  DB_HOST="$DB_HOST" PG_PORT="$PG_PORT" /usr/local/bin/node -p '
  const encoded = (name) =>
    process.env[name].replace(/%(?![0-9a-f]{2})|[^\w.~%-]/giu, encodeURIComponent);
  const { DB_HOST, PG_PORT } = process.env;
  `postgresql://${encoded("PG_USER")}:${encoded("PG_PASSWORD")}@${DB_HOST}:${PG_PORT}/${encoded("PG_DATABASE")}`
')
export DATABASE_URL

# For the commands run with `docker exec`, which start as root: run as the
# user the server runs as, so the files they write stay the server's.
#   run_as_server_user "$0" "$@"
run_as_server_user() {
  if [ "$(id -u)" = 0 ] && [ "$(stat -c %u /proc/1)" != 0 ]; then
    exec su-exec "$(stat -c %u:%g /proc/1)" "$@"
  fi
}
