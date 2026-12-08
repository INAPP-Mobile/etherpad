# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/etherpad-2?utm_campaign=etherpad)

![Etherpad editor](https://raw.githubusercontent.com/INAPP-Mobile/etherpad/main/assets/etherpad-editor.png)

Etherpad is the real-time collaborative editor where authorship is the default — every keystroke attributed in colour, every revision preserved, a timeslider over the full history. One click deploys it with PostgreSQL storage and a generated admin password.

## About Hosting

This template wraps the official upstream image (`etherpad/etherpad` v3.3.24), pinned by digest, with a PostgreSQL 16 companion — the same shape as upstream's own docker-compose, instead of the default file database.

What gets deployed:

- **Etherpad** — the app service, image pinned by digest, volume for admin-installed plugins
- **PostgreSQL 16** — companion service with its own volume (pads, authors, revisions)
- **One generated form field** — the admin password (`ADMIN_PASSWORD`); database wiring is automatic
- **Boot-derived wiring** — public URL and the built-in OIDC issuer are derived from `RAILWAY_PUBLIC_DOMAIN` on every boot, so admin login works behind Railway's TLS edge

Open the public URL and create a pad. Pads are public-by-link by default and recent pads are not listed on the homepage; the admin UI is at `/admin` (username `admin`). Set `REQUIRE_AUTHENTICATION=true` plus `USER_PASSWORD` for a private instance.

## Why Deploy

- **Authorship by default** — author colours, per-author history, and a timeslider over every revision, for documents where who wrote what matters.
- **Your server, your data** — Apache-2.0, metrics and update checks baked off, full data export built in.
- **Pinned and verified** — digest-pinned image, generated admin password (no upstream default secret), PostgreSQL storage, e2e-tested on the real one-click install path.

## Common Use Cases

- **Team drafting** — meeting notes, specs, and announcements edited together in real time, with chat beside the text.
- **Classrooms and workshops** — one pad per group, no participant accounts needed.
- **Newsrooms and public sector** — collaborative drafting where authorship and history are the record.
- **Plugin-extended editing** — comments, markdown, embedded media, and more from the admin UI; plugins persist on the volume.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Node.js 24 (Alpine) + PostgreSQL 16 |
| Plan | Hobby or above; two services, two 1 GB volumes |
| Port | Railway's injected `$PORT`, honored natively |
| Persistence | PostgreSQL volume (pads/revisions) + app volume (plugins) |
| Healthcheck | Upstream's own `GET /health` (unauthenticated) |
| Upstream | `ether/etherpad-lite` v3.3.24, Apache-2.0 |

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | `${{secret(16)}}` | Password for the built-in `admin` user at `/admin`. Generated once — keep it safe. |
| `DB_HOST` / `DB_PASS` | `${{postgres.*}}` | Auto-wired from the companion over the private network. |
| `PUBLIC_URL` / `SSO_ISSUER` | `https://${{RAILWAY_PUBLIC_DOMAIN}}` | Derived at boot; the built-in OIDC issuer must match the public origin. |
| `TRUST_PROXY` | `true` | Trust Railway's edge proxy for scheme/host. |
| `SHOW_RECENT_PADS` | `false` | Pad names are not listed on the homepage. |
| `REQUIRE_AUTHENTICATION` | `false` | Public-by-link pads. Set `true` plus `USER_PASSWORD` for a private instance. |
| `ENABLE_METRICS` / `PRIVACY_UPDATE_CHECK` | `false` | No metrics endpoint, no update phone-home. |

Baked internals: `DB_TYPE=postgres`, database/user `etherpad`; OIDC client secret and cookie key derived from `ADMIN_PASSWORD` at boot.

### Deployment Dependencies

- Etherpad source code and v3.3.24 release notes
- Official container image and self-hosting documentation
- Railway volumes for PostgreSQL data and installed plugins
