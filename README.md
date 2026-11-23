# iac-template

Working repository for a seven-phase **Terraform and OpenTofu** learning plan. It builds one small environment, `iaclab`, from a local-only configuration up to tested, reusable modules on AWS delivered through CI.

Targets **OpenTofu 1.13** and **Terraform 1.17**. Commands use `tofu`; swap in `terraform` and they work unless noted.

## Progress

- [ ] **Phase 1** — HCL, the core workflow, and state, locally (`00-local/`)
- [ ] **Phase 2** — AWS provider and remote state with native S3 locking (`bootstrap/`, `envs/dev/`)
- [ ] **Phase 3** — Variables, outputs, expressions, `for_each`, and lifecycle rules
- [ ] **Phase 4** — Reusable, versioned modules (`modules/network`, `modules/web`)
- [ ] **Phase 5** — `dev`/`prod` environments and refactoring with `moved`, `import`, `removed`
- [ ] **Phase 6** — Native tests, TFLint, Trivy, policy, and secrets kept out of state
- [ ] **Phase 7** — GitHub Actions with OIDC, drift detection, and OpenTofu-only features

## Prerequisites

```bash
brew install opentofu awscli jq
brew tap hashicorp/tap && brew install hashicorp/tap/terraform
brew install tflint trivy terraform-docs pre-commit graphviz   # needed from Phase 6 (graphviz for `tofu graph | dot`)
```

A container runtime (Docker Desktop, OrbStack, or Colima) for Phase 1, and a dedicated AWS learning account with IAM Identity Center and a $10 budget alert from Phase 2.

## Usage

Each of `00-local/`, `bootstrap/`, and `envs/*/` is a separate root module:

```bash
cd 00-local
tofu init
tofu plan -out=tfplan
tofu apply tfplan
tofu destroy
```

Destroy AWS environments at the end of each session; everything recreates in minutes.

## Notes

Per-phase deliverable notes live in [NOTES.md](./NOTES.md).
