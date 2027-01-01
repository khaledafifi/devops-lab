# devops-lab

Learning DevOps, GitHub and CI/CD step by step by building a very simple full-stack app.

## Stack

| Piece | Technology |
|---|---|
| Backend | .NET 11 Minimal API + EF Core + SQL Server (Azure SQL) |
| Frontend | Angular 22, hosted on Azure App Service |
| Infrastructure | Bicep (two resource groups: **dev** and **prod**) |
| CI/CD | GitHub Actions |
| Cloud | Azure (`westcentralus`) |

## Branching & deployment flow

```
push/merge ──► dev ──(auto deploy)──► Azure RG: rg-dev
                │
                └──PR (CI + dev smoke test green)──► main ──(approve)──► Azure RG: rg-prod
```

- `main` = production. Protected by ruleset; only updated through a pull request from `dev`. Deploy to prod waits for your approval.
- `dev` = integration branch. Every push auto-deploys to `rg-dev` (pipeline also applies the Bicep templates).

## Repository layout

```
backend/    .NET 11 API
frontend/   Angular app
infra/      Bicep templates for dev + prod resource groups
.github/    GitHub Actions workflows
```

## Roadmap

- [x] Phase 0 — Foundation (repo, branches, layout)
- [ ] Phase 1 — Backend (local .NET 11 API + SQL)
- [ ] Phase 2 — Frontend (local Angular app)
- [ ] Phase 3 — Bicep infrastructure (dev + prod resource groups)
- [ ] Phase 4 — CI (build & test on every push/PR)
- [ ] Phase 5 — CD to dev (push to `dev` → Azure dev)
- [ ] Phase 6 — CD to prod (merge `dev` → `main` → Azure prod)
- [ ] Phase 7 — Polish (protection, approvals, monitoring, rollback)
