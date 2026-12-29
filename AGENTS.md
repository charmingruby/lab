# Lab

Use [lab-impl](https://github.com/charmingruby/qwer/blob/main/skills/lab-impl/SKILL.md) for every implementation task, including features, fixes, and refactors. Read the skill before editing and follow it through verification.

When a Lab convention is unclear or you need to check whether an approach fits the architecture, use [lab-docs](https://github.com/charmingruby/qwer/blob/main/skills/lab-docs/SKILL.md) to find the relevant guidance in the [Lab guides](https://github.com/charmingruby/qwer/tree/main/docs/lab). The [ticket domain](internal/ticket/) is the reference implementation.

## Project manifest

Read the root [lab.yml](lab.yml) before planning changes. It declares project-specific settings. Use the QWER Lab guides to interpret the sections relevant to the task.

See [README.md](README.md) for setup and [Taskfile.yml](Taskfile.yml) for authoritative commands. Read the relevant sections rather than the entire setup guide for each change.

## Task navigation

Start with the affected operation and adjacent tests in [internal/ticket/](internal/ticket/), the reference domain:

| Concern | Path |
| --- | --- |
| Entity/invariants | `internal/ticket/model/ticket.go` |
| Business logic/test setup | `internal/ticket/usecase/` |
| HTTP/routes/transport tests | `internal/ticket/http/endpoint/` |
| Persistence/transactions | `internal/ticket/repository/` |
| Composition/startup | `internal/ticket/ticket.go`, `cmd/api/main.go` |
| API calls/schema | `api/ticket/`, `db/migration/` |

Follow the skill for scoped readings and reuse; load newly affected rules before editing. Recheck current code and working-tree state for each task.

## Verification

Use `go test ./internal/ticket/... -run TestName -race` for focused checks, with the real isolated persistence setup from adjacent tests. Run `task lint` and inspect formatting changes. `task test` runs the full race-enabled suite; `task api:check` checks changed Hurl calls. Apply skill/manifest coverage and required checks; consult [Taskfile.yml](Taskfile.yml) for authoritative commands.

## Git workflow

- Write issue and pull request titles and bodies, branch names, and commit messages in English.
- Use the [issue forms](.github/ISSUE_TEMPLATE/) and [pull request template](.github/PULL_REQUEST_TEMPLATE.md) in this repository.
- Follow the [shared Git workflow conventions](https://github.com/charmingruby/qwer/blob/main/docs/workflow.md) for branch names, Conventional Commits, and pull request titles.
- Use the [`git-workflow` skill](https://github.com/charmingruby/qwer/blob/main/skills/git-workflow/SKILL.md) for issues, branch names, commit messages, and pull requests.
