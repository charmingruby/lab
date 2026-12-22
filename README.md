# Lab

A Go template for services with their own business rules and PostgreSQL data.
The ticket domain demonstrates how HTTP handlers, use cases, and persistence
fit together.

## Run locally

You need Go (see [go.mod](go.mod)), Docker with Compose, Task, Air, and the
golang-migrate CLI.

```sh
cp .env.example .env
task compose
task mig:up
task
```

The API listens on port 4000 by default. Run `task test` for the test suite.
Integration tests use a PostgreSQL container or an existing database supplied
through `TEST_DATABASE_URL`. See the [Taskfile](Taskfile.yml) for all commands.

## Guides and skills

See the [Lab guides in qwer](https://github.com/charmingruby/qwer/blob/main/docs/lab/README.md)
for architecture and engineering conventions. The [qwer README](https://github.com/charmingruby/qwer#install)
has the installation command for Codex and OpenCode. [AGENTS.md](AGENTS.md)
explains when to use each Lab skill.
