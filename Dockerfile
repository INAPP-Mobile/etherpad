# Etherpad — Railway wrapper
#
# Upstream: ether/etherpad-lite v3.3.24 (Apache-2.0), 18,653 stars.
# Real-time collaborative document editor: every keystroke attributed,
# every revision preserved, timeslider history, chat, plugins, full
# data export. The template ships two services from this repo: the
# Etherpad app and a PostgreSQL 16 companion (see postgres/Dockerfile),
# matching upstream's own docker-compose shape.
#
# Pin: manifest-list digest for the 3.3.24 tag (amd64 image
# sha256:567e2d6d5c5b6a13c3303d09b0382ae7968b35a7089c645abb71b5e31c20bf47,
# arm64 sha256:76e827cc716c4fc2e45157d6a34c1aa126bea1eeab424636a88fb59e387cc901).
# Digest-only FROM (no tag): Railpack fails to detect a Dockerfile whose
# FROM carries both a tag and a digest, so the digest-only form is
# required for redeploys to keep building (proven 2026-11-05, TimeTagger).
#
# PORT: settings.json.docker maps "port" from the PORT env var
# ("${PORT:9001}"), so Railway's injected PORT is honored natively,
# never hardcoded. The domain must target that same injected port.
#
# Public URL: PUBLIC_URL, SSO_ISSUER and ADMIN_REDIRECT are derived
# from the live RAILWAY_PUBLIC_DOMAIN in the entrypoint on every boot
# (the Spliit/Grist lesson — the first boot may run before any domain
# attaches, and deriving every boot picks it up later). Etherpad v3's
# default authenticationMethod is the built-in SSO/OIDC provider, whose
# issuer + admin redirect must match the public origin or admin login
# breaks behind Railway's TLS edge. TRUST_PROXY is baked true for the
# same reason.
#
# Database: DB_TYPE=postgres (upstream compose shape; the dirty file DB
# is not used). DB_HOST / DB_PASS arrive as single-ref companion
# variables (${{postgres.RAILWAY_PRIVATE_DOMAIN}} /
# ${{postgres.POSTGRES_PASSWORD}}); user/db/port are baked here —
# never several ${{...}} refs inside one variable value (Spliit/Huginn
# pattern; ${{postgres.DATABASE_URL}} resolves EMPTY for image-wrapped
# companions, proven 2026-11-21, Huginn).
#
# Secrets: ADMIN_PASSWORD comes from the generated deploy-form field
# (${{secret(16)}}) — it is the password for the built-in "admin" user
# (settings users.admin). The OIDC client secret (ADMIN_SECRET,
# upstream default the literal "admin") and the OIDC cookie key are
# derived from it in the entrypoint, so the form stays at one field
# and no upstream default secret ships.
#
# Access model: pads are public-by-link by default (upstream model,
# REQUIRE_AUTHENTICATION=false) — anyone with a pad URL can edit.
# SHOW_RECENT_PADS is baked false so pad names are not listed on the
# homepage. Deployers who want a private instance set
# REQUIRE_AUTHENTICATION=true (and USER_PASSWORD for the shared
# non-admin "user" account) as service variables.
#
# Privacy: ENABLE_METRICS and PRIVACY_UPDATE_CHECK are baked false —
# a template deploy should not phone home on the deployer's behalf.
#
# Persistence: pads/authors/revisions live in PostgreSQL. The app
# service volume mounts at src/plugin_packages (upstream compose
# layout) so plugins installed from the admin UI survive redeploys.
# The wrapper runs as root (upstream compose also runs user 0:0) so
# the root-owned Railway volume is writable.
#
# Healthcheck is "/health" — upstream's own probe (its Docker
# HEALTHCHECK greps it for pass/ok/up), unauthenticated on the main
# port. No Docker HEALTHCHECK here: Railway's external
# healthcheckPath is the probe, and the upstream one hardcodes 9001.

# Etherpad v3.3.24
FROM docker.io/etherpad/etherpad@sha256:6292d5a7a19d713eddfba62da999c901147653355606c2044622174f172d2bc8

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/etherpad"

USER root

ENV DB_TYPE=postgres \
    DB_PORT=5432 \
    DB_NAME=etherpad \
    DB_USER=etherpad \
    TRUST_PROXY=true \
    SHOW_RECENT_PADS=false \
    REQUIRE_AUTHENTICATION=false \
    ENABLE_METRICS=false \
    PRIVACY_UPDATE_CHECK=false

COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 9001

ENTRYPOINT ["/railway-entrypoint.sh"]
