# Architecture

Ports and adapters. Every domain is a self-contained module with the same dependency spine.

## Request lifecycle

Inbound transport resolves to an endpoint or listener, which delegates to a usecase following the [domain spine](#domain-structure).

## Domain wiring

Each domain exposes one composition root in `<domain>.go` — it builds dependencies and hands the router to the endpoint, which registers its own routes. No wiring happens in usecases. Cross-domain read assembly lives in the same file.

Source: [internal/ticket/ticket.go](../../internal/ticket/ticket.go)

## Where code lives

- `cmd/api/main.go` — boots server, mounts domains, starts listening.
- `config/` — typed application configuration loaded from the environment at boot.
- `internal/<domain>/` — one ports-and-adapters module per bounded context.
  - `<domain>.go` — composition root (wires everything, including cross-domain read assembly)
  - `http/endpoint/` — request DTO + handler + versioned route registration (in `New`)
  - `usecase/` — business actions, one file per use case
  - `model/` — entities, invariants, state changes
  - `event/` — module-owned versioned event contracts, outside `delivery/`; contracts used by two or more domains live in `internal/shared/event/`. Shape owned by [messaging.md](./messaging.md#event-contracts).
  - `repository/` — the golden source, concrete (no interface). Queries are prepared once in the constructor and executed through the store's helpers (for SQL, `postgrex.One`, `Many`, `Exec`, `ExecReturning`).
  - `client/` — outbound ports this domain consumes. Shape owned by [external-integrations.md](./external-integrations.md). Never hosts exposed reads — those live in `public/`.
  - `public/` — concrete readers for other domains. Shape owned by [cross-module-reads.md](./cross-module-reads.md).
- `internal/shared/` — shared domain language: domain types, typed errors, and ports + adapters used by two or more domains. See the directory for the current set.
- [Erebor](https://github.com/charmingruby/erebor) — independent library supplying reusable infrastructure through public packages, including HTTP, validation, logging, environment loading, and PostgreSQL helpers. Missing capabilities must be added and published there, not implemented inside Lab. Consumption and ownership: [platform.md](./platform.md).
- `pkg/` — reserved for code exposed to the outside world.

## Cross-domain communication

Domains never import each other's `usecase`, `repository`, or `model` packages. The producer exposes a concrete reader in `public/`; the consumer declares its own port interface, satisfied implicitly.

Full rule + example: [cross-module-reads.md](./cross-module-reads.md).

## Error flow

Usecases map domain outcomes to typed errors; endpoints map typed errors to transport statuses. Usecases never return raw strings or unwrapped infrastructure errors.

Source: [internal/shared/customerr/customerr.go](../../internal/shared/customerr/customerr.go), [internal/shared/customerr/httperr.go](../../internal/shared/customerr/httperr.go)

## Validation boundaries

Payload validation happens **only at the receiving edge**: HTTP endpoints, inbound listeners, gRPC handlers, or equivalent application entry points. Parse/decode there and check required fields, missing/empty values, types, and structural/format constraints before mapping the payload to usecase input. Use Erebor's transport/validation helpers where available.

Do not duplicate payload guards in usecases, models, or repositories, or add validation tags to usecase inputs for that purpose. Each receiving boundary is responsible for satisfying the input contract; another protocol must validate its own payload rather than relying on HTTP validation.

Business validation is different: existence, conflicts, permissions, allowed domain values, state transitions, and other domain invariants stay in the usecase/model. For example, a missing `priority` is rejected at the edge, while an unsupported business priority is rejected by the domain. Configuration validation remains a boot-time concern, not payload validation.

## Transaction safety

Writes that must be atomic run through `TransactionManager.Transact`, which opens the transaction with `postgrex.RunInTx` and rebuilds every repository over the `*sqlx.Tx` before invoking the callback. That covers multi-repo writes and single-aggregate read-modify-write (e.g. load → transition → save). Blind single-repo inserts with no prior read need no explicit transaction.

Source: [internal/ticket/repository/transaction_manager.go](../../internal/ticket/repository/transaction_manager.go)

## Domain structure

A domain is a **ports and adapters** module in `internal/<domain>`. Canonical dependency spine (the only diagram — everything else links here):

```
endpoint → usecase → repository (concrete golden source)
                   → client (port) → adapter
                   → model
```

### Delivery mechanism layout

A mechanism is any transport the domain speaks:

- **One mechanism**: flat, no `delivery/` wrapper. HTTP only → `internal/<domain>/http/`; listener only → `internal/<domain>/listener/`.
- **Two or more mechanisms**: nested — `delivery/` becomes the parent and every mechanism moves inside it: `delivery/http/` beside `delivery/listener/on_<event>_v<n>/`, or `delivery/grpc/`. Do not add a `queue/` wrapper around listeners. Create `delivery/` only when a second **inbound** mechanism appears; an outbound publisher does not count.

Transport handlers and their DTOs/protos live in their mechanism folder and are wired in `<domain>/<domain>.go`. Event contracts are the exception: they stay at the module root in `event/`, or in `internal/shared/event/` when shared across domains, never inside `delivery/` or `listener/`.

**Messaging is always a delivery mechanism, but only inbound traffic triggers the `delivery/` split.** A consumer is inbound (listens, like HTTP receives requests) and counts as a transport. A producer is outbound (delivers events to another system) and stays injected as the `Publisher` port in the usecase — it does not receive traffic, so it never moves the module under `delivery/`. A domain that serves HTTP and consumes a queue keeps both under `delivery/` (`delivery/http/` + `delivery/listener/`); a domain that serves HTTP and only publishes stays flat (`http/`). Messaging never becomes a `client` integration.

Inbound consumers are called **listeners** and are registered in `main`, one goroutine per topic. Shape and rules: [messaging.md](./messaging.md).

### Repository and client shape

`repository/` is concrete — no port interface, no subpackages. For the `client/` port-adapter shape, see [external-integrations.md](./external-integrations.md) (contract in `client/<capability>.go`, one file per provider in `client/<capability>/`). Reusable messaging transport adapters belong in Erebor when implemented; inbound domain listener packages stay in the domain's delivery folder.

### External dependencies

Storage, email, cache, third-party APIs — same shape as `client/`, reusable raw clients in Erebor, domain-facing ports and adapters scoped to who consumes them (domain-specific vs. shared). Messaging is excluded — it's a delivery mechanism, not a `client` integration; its reusable transport belongs in Erebor when needed. See [external-integrations.md](./external-integrations.md).

Wire the module in `<domain>/<domain>.go`. Expose concrete read adapters to other domains from the same file. Shared domain language goes in `internal/shared/`. Reusable raw clients are consumed from Erebor.

## Related

- [Glossary](./glossary.md) — domain terms with source file links
- [Infrastructure: Erebor](./platform.md) — library consumption, stores, observability, config, and ownership
- [Coding patterns](./coding-patterns.md) — complete implementation reference per layer
- [External integrations](./external-integrations.md) — storage, email, cache, third-party APIs
- [Messaging](./messaging.md) — event contracts, publishers, listeners, wiring in `main`
- [Versioning](./versioning.md) — endpoint-level versioning
