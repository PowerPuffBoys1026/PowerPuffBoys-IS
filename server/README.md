# ClassMate — Server (REST API)

Node.js + Express + PostgreSQL backend for the ClassMate app. Runs on
`http://localhost:3000`.

## Requirements
- Node.js 22 or newer
- PostgreSQL running on `localhost:5432` (or configure another connection in `.env`)

## Setup

```bash
cd server
npm install
copy .env.example .env    # Windows; then set JWT_SECRET and PGPASSWORD
npm run db:create         # creates the PostgreSQL database once
npm run db:init           # applies pending migrations (also runs on startup)
npm run seed              # optional: creates a demo account + sample data
npm run dev               # starts on http://localhost:3000 (auto-reload)
```

`JWT_SECRET` is required — the server refuses to start without it. Generate one with:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"
```

Browser origins allowed by CORS come from `CORS_ORIGIN` (comma-separated).
`POST /auth/register` and `POST /auth/login` are limited to 20 attempts per
15 minutes per IP.

The API applies pending SQL migrations from `server/migrations/` on startup.

Demo credentials created by `npm run seed`:

```
email:    demo@classmate.app
password: demo12345
```

## Scripts

| Command | What it does |
|---|---|
| `npm start` | Run the API |
| `npm run dev` | Run with auto-reload (`node --watch`) |
| `npm run seed` | Insert demo user, subjects, schedule and works |
| `npm run db:create` | Create the PostgreSQL database configured in `.env` |
| `npm run db:init` / `npm run migrate` | Apply pending migrations |
| `npm test` | Unit + API integration + database routine tests on throwaway databases |
| `npm run smoke` | End-to-end test on an isolated DB/port |
| `npm run mobile:config` | Print the LAN API URL, `dart-define` flag and firewall/CORS values for a phone |

`npm test` uses Node's built-in test runner. Unit tests cover validation and
time-zone helpers; API tests create and drop a temporary PostgreSQL database and
never touch application data. GitHub Actions runs both `npm test` and
`npm run smoke` against a PostgreSQL service on every push and pull request.
`test/stored-procedures.test.js` covers the routines in migration 005
(attendance summary, dashboard classes, due-soon works, attendance marking and
work status changes) including their ownership checks.

## API

Base URL `http://localhost:3000/api`.
Every route except `POST /auth/register` and `POST /auth/login` needs
`Authorization: Bearer <token>`.

| Method | Path | Notes |
|---|---|---|
| GET | `/health` | Liveness + database check (`503` when PostgreSQL is down) |
| GET | `/client-config` | Non-secret thresholds, enums and payload limits for clients |
| POST | `/auth/register` | `{ email, password (8–72), fullName, studentNo?, course? }` |
| POST | `/auth/login` | `{ email, password }` — rate limited |
| GET | `/auth/me` | Current user |
| GET/POST | `/subjects` | List / create |
| GET/PUT/DELETE | `/subjects/:id` | Read / update / delete |
| GET/POST | `/schedule` | `?day=0..6` filter; slot needs `subjectId, dayOfWeek, startTime, endTime` |
| PUT/DELETE | `/schedule/:id` | `endTime` must be later than `startTime` |
| GET/POST | `/attendance` | Mark `{ subjectId, slotId?, date, status }`; `slotId` must belong to the subject |
| GET | `/attendance/summary` | Per-subject rate + absence warning |
| PUT/DELETE | `/attendance/:id` | Cannot create a duplicate session |
| GET/POST | `/works` | School works; filter `?status=&subjectId=&dueBefore=` |
| GET/PUT/DELETE | `/works/:id` | |
| PATCH | `/works/:id/status` | `{ status: todo\|doing\|done }` |
| GET/POST | `/notes` | Notes; filter `?search=&tag=&pinned=true\|false` |
| GET/PUT/DELETE | `/notes/:id` | Read / update / delete |
| PATCH | `/notes/:id/pin` | Toggle the pinned flag |
| GET | `/dashboard/today` | Today's classes + due-soon + warnings |

List endpoints (`/subjects`, `/schedule`, `/attendance`, `/works`, `/notes`) accept
optional `?limit=1..100&offset=0` pagination. Every read and write is scoped to the
authenticated user, so another user's resource IDs return `404` rather than leaking data.

**Error shape:** `{ "error": { "message": "…", "details": [ { "path", "message" } ] } }`
with status codes `400` validation, `401` auth, `404` not found, `409` conflict,
`413` body too large, `429` too many auth attempts.

## Mobile clients

The same API serves Android, iOS, Web and Desktop — there is no separate mobile
backend. For a phone on the same Wi-Fi:

1. Run `npm run mobile:config` to get the LAN IPv4 address and the exact
   `flutter run ... --dart-define=API_BASE_URL=...` command. The scheme comes
   from `API_SCHEME` in `.env` (`http` by default, `https` behind a TLS proxy).
2. Allow TCP 3000 through Windows Firewall (the script prints the command).
3. Native apps are not subject to CORS. Flutter Web opened from a phone is:
   add its origin to `CORS_ORIGIN` in `.env` and restart the API.
4. Plain HTTP is for local development on a trusted LAN only. Follow the HTTPS
   setup below for any shared or deployed API.

### HTTPS setup

