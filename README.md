# Lab

A Go template for services with their own business rules and PostgreSQL data. Use it for a monolith or an independently deployed service when you need to separate HTTP handling, business logic, and persistence.

If your API only forwards requests, start with a small HTTP handler. Lab comes with domain packages, PostgreSQL setup, and migrations.

## Getting Started

```sh
cp .env.example .env
docker compose up -d
task mig:up
task
```

## Development

Run `task test` for tests and `task lint` for linting. Integration tests
require PostgreSQL through the test container or `TEST_DATABASE_URL`.
See the [Taskfile](Taskfile.yml) for all commands.

## Skills

Install the qwer skills for Codex and OpenCode:

```sh
npx skills add https://github.com/charmingruby/qwer/tree/main --skill '*' --agent codex opencode --global --yes
```

See [AGENTS.md](AGENTS.md) for when to use each Lab skill and the
[Lab guides in qwer](https://github.com/charmingruby/qwer/blob/main/docs/lab/README.md)
for architecture and engineering conventions.
