# Etherpad

Etherpad is the real-time collaborative editor where authorship is the default: every keystroke is attributed to its author in colour, every revision is preserved, and the timeslider scrubs the full history character by character. Chat, plugins, and full data export are built in — and it runs on your server, under your control.

![Etherpad editor](assets/etherpad-editor.png)
*Editor screenshot from the upstream README ([ether/etherpad-lite](https://github.com/ether/etherpad-lite), Apache-2.0).*

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/etherpad-3?utm_campaign=etherpad)

## Source Repository

[https://github.com/INAPP-Mobile/etherpad](https://github.com/INAPP-Mobile/etherpad)

## Deploy and Host

One click deploys Etherpad v3.3.24 as two services: the app (upstream image pinned by digest) and a PostgreSQL 16 companion for pads, authors, and revisions, plus a volume for admin-installed plugins. The deploy form has one field: the admin password, generated for you.

Open the public URL and create a pad — pads are public-by-link by default (anyone with the URL can edit), and recent pads are not listed on the homepage. The admin UI lives at `/admin` (username `admin`, the generated password). For a private instance, set `REQUIRE_AUTHENTICATION=true` and `USER_PASSWORD` for the shared non-admin account.

## Why Deploy

- **Authorship by default** — author colours, per-author history, and a timeslider over every revision; built for documents where who wrote what matters.
- **Your server, your data** — Apache-2.0, no telemetry in this template (metrics and update checks are baked off), full data export built in.
- **Pinned and verified** — upstream image pinned by digest (not `:latest`), generated admin password, PostgreSQL storage instead of the default file DB, and e2e-tested on the real one-click install path.

## Common Use Cases

- **Team drafting** — meeting notes, specs, and announcements edited together in real time, with chat beside the text.
- **Classrooms and workshops** — one pad per group, no accounts needed for participants.
- **Newsrooms and public sector** — collaborative drafting where authorship and history are the record.
- **Plugin-extended editing** — install plugins (comments, markdown, embedded media, WebRTC) from the admin UI; they persist on the volume.

## Configuration

Every variable the deployment consumes. Only `ADMIN_PASSWORD` appears on the deploy form; the rest are baked into the wrapper image, auto-wired from the companion, or derived at boot.

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | `${{secret(16)}}` | Password for the built-in `admin` user at `/admin`. Generated once — keep it safe. |
| `DB_HOST` / `DB_PASS` | `${{postgres.*}}` | Auto-wired from the PostgreSQL companion over the private network. |
| `PUBLIC_URL` / `SSO_ISSUER` / `ADMIN_REDIRECT` | `https://${{RAILWAY_PUBLIC_DOMAIN}}` | Derived at boot; Etherpad v3 admin login runs through its built-in OIDC provider, whose issuer must match the public origin. |
| `TRUST_PROXY` | `true` | Trust Railway's edge proxy for scheme/host. |
| `SHOW_RECENT_PADS` | `false` | Pad names are not listed on the homepage. |
| `REQUIRE_AUTHENTICATION` | `false` | Pads are public-by-link. Set `true` (plus `USER_PASSWORD`) for a private instance. |
| `USER_PASSWORD` | *(unset)* | Password for the shared non-admin `user` account; only created when set. |
| `TITLE` | `Etherpad` | Instance title shown in the UI. |
| `ENABLE_METRICS` / `PRIVACY_UPDATE_CHECK` | `false` | No metrics endpoint, no update phone-home. |

Baked internals: `DB_TYPE=postgres`, `DB_NAME`/`DB_USER=etherpad`, `DB_PORT=5432`; the OIDC client secret and cookie key are derived from `ADMIN_PASSWORD` at boot (no upstream default secret ships); plugins persist on the volume at `/opt/etherpad-lite/src/plugin_packages`.

### Deployment Dependencies

- **Runtime:** Node.js 24 (Alpine) app + PostgreSQL 16 companion.
- **Plan:** Hobby or above; two services, two 1 GB volumes.
- **Port:** Railway's injected `$PORT` (honored natively via settings substitution).
- **Persistence:** PostgreSQL volume (pads/authors/revisions) + app volume (installed plugins).
- **Healthcheck:** upstream's own `GET /health` (unauthenticated).
- **Upstream:** [ether/etherpad-lite](https://github.com/ether/etherpad-lite) v3.3.24, Apache-2.0.
