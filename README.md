# Employee Survey Platform MVP Foundation

This repository now includes the phase-1 through phase-6 MVP foundation:

- multi-tenant NestJS API + Next.js web + BullMQ worker monorepo
- survey builder and immutable template versioning
- campaign management, recipients, scheduler scaffolding, notifications scaffolding
- survey completion flow with drafts, conditional visibility, and immutable submit
- rule engine, risk flags, dashboards, and scoped response history reads
- CSV/XLSX export endpoints with tenant-safe and RBAC-safe filtering

## Requirements

- Node.js 22+
- npm 11+
- PostgreSQL 15+ reachable through `DATABASE_URL`
- Redis reachable through `REDIS_URL`
- Apps default to `127.0.0.1` via `API_HOST` and `WEB_HOST`

## Local setup

1. Copy `.env.example` to `.env`.
2. Update `DATABASE_URL` and `REDIS_URL` for your machine.
3. Set `SURVEY_ACCESS_TOKEN_SECRET` before using signed survey access links outside local development.
4. Install dependencies:

```bash
npm install
```

5. Run the validation pass:

```bash
npm run validate
```

This validates workspaces, validates Prisma, generates the Prisma client, typechecks, and builds all apps/packages.

6. Run the runtime preflight:

```bash
npm run runtime:check
```

7. Apply migrations after PostgreSQL is running:

```bash
npm run db:setup
```

8. Start the full local stack:

```bash
npm run dev
```

9. Optional: validate the workspace again after local edits:

```bash
npm run validate
```

Equivalent individual development commands:

```bash
npm run dev:web
npm run dev:api
npm run dev:worker
```

Detailed startup order and local runtime notes are in [docs/local-run.md](/Users/macbook/Documents/HR%20project/docs/local-run.md).
First-commit and release-prep notes are in [docs/release-prep.md](/Users/macbook/Documents/HR%20project/docs/release-prep.md).

## Start commands

All services:

```bash
npm run start
```

Individual services:

```bash
npm run start:web
npm run start:api
npm run start:worker
```

## Environment notes

- Prisma commands read `DATABASE_URL` from the repo root `.env`.
- NestJS API and worker load `.env.local` or `.env` from the repo root automatically.
- The web app reads `WEB_HOST` and `WEB_PORT` from the repo root `.env` through its startup wrapper.
- Signed survey access tokens use `SURVEY_ACCESS_TOKEN_SECRET`; the code falls back to a development secret only if the env var is omitted.
- The worker requires Redis to be reachable before it can stay up.
- `SURVEY_ACCESS_TOKEN_SECRET` is required in production. Local development falls back to a dev-only secret.

## API auth foundation

The current MVP foundation uses request headers for actor context instead of a full invite/session UI flow.

Common headers:

- `x-tenant-id`
- `x-user-id`
- `x-user-email`
- `x-user-roles`
- `x-user-permissions`
- `x-user-locale`

Example HR headers for local API testing:

```http
x-tenant-id: 11111111-1111-1111-1111-111111111111
x-user-id: 22222222-2222-2222-2222-222222222222
x-user-email: hr@example.com
x-user-roles: hr
x-user-permissions:
x-user-locale: en
```

Notes:

- Role defaults are merged server-side from the shared RBAC map.
- Manager dashboard/response scope is limited to direct reports only.
- Manager export is supported when `exports.generate` is present in effective permissions. Because the auth flow is still header-based, you can demo that today by adding `x-user-permissions: exports.generate`.

## Export endpoints

The API now exposes synchronous CSV/XLSX exports:

- `GET /api/v1/exports/responses`
- `GET /api/v1/exports/risk-flags`
- `GET /api/v1/exports/dashboard-summary`

Supported query parameters vary by endpoint and include practical MVP filters such as:

- `format=csv|xlsx`
- `teamId`
- `departmentId`
- `campaignId`
- `templateCode`
- `dateFrom`
- `dateTo`
- `flagType`
- `level`

Exports are server-side, tenant-scoped, RBAC-scoped, and visibility-policy-aware.

See [docs/demo-requests.http](/Users/macbook/Documents/HR%20project/docs/demo-requests.http) for ready-to-run local request examples.

## Current phase scope

Included now:

- tenant-aware schema foundation
- auth and RBAC foundation
- RU/EN runtime foundation
- worker queue foundation
- survey builder and versioning foundation
- campaigns, recipients, scheduler, and notifications scaffolding
- survey completion flow
- rule engine and dashboards
- CSV/XLSX export endpoints

Deferred intentionally:

- real invite/password/SSO auth flows
- polished frontend builder/dashboard/completion UI
- real Slack/email provider delivery integrations
- async export jobs
- AI execution
