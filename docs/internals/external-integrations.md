# External integrations (storage, email, cache, third-party APIs)

Any dependency the app doesn't own follows the same three-layer split, regardless of scope. What changes based on scope is only **where the port and adapter live**, never whether they exist.

- **Raw connection**: reusable provider client in Erebor. A thin wrapper around the SDK/client library — connects, configures, exposes primitive operations. No domain awareness, no business logic. If missing, implement and publish it there first.
- **Port (interface)**: always defined next to whoever consumes it — either a domain's `client/` or `internal/shared/client/`. This is what usecases depend on. It is never mocked: tests use a real adapter (the production one or an in-memory fake).
- **Adapter**: implements the domain-facing port by calling Erebor's raw client. Lives beside the port it implements in Lab; business-specific translation does not move into the library.

`repository/` never hosts this. External integrations aren't a domain's source of truth — they're consumed, so they're always a `client` port.

A **system-of-record database is not an external integration**. Its toolkit comes from Erebor (`store/postgrex` today) and the domain repository stays concrete — no port. See [platform.md](./platform.md#store).

**Messaging is not an external integration.** A queue is a _delivery mechanism_: reusable transport ports and provider adapters belong in Erebor when implemented, and the domain's inbound listener stays in its delivery folder. Messaging is not currently available in the pinned library version. See [messaging.md](./messaging.md).

This file owns the port-adapter shape. Other docs link here instead of repeating it.

## Shape (canonical)

Contract in `client/<capability>.go` (no `Client` suffix: `Notifier`, not `NotifierClient`), one file per provider in `client/<capability>/`:

```
internal/ticket/client/
├── notifier.go        # port
└── notifier/
    ├── console.go     # production adapter (logs)
    └── memory.go      # test fake (real state + injectable error, never expectations)
```

Source: [internal/ticket/client/](../../internal/ticket/client/)

```go
// internal/ticket/client/notifier.go
type Notifier interface {
	Send(ctx context.Context, input SendNotificationInput) error
}
```

Adapters follow `New<Provider>` (`NewConsole`, `NewMemory`) and are wired in `<domain>/<domain>.go`. For consumed integrations, the usecase depends on the domain-facing port, never on the SDK or Erebor's provider client directly. Direct observability toolkit use is separate from this integration boundary. `memory.go` additionally exposes `SetError` / `Sent` for the failure-path test.

## Decision: domain-specific vs. shared

**One question decides where the port and adapter live: does more than one domain need this integration?**

- **One domain** → port + adapters inside that domain's `client/`, as above.
- **Two or more domains** → port + adapters move to `internal/shared/client/<capability>/` (`storage.go` + one file per provider, e.g. `s3.go`). Every consuming domain imports the port from there and wires the concrete adapter in its own `<domain>/<domain>.go`.

The `storage` / `s3` names below are illustrative sketches of the second case:

```go
// sketch, not inventory
type ReceiptStorage interface {
	Upload(ctx context.Context, key string, data []byte) (url string, err error)
}
```

## Erebor — the raw client, once

The actual SDK call goes through a reusable Erebor provider client, built once and passed down. Erebor never imports Lab's packages. Do not add a local SDK wrapper as a fallback for a missing capability: implement it in the library, publish, and update the dependency. Consumption and ownership: [platform.md](./platform.md).

## Testing an integration

The port is never mocked. Each test injects a real implementation, whichever is most viable:

- **The real integration** — a local/sandboxed provider, same philosophy as the golden source via `test/container/`.
- **The `memory.go` fake** — the trivial fallback when a real integration isn't worth it: an in-memory fake with real state and injectable errors, never call expectations.
