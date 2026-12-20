FROM node:26-alpine@sha256:86e5f875d14818ce8131f24a3e8936c20694140045b8f03b645e60534852424e AS base

# pnpm from its official image
COPY --from=ghcr.io/pnpm/pnpm:12.23.0-alpine /opt/pnpm /opt/pnpm
RUN for bin in pnpm pn pnpx pnx; do ln -s "/opt/pnpm/$bin" "/usr/local/bin/$bin"; done

# Some native Node modules on Alpine need libc compatibility
RUN apk add --no-cache libc6-compat

#
# Server build
#
FROM base AS server_deps
WORKDIR /app/server
COPY server/package.json server/pnpm-lock.yaml server/pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# Production-only server deps (for smaller runtime image)
FROM server_deps AS server_prod_deps
RUN pnpm prune --prod
# Drop what those packages ship but the server never loads (browser builds,
# other databases' engines): about 200 MB unpacked.
COPY server/scripts/prune-runtime.sh ./scripts/prune-runtime.sh
RUN sh scripts/prune-runtime.sh

FROM base AS server_builder
WORKDIR /app/server
COPY --from=server_deps /app/server/node_modules ./node_modules
COPY server/ ./

# Generate Prisma client and build Nest
RUN pnpm prisma generate
RUN pnpm build

# Ensure Prisma client artifacts are available alongside compiled JS output.
# (Nest build may not copy generated JS assets by default.)
RUN if [ -d src/generated ]; then mkdir -p dist/src && cp -R src/generated dist/src/; fi

#
# Web build
#
FROM base AS web_deps
WORKDIR /app/web
COPY web/package.json web/pnpm-lock.yaml web/pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

FROM base AS web_builder
WORKDIR /app/web
COPY --from=web_deps /app/web/node_modules ./node_modules
COPY web/ ./

ENV NEXT_TELEMETRY_DISABLED=1
# The Anchor+ release the web app shows in Settings › About.
ARG ANCHOR_VERSION=
ENV ANCHOR_VERSION=$ANCHOR_VERSION
RUN pnpm build
# Brotli and gzip copies of the text files, which the server hands out to
# browsers that take them (a quarter of the bytes on a first visit).
RUN node scripts/precompress.mjs out

#
# Runtime image (single container: Postgres + the server, which also serves
# the web app)
#
# Plain Alpine with Postgres from apk, not the postgres image: that one
# declares a VOLUME for its own data directory, which Docker would create
# (empty, anonymous) for every container, since Anchor+ keeps the database in
# /data/postgres. A Dockerfile can't drop an inherited VOLUME.
FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS runner
WORKDIR /app

ENV NODE_ENV=production
# The database is in DATA_DIR/postgres (see docker/anchor-env.sh). Postgres
# listens on 127.0.0.1 only, with no socket, so that's where psql goes.
ENV PGHOST=127.0.0.1
# The entrypoint refuses a database from another major version.
ENV PG_MAJOR=18
# As in the postgres image, so a new database gets the same encoding (UTF8)
# and locale as the ones it made.
ENV LANG=en_US.utf8

# Node from the build stages (same Alpine/musl family)
COPY --from=base /usr/local/bin/node /usr/local/bin/node

# Postgres 18 (its package adds the postgres user with uid and gid 70, as in
# the postgres image, so existing data keeps its owner), su-exec to run
# everything as that user, nss_wrapper for initdb under a `user:` that has
# no name. The health check uses busybox's wget.
# Upgrading first takes Alpine's fixes ahead of the base image's next
# rebuild; CI passes a new day each day so the build cache doesn't keep an
# old upgrade.
ARG APK_UPGRADE_DAY
RUN apk upgrade --no-cache \
  && apk add --no-cache postgresql18 postgresql18-client su-exec tzdata \
    nss_wrapper libstdc++ libatomic libc6-compat \
  && [ "$(id -u postgres):$(id -g postgres)" = "70:70" ]

# Server runtime files
COPY --from=server_builder /app/server/dist ./server/dist
COPY --from=server_prod_deps /app/server/node_modules ./server/node_modules
COPY --from=server_builder /app/server/prisma ./server/prisma
COPY --from=server_builder /app/server/package.json ./server/package.json
COPY --from=server_builder /app/server/prisma.config.ts ./server/prisma.config.ts

# The web app: a static build the server hands out itself (no Next.js server)
COPY --from=web_builder /app/web/out ./web
ENV WEB_DIR=/app/web

COPY docker/docker-entrypoint.sh /app/docker-entrypoint.sh
COPY docker/anchor-env.sh /app/anchor-env.sh
# `docker exec -it anchor-plus reset-password <email>` for a locked-out account
COPY docker/reset-password /usr/local/bin/reset-password
# `docker compose exec -T anchor-plus backup > anchor-backup.tar`, and `restore <`
COPY docker/backup /usr/local/bin/backup
COPY docker/restore /usr/local/bin/restore
RUN chmod +x /app/docker-entrypoint.sh /usr/local/bin/reset-password \
  /usr/local/bin/backup /usr/local/bin/restore

# The image's own name, for /api/health: the apps offer release candidates
# only to servers running ghcr.io/<owner>/anchor-plus:preview. Last, so a
# preview image shares every other layer with the release's.
ARG ANCHOR_IMAGE=
ENV ANCHOR_IMAGE=$ANCHOR_IMAGE

VOLUME ["/data"]

EXPOSE 3000

# Validates the server, which serves the web app and /api, and the database.
# Checked every 2s while starting (Docker 25 and later), so it's healthy soon.
HEALTHCHECK --interval=30s --timeout=10s --retries=3 --start-period=2m --start-interval=2s \
  CMD wget -q -Y off -O /dev/null http://127.0.0.1:3000/api/health/ready || exit 1

ENTRYPOINT ["/app/docker-entrypoint.sh"]