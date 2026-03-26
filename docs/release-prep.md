# Release / First-Commit Prep

This repo is ready for a first clean Git commit from a workspace-hygiene perspective.

## Included hygiene

- `.env` and local-only files are ignored
- build outputs are ignored
- `node_modules` is ignored
- `.gitattributes` normalizes line endings for the initial commit
- `npm run validate` gives a single static verification path
- `npm run runtime:check` gives a single local-infra preflight path

## Recommended pre-commit checklist

1. Run:

```bash
npm run validate
```

2. If you want runtime verification too, bring up PostgreSQL and Redis, then run:

```bash
npm run runtime:check
npm run db:setup
```

3. Confirm ignored files stay untracked:

- `.env`
- `node_modules/`
- `dist/`
- `.next/`

4. Confirm commit intent:

- backend MVP foundation and core flows are included
- UI/provider polish remains intentionally deferred
- no AI logic is included

## Recommended first commit scope

The first clean commit should include:

- monorepo/workspace setup
- Prisma schema + migrations
- API/web/worker foundations
- survey builder/versioning
- campaigns/recipients/scheduler scaffolding
- survey completion
- rule engine/dashboards
- CSV/XLSX exports
- runtime docs and preflight scripts
