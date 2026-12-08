#!/bin/sh
# Railway entrypoint for Etherpad: derive public URL / SSO origin and
# OIDC secrets from the live Railway environment, then exec the
# upstream server exactly as the image's CMD does
# (cd src && node --require tsx/cjs node/server.ts).
#
# - PUBLIC_URL / SSO_ISSUER / ADMIN_REDIRECT: re-derived from
#   RAILWAY_PUBLIC_DOMAIN on every boot (first boot may precede the
#   domain attach). Etherpad v3 admin login runs through its built-in
#   OIDC provider; a mismatched issuer/redirect breaks it behind
#   Railway's TLS edge.
# - ADMIN_SECRET / USER_SECRET / OIDC_COOKIE_KEY: derived from the generated
#   ADMIN_PASSWORD so no upstream default ("admin") ships and the
#   deploy form stays at one generated field.
# - DB_HOST / DB_PASS: single-ref companion variables; user/db/port
#   are baked in the Dockerfile. DEFAULT_PAD_TEXT is deliberately NOT
#   set (empty breaks upstream; settings.json carries the default).
set -e

: "${ADMIN_PASSWORD:?ADMIN_PASSWORD must be set (generated deploy-form field)}"
: "${DB_HOST:?DB_HOST (Postgres companion) is not set}"
: "${DB_PASS:?DB_PASS (Postgres companion) is not set}"

if [ -n "$RAILWAY_PUBLIC_DOMAIN" ]; then
  export PUBLIC_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
  export SSO_ISSUER="https://${RAILWAY_PUBLIC_DOMAIN}"
  export ADMIN_REDIRECT="https://${RAILWAY_PUBLIC_DOMAIN}/admin/"
fi

if [ -z "$ADMIN_SECRET" ]; then
  ADMIN_SECRET=$(printf 'etherpad-oidc:%s' "$ADMIN_PASSWORD" | sha256sum | cut -d' ' -f1)
  export ADMIN_SECRET
fi
if [ -z "$USER_SECRET" ]; then
  USER_SECRET=$(printf 'etherpad-user-oidc:%s' "$ADMIN_PASSWORD" | sha256sum | cut -d' ' -f1)
  export USER_SECRET
fi
if [ -z "$OIDC_COOKIE_KEY" ]; then
  OIDC_COOKIE_KEY=$(printf 'etherpad-cookie:%s' "$ADMIN_PASSWORD" | sha256sum | cut -d' ' -f1)
  export OIDC_COOKIE_KEY
fi

mkdir -p /opt/etherpad-lite/src/plugin_packages

echo "Etherpad booting: port=${PORT:-9001} domain=${RAILWAY_PUBLIC_DOMAIN:-localhost} db_host=${DB_HOST}"

cd /opt/etherpad-lite/src
exec node --require tsx/cjs node/server.ts
