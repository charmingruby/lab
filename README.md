# Lab

A lean Go foundation to build on, AI-friendly by design.

## What is this?

A place to validate Go ideas quickly. Copy a domain, tweak, and see if it works.

## Getting Started

```sh
cp .env.example .env
docker compose up -d
task mig:up
task
```

## Skills

Follow the [installation instructions in the qwer README](https://github.com/charmingruby/qwer#install).

## Docs

[Lab documentation](https://github.com/charmingruby/qwer/blob/main/docs/lab/README.md)

## API documentation

[api/ticket/](api/ticket/) contains self-contained Hurl scenarios for creating, reading, and assigning tickets, including validation, not-found, and invalid-transition responses. This follows the [Lab API standard](https://github.com/charmingruby/qwer/blob/main/docs/lab/api.md).

Install Hurl (including `hurlfmt`), then complete Getting Started above: PostgreSQL, migrations, and the API must be running. Every file defines `base_url=http://localhost:4000` internally. Run from the repository root:

```sh
hurl --test api/ticket/assign-v1.hurl
task api:test
task api:check
```

Each successful workflow creates its own ticket and captures its ID; files can run independently and repeatedly without manual preparation or an external variables file. Scenarios persist sample tickets. Use a disposable local database; recreating that database and reapplying migrations resets the data.
