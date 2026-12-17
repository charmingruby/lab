# Infrastructure: Erebor

Reusable infrastructure lives in [Erebor](https://github.com/charmingruby/erebor), an independent Go library. Lab consumes its public packages; it does not maintain an internal platform.

## Ownership

- **Erebor** owns reusable infrastructure: transport helpers, validation, environment loading, observability, database toolkits, broker transport, and raw provider clients. Anything infrastructure-like belongs there, not in Lab.
- **Lab** owns application configuration, composition, domain models, usecases, concrete repositories, domain-facing ports and adapters, event contracts, and transport handlers.
- Missing infrastructure or changes to its behavior belong in Erebor first. Publish a version, then update Lab's dependency. Do not recreate `internal/platform/`, copy library internals, add wrappers that only re-export Erebor, or keep infrastructure-like packages locally.
- Erebor has zero application/domain awareness and never imports Lab. Domain adapters translate Lab's contracts into the library's primitives.

## Dependency

Consume `github.com/charmingruby/erebor` through a pinned published version in `go.mod`. Do not commit a local `replace`, a sibling-directory dependency, or a workspace requirement.

Erebor's README and package documentation own its public API and available capabilities. This document owns how Lab consumes it; do not duplicate the library's internal layout here.

## Store

Repositories use `github.com/charmingruby/erebor/store/postgrex` directly. The golden source stays concrete: no repository interface or `store` port.

- SQL, prepared statement definitions, and mapping to domain models stay in Lab's `repository/`.
- The transaction boundary stays in the usecase through the domain's `TransactionManager`; Erebor provides the `RunInTx` primitive.
- A different system-of-record database requires an Erebor toolkit and a concrete repository implementation, not an adapter swap.
- Cache, email, object storage, and third-party APIs are consumed integrations, not the golden source. Their domain-facing ports and adapters stay in Lab; reusable provider clients belong in Erebor.

Repository usage: [coding-patterns.md](./coding-patterns.md#2-repository-golden-source-concrete).

## Observability

Consumers use `github.com/charmingruby/erebor/o11y/logging` directly for logger initialization and context-aware access. Business logging decisions stay in Lab. New reusable signals or backend support belong in Erebor.

## HTTP

`github.com/charmingruby/erebor/httpx` supplies the server, outbound client, request parsing/validation, and response helpers. DTOs, routes, handlers, and application error mapping stay in Lab.

`internal/shared/customerr/httperr.go` classifies application errors, logs them, and maps them to HTTP statuses before calling `httpx.WriteErrorResponse`. The library never classifies Lab's errors.

Request parsing uses Erebor's `validator` package. Invalid payloads return HTTP 400 with a `message`; field validation failures also include `fields` with the JSON field path, validation `code`, and translated `message`. Preserve these contracts when upgrading.

## Config

The root `config/` package owns the application's typed configuration, environment tags, defaults, and application-specific validation. Its `Load` delegates environment and optional `.env` loading to `github.com/charmingruby/erebor/env`.

- Load once at boot; invalid configuration aborts startup.
- Configuration exposes primitives (URL, port, secret, TTL), never domain objects.
- Erebor never imports Lab's configuration.

## Messaging

Lab currently has no messaging implementation, and the pinned Erebor version does not expose messaging packages. [messaging.md](./messaging.md) defines application conventions and illustrative contracts, not an available library API.

When messaging is needed, define reusable broker clients, transport ports, and provider adapters in Erebor first and consume a published version. Event contracts, domain listeners, business error handling, and wiring remain in Lab. Do not create a local messaging infrastructure package as a fallback.

## Adding a capability

| You need... | Change |
| --- | --- |
| reusable transport, validation, observability, store, or provider behavior | implement in Erebor, publish, then update Lab |
| a domain-facing integration contract or translation | domain `client/` port and adapter in Lab, backed by Erebor |
| application configuration/defaults | root `config/`, using Erebor's loader |
| business logic, SQL, application error mapping, or handlers | the responsible Lab domain/shared package |

## Verification

After a dependency upgrade, verify application behavior rather than copying the library's test suite: HTTP validation and error contracts, persistence and transactions, and configuration loading. Run the checks in [testing.md](./testing.md).

## Related

- [Architecture](./architecture.md) — application boundaries and dependency spine
- [Messaging](./messaging.md) — publishers, listeners, event contracts
- [External integrations](./external-integrations.md) — domain ports and adapters
- [Coding patterns](./coding-patterns.md) — concrete repository usage
