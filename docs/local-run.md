# Local Runtime Guide

This guide is the quickest path to a clean local backend/runtime setup for the MVP monorepo.

## 1. Prerequisites

Required:

- Node.js 22+
- npm 11+
- PostgreSQL 15+ running locally or reachable over the network
- Redis running locally or reachable over the network

Expected default ports in the current repo:

- PostgreSQL: `127.0.0.1:5432`
- Redis: `127.0.0.1:6379`
- API: `127.0.0.1:4000`
- Web: `127.0.0.1:3000`

## 2. Environment setup

1. Copy `.env.example` to `.env`.
2. Adjust `DATABASE_URL` and `REDIS_URL` if your local services use different credentials, hostnames, or ports.
3. Set `SURVEY_ACCESS_TOKEN_SECRET` to a real non-placeholder value if you want stable signed-link behavior outside throwaway local demos.

Current default database URL:

```env
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/employee_surveys?schema=public"
```

That means your local PostgreSQL setup must provide:

- host `localhost`
- port `5432`
- database `employee_surveys`
- user `postgres`
- password `postgres`

If your setup differs, update `DATABASE_URL` instead of forcing your machine to match this example.

## 3. Install dependencies

```bash
npm install
```

## 4. Preflight check

Run:

```bash
npm run runtime:check
```

What it checks:

- repo-root `.env` or `.env.local` exists
- required env vars are present
- Node.js version is high enough
- PostgreSQL is reachable
- Redis is reachable

If this fails, fix infrastructure first. The API and worker are not meaningfully smoke-testable until PostgreSQL and Redis are reachable.

## 5. Database bootstrap

Once PostgreSQL is running and the target database exists:

```bash
npm run db:setup
```

Equivalent explicit flow:

```bash
npm run prisma:generate
npm run db:migrate:deploy
```

Useful inspection command:

```bash
npm run db:migrate:status
```

## 6. Startup order

Recommended order:

1. PostgreSQL
2. Redis
3. `npm run db:setup`
4. API
5. Worker
6. Web

If PostgreSQL and Redis are already healthy, you can start the app stack together:

```bash
npm run dev
```

Or one service at a time:

```bash
npm run dev:api
npm run dev:worker
npm run dev:web
```

Behavior note:

- the worker now fails fast with a clear message if Redis is not reachable
- the API can bootstrap without an eager PostgreSQL connection, but most non-trivial endpoints still require a working database

## 7. Basic local smoke checks

After startup:

1. API health:

```bash
curl http://127.0.0.1:4000/api/v1/health
```

2. Open the web app:

```text
http://127.0.0.1:3000/en
```

3. Use the request examples in [demo-requests.http](/Users/macbook/Documents/HR%20project/docs/demo-requests.http) for header-based API access.

## 8. Known local blockers

If the repo boots but meaningful testing is still blocked, the usual causes are:

- PostgreSQL is not running
- Redis is not running
- the database in `DATABASE_URL` does not exist
- actor header context is missing for non-public endpoints
- there is no seed/sample tenant-user-survey data yet
- your environment forbids local port binding or loopback connections

## 9. What is verified by repo commands

`npm run validate` verifies:

- workspace integrity
- Prisma schema validity
- Prisma client generation
- TypeScript typecheck
- production build

It does not by itself prove:

- PostgreSQL is running
- Redis is running
- migrations can be applied to your actual local database
- the API/worker can authenticate real users
- the database contains demo data
