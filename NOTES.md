# Notes

Per-phase deliverable notes. The "In my own words" sections are for writing yourself; the point is to explain it, not to copy it.

---

## Phase 1 — HCL, the Core Workflow, and State (Locally)

### Status

- [x] `00-local/` configuration with the `docker`, `random`, and `local` providers
- [x] `tofu init` → `validate` → `plan -out=tfplan` → `apply tfplan` (OpenTofu 1.13.9, docker provider 4.7.0)
- [x] Committed `.terraform.lock.hcl`; `.gitignore` excludes `.terraform/`, state, and plans
- [ ] Change the external port and read the plan
- [ ] Change the page content and read the plan
- [ ] Delete the container behind the tool's back and plan again
- [ ] Generate the dependency graph
- [ ] Repeat the loop with `terraform` instead of `tofu`
- [ ] `tofu destroy`
- [ ] Write the three answers below

### Observations from the first run

- First plan: `4 to add, 0 to change, 0 to destroy`. `random_pet.name.id`, the container name, and the file content were all `(known after apply)`, because they depend on a value that doesn't exist until the pet is created.
- The `local_file` provider defaults to `file_permission = "0777"`, which only showed up in the plan, not in the code. Now set explicitly to `0644`/`0755`.
- After apply, `curl localhost:8080` returned `<h1>Hello from honest-adder</h1>`.
- `terraform.tfstate` is JSON with `version: 4`, a `serial` (increments on every write), and a `lineage` UUID (identifies this state's history, so the tool refuses to overwrite one state with an unrelated one).

### Experiments to run

```bash
cd 00-local

# 1. Replace vs update in place
#    edit main.tf: external = 8081       → plan shows -/+ "forces replacement"
#    edit main.tf: change the <h1> text  → which resources change, and how?
tofu plan

# 2. Drift
docker rm -f "$(tofu output -raw container_name)"
tofu plan                     # what does refresh report?
tofu plan -refresh-only       # accept reality into state instead of fixing it

# 3. The graph (needs graphviz: brew install graphviz)
tofu graph | dot -Tsvg > graph.svg && open graph.svg
#    or, Terraform 1.16+: terraform graph -format=mermaid

# 4. Same loop with Terraform: the state and lock file are shared
terraform init && terraform plan    # note what changes in .terraform.lock.hcl

# 5. Tear down
tofu destroy
```

### In my own words

**What is state, and why does the tool need it?**

> _

**What did the plan show when I changed the port versus the page content, and why the difference?**

> _

**How did the tool notice the deleted container, and what are my two options when it does?**

> _
