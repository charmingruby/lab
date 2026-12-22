# Lab

Lab is a Go template for services with their own business rules and PostgreSQL data. Apply the patterns below when building domains in Lab. An API that only forwards requests can start with a small HTTP handler and skip the template.

## Documentation

Use the [README](README.md) and [Taskfile](Taskfile.yml) for local setup and
verification commands. Consult the [Lab guides](https://github.com/charmingruby/qwer/blob/main/docs/lab/README.md)
for shared architecture and engineering conventions. Load the guides relevant
to the task.

Record durable business rules, contracts, and repository-specific decisions
in local `docs/` as they arise. Keep plans and scratch notes outside the worktree.

## Skills

[Install the qwer skills](README.md#skills) before using the workflows below.

| Skill | How to use |
| --- | --- |
| [`lab-docs`](https://github.com/charmingruby/qwer/blob/main/skills/lab-docs/SKILL.md) | Use to understand Lab conventions, find relevant guides, or see how a service applies a pattern. |
| [`lab-impl`](https://github.com/charmingruby/qwer/blob/main/skills/lab-impl/SKILL.md) | Use for features, bug fixes, and behavior changes. Read its `SKILL.md` before editing and follow its implementation and verification steps. |