The API does not terminate TLS itself: a reverse proxy handles HTTPS and the
Node process stays on plain HTTP behind it. Set `HOST=127.0.0.1` in `.env` so the
cleartext port is not reachable from the LAN.

**Deployment:** put the API behind Caddy/Nginx/your platform load balancer with
a publicly trusted certificate, set `API_SCHEME=https` and
`API_HOST=api.example.com` in `.env`, then restart and run
`npm run mobile:config`. It prints `https://api.example.com/api/health` and the
matching `--dart-define` command. Add the Web client's HTTPS origin to
`CORS_ORIGIN`.

**LAN testing with a local CA** (Windows/PowerShell example):

```powershell
# 1. Trust a local CA on the PC and issue a cert for the PC's LAN IP.
choco install mkcert -y
mkcert -install
mkdir certs
mkcert -cert-file certs/local-cert.pem -key-file certs/local-key.pem 192.168.1.25 localhost

# 2. Keep the API on loopback; the proxy listens on 3000.
#    server/.env: PORT=3001, HOST=127.0.0.1, API_SCHEME=https, API_HOST=192.168.1.25:3000
```

`Caddyfile` next to the certs:

```caddyfile
https://192.168.1.25:3000 {
    tls ./certs/local-cert.pem ./certs/local-key.pem
    reverse_proxy 127.0.0.1:3001
}
```

Run `caddy run` (or the equivalent Nginx `proxy_pass`), then:

1. Copy `rootCA.pem` from the folder printed by `mkcert -CAROOT` to the phone.
   On Android, install it via **Settings → Security → Encryption & credentials
   → Install a certificate → CA certificate**. On iOS, open the CA profile and
   enable it under **Settings → General → About → Certificate Trust Settings**.
2. Confirm from the phone browser: `https://192.168.1.25:3000/api/health`.
3. Run `npm run mobile:config` and use the printed HTTPS `API_BASE_URL`.

Self-signed certificates are rejected until the CA is trusted by the phone.
The Android release manifest must not allow cleartext globally; coordinate the
debug-only `usesCleartextTraffic` change with the client developer.

Endpoints are payload-compatible with the Flutter client already in `client/`:
JWTs from login/register are stored on the device and sent as
`Authorization: Bearer <token>`. All rows stay scoped to the authenticated user,
so phone and desktop sessions cannot read each other's data.

Mobile-specific behaviour:

- Login/register also return `tokenExpiresAt` so a phone can plan a re-login.
- An expired token produces `401 { error: { code: 'TOKEN_EXPIRED', ... } }`;
  other bad tokens stay generic. A phone can fetch `/api/client-config` at
  startup for thresholds, enums and payload limits instead of hard-coding them.
- `REQUEST_TIMEOUT_MS`, `AUTH_RATE_LIMIT_MAX` and `AUTH_RATE_LIMIT_WINDOW_MS`
  are tunable in `.env`. Several phones behind one NAT share an IP, so raise
  the auth limit during a demo if needed.

## Architecture (MVC)

The API follows a Model–View–Controller split:

| Layer | Folder | Responsibility |
|---|---|---|
| **Model** | `src/models/` | SQL and database access. No `req`/`res`. |
| **View** | `src/views/` | Shapes DB rows into the JSON payload sent to the client. |
| **Controller** | `src/controllers/` | Reads the request, validates input, calls models/services, sends the response. |
| Routes | `src/routes/` | Maps URLs to controller actions only. |
| Services | `src/services/` | Business rules shared across models (attendance summary). |
| Middleware | `src/middleware/` | Cross-cutting concerns (JWT auth, rate limiting, error handling). |

Request flow: `routes` → `controllers` → `models`/`services` → `views` → JSON response.

## Layout

```
server/
├── src/
│   ├── app.js              Express app (no listen) — testable
│   ├── index.js            starts the server + graceful shutdown
│   ├── config.js           env-driven config
│   ├── db.js               PostgreSQL pool + type parsers
│   ├── migrate.js          migration runner (`npm run db:init`)
│   ├── seed.js             demo data
│   ├── routes/             URL → controller wiring only
│   ├── controllers/        HTTP handlers (req/res)
│   ├── models/             database queries per entity
│   ├── views/              JSON serializers (the API's "view")
│   ├── services/           shared business logic
│   ├── middleware/         auth (JWT), rate limiting, error handling
│   └── utils/              validate (zod), parse (ids/query), dates, HttpError
├── migrations/             ordered SQL files applied once
├── scripts/
│   ├── create-db.js        creates the PostgreSQL database
│   └── smoke.js            end-to-end smoke test
├── test/                   unit + API integration tests
```

## Data notes

Full migration, backup/rollback and integrity details:
[`../docs/database.md`](../docs/database.md).

- `attendance_records.date` is a real `date`; schedule times are `time`;
  `school_works.due_at` is `timestamptz`.
- API dates are `YYYY-MM-DD`; times are `HH:MM` (24h); timestamps are ISO-8601.
- "Today", overdue checks and day-of-week use `APP_TIMEZONE` (default `Asia/Manila`).
- Attendance % = `present / (present + absent + late)`; `cancelled` is ignored.
- The absence threshold defaults to 20% (`ATTENDANCE_THRESHOLD` in `.env`).
- Every row is scoped to the JWT user — one account can never read another's data.
