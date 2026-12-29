# Lab

Use [lab-impl](https://github.com/charmingruby/qwer/blob/main/skills/lab-impl/SKILL.md) for every implementation task, including features, fixes, and refactors. Read the skill before editing and follow it through verification.

When a Lab convention is unclear or you need to check whether an approach fits the architecture, use [lab-docs](https://github.com/charmingruby/qwer/blob/main/skills/lab-docs/SKILL.md) to find the relevant guidance in the [Lab guides](https://github.com/charmingruby/qwer/tree/main/docs/lab).

## Project manifest

Read the root [lab.yml](lab.yml) before planning changes. It declares project-specific settings. Use the QWER Lab guides to interpret the sections relevant to the task.

Delegate task navigation, reading selection, and verification discovery to `lab-impl`. Discover affected domains, tests, and commands from the current repository; do not assume reference domains exist here.

See [README.md](README.md) and [Taskfile.yml](Taskfile.yml) for setup and verification.

## Git workflow

- Write issue and pull request titles and bodies, branch names, and commit messages in English.
- Use the [issue forms](.github/ISSUE_TEMPLATE/) and [pull request template](.github/PULL_REQUEST_TEMPLATE.md) in this repository.
- Follow the [shared Git workflow conventions](https://github.com/charmingruby/qwer/blob/main/docs/workflow.md) for branch names, Conventional Commits, and pull request titles.
- Use the [`git-workflow` skill](https://github.com/charmingruby/qwer/blob/main/skills/git-workflow/SKILL.md) for issues, branch names, commit messages, and pull requests.
