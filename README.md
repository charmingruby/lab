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

## Documentation

See the [Lab guides](https://github.com/charmingruby/qwer/blob/main/skills/lab-impl/references/README.md) for architecture and
engineering conventions, and [AGENTS.md](AGENTS.md) for repository guidance
and skills.
