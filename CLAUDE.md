# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repository is

The working repository for a seven-phase Terraform and OpenTofu learning plan. The project it builds, `iaclab`, starts as a local-only configuration and grows into a small AWS environment with modules, tests, and a CI pipeline. The owner is **learning**: explain the why behind changes, point out what to look for in a plan, and leave the "in your own words" sections of `NOTES.md` for the owner to write.

Targets **OpenTofu 1.13** (primary; pinned in `.opentofu-version`) and **Terraform 1.17** (pinned in `.terraform-version`). Commands are written as `tofu`; the `terraform` equivalent is identical unless a feature is OpenTofu-only (state encryption, provider `for_each`, `-exclude`, `.tofu` files) or Terraform-only (Stacks, Actions, `terraform query`, Terraform Policy). Call out which one when it matters.

## Layout

| Path | Phase | Purpose |
| --- | --- | --- |
| `00-local/` | 1 | Local-only config (Docker, `random`, `local` providers). No cloud account |
| `bootstrap/` | 2 | S3 state bucket, created with local state then migrated into itself |
| `envs/dev/`, `envs/prod/` | 2–5 | Root modules, one state per environment (separate backend `key`) |
| `modules/` | 4+ | Reusable child modules (`network`, `web`), each with `versions.tf`, typed variables, outputs, README, and `tests/` |
| `.github/workflows/` | 7 | Plan on pull request, apply on merge, nightly drift check |
| `NOTES.md` | all | Per-phase deliverable notes |

Each root directory is run on its own: `cd` into it, then `tofu init`.

## Commands

```bash
tofu fmt -recursive          # from the repo root; always before committing
tofu init                    # in a root directory; -upgrade only when deliberately moving versions
tofu validate
tofu plan -out=tfplan        # always save the plan
tofu show tfplan
tofu apply tfplan            # apply exactly the reviewed plan
tofu test                    # in a module directory (Phase 6+)
```

## Rules

- **Never run `apply`, `destroy`, `import`, `state rm`/`mv`, or `force-unlock` against AWS without the owner's explicit go-ahead in chat**, and show the plan summary first. Local Phase 1 resources (Docker containers, local files) are fine to apply and destroy.
- Always apply a saved plan file, never a bare `apply`. Flag any replace (`-/+`) or destroy of stateful resources before proceeding.
- Never commit state, plan files, `.terraform/`, or `*.tfvars` (only `*.example.tfvars`). Do commit `.terraform.lock.hcl`.
- Never put credentials in provider blocks or files. AWS access is via IAM Identity Center (`AWS_PROFILE=iaclab`) locally and OIDC in CI.
- Constrain every provider with `~>` in `required_providers`; child modules declare minimums only and never configure providers.
- Prefer `for_each` over `count` (except 0/1 toggles), split AWS resources over inline blocks, and `moved`/`import`/`removed` blocks over CLI state commands.
- Tag AWS resources via provider `default_tags` (`Project`, `Environment`, `ManagedBy`).
- Remind the owner to `tofu destroy` AWS environments at the end of a session to keep costs near zero.
- The lock file records checksums for the tool that last ran `init`; running the other tool may add hashes. That diff is expected.

## Workflow

Commit directly to `main` for Phases 1–6. Phase 7 introduces the pull-request workflow (plan on PR, apply on merge); from then on, infrastructure changes under `envs/` and `modules/` go through PRs.
