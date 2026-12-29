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

[api/ticket/](api/ticket/) contains one Hurl request per API operation: create, get, and assign a ticket. This follows the [Lab API standard](https://github.com/charmingruby/qwer/blob/main/docs/lab/api.md).

Install Hurl (including `hurlfmt`) and complete Getting Started above: PostgreSQL, migrations, and the API must be running. Each file defines `base_url=http://localhost:4000` internally.

```sh
hurl api/ticket/create-v1.hurl
task api:call -- api/ticket/get-v1.hurl
task api:check
```

Get and assign require an existing ticket. Set `ticket_id` inside the selected file to its ID; the create call returns an ID if you need a new ticket. Set `assignee_id` in the assign file to the desired user. Each file sends only its named request, with no automatic setup or chained calls. Create and assign persist changes in the configured database.
