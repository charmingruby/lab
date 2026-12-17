# Messaging

Messaging is a delivery mechanism, not an integration. A domain speaks to a broker in exactly two directions, and each one has exactly one name:

**Status:** Lab has no messaging implementation, and the pinned Erebor version has no messaging API. The contracts and wiring below are illustrative application conventions, not callable library APIs. Implement and publish the reusable transport in Erebor, where infrastructure belongs, before adding messaging here.

| Direction | Name          | Does                           | Wired in                          |
| --------- | ------------- | ------------------------------ | --------------------------------- |
| Outbound  | **Publisher** | writes an event to a topic     | `main`, injected into the usecase |
| Inbound   | **Listener**  | reads a topic, calls a handler | `main`, in its own goroutine      |

Never name a package, type, or file `subscriber` or `consumer` — those are broker concepts, not layer names. The broker itself is an adapter: Kafka, RabbitMQ, SQS all sit behind the same two ports.

```go
type Publisher interface {
	Publish(ctx context.Context, topic, key string, event any) error
}

type Listener[T any] interface {
	Listen(ctx context.Context, handle func(context.Context, T) error) error
}
```

The reusable transport ports, provider adapters, and raw broker client belong in Erebor when implemented. Their public API and package layout must be defined there, not invented locally in Lab. Domain event contracts and handlers stay here. Ownership: [platform.md](./platform.md#messaging).

## Event contracts

The wire contract is shared by publisher and listener, so it lives in its own package — one package per event version, one file per event. Sharing the two directions within one module does not make it a cross-domain contract:

- Module-owned contract: `internal/<domain>/event/<event>_v<n>/`, at the module root regardless of the delivery layout.
- Contract used by two or more domains: `internal/shared/event/<event>_v<n>/`.
- Never place event contracts inside `delivery/`, `http/`, or `listener/`.

```
internal/<domain>/
  event/
    <event>_v<n>/
      <event>_v<n>.go     # topic/queue name + Message
```

```go
// internal/<domain>/event/order_created_v1/order_created_v1.go
package order_created_v1

const Topic = "orders.created.v1"

type Item struct {
	SKU      string
	Quantity int
}

type Message struct {
	OrderID string
	Items   []Item
}
```

**Rules:**

- ✅ Topic name lives with the contract as a constant. Never a string literal at the publish or subscribe call site.
- ✅ Version in the package and in the topic (`order_created_v1` ↔ `orders.created.v1`).
- ✅ Only primitives and plain structs cross the boundary: timestamps as RFC 3339 strings, enums as strings, IDs as strings.
- ✅ Breaking change = new package + new topic. Both versions coexist while consumers migrate.
- ❌ No domain model, DB row, or internal type in the contract. Publisher and listener each map to and from it.
- ❌ No listener- or publisher-specific fields in the contract — it describes the event, not who reads it.

## Publisher (outbound)

- The usecase depends on the `Publisher` port, never on the broker SDK.
- The key is the ordering key: the same aggregate ID keeps related events on the same partition.
- A publish failure is mapped to an internal error with `customerr.Internal(message, err)`. If publishing must not fail the usecase, treat it as a best-effort side effect and log it. Best-effort describes failure handling, not asynchronous execution.
- The concrete adapter is built in `main` and passed into the module's composition root.

```go
// usecase
if err := u.pub.Publish(ctx, order_created_v1.Topic, order.ID, order_created_v1.Message{
	OrderID: order.ID,
	Items:   items,
}); err != nil {
	return customerr.Internal("failed to publish order created", err)
}
```

## Listener (inbound)

One package per consumed event, versioned in the folder and package name. A breaking payload change adds `on_<event>_v2` rather than mutating v1:

```
<module>/
  listener/
    on_<event>_v<n>/
      listener.go       # Listener + New + Handle
      ...               # what's needed
```

- `Listener` is the struct, `New(deps...) *Listener` the constructor, `Handle(ctx, <event>.Message) error` the only entry point the transport calls.
- `New` assigns injected dependencies without checking them for `nil`; correct wiring belongs to the composition root. Return an error only if construction performs an operation that can actually fail, not for dependency-presence guards. See [coding-patterns.md](./coding-patterns.md#constructors).
- The domain listener package never owns the wire type and never imports the broker SDK — the reusable Erebor transport adapter, once implemented, decodes and calls `Handle`.
- Keep `Handle` thin: map the event to usecase input and delegate. Repositories, transactions, and business state machines stay behind the usecase. Broker types stay inside the adapter.

Listener only → keep it flat at `<module>/listener/on_<event>_v<n>/`. HTTP and an inbound listener in the same module → use `<module>/delivery/http/` and `<module>/delivery/listener/on_<event>_v<n>/`, without an intermediate `queue/` folder. A publisher alone does not trigger the split: an HTTP-only module that publishes stays flat (`http/`). Events remain outside the delivery folders in either layout. See [architecture.md](./architecture.md#delivery-mechanism-layout).

```go
type Listener struct {
	uc *usecase.Usecase
}

func New(uc *usecase.Usecase) *Listener {
	return &Listener{uc: uc}
}

func (l *Listener) Handle(ctx context.Context, message order_created_v1.Message) error {
	return l.uc.ProcessOrder(ctx, usecase.ProcessOrderInput{OrderID: message.OrderID})
}
```

**Failure semantics:**

- The required adapter contract is: returning an error stops consumption and skips the ack/commit so the message can be redelivered according to the broker's policy. Use it for infrastructure failures and unparseable messages; verify this behavior in Erebor's adapter tests before adopting a provider.
- A failure scoped to one record is logged and skipped inside `Handle`; the message is committed and the batch continues.
- Delivery is at-least-once, so `Handle` must be idempotent (upserts, replace-by-key, dedupe).

Every listener's `Handle` requires tests beside its implementation, including success, failure/skip behavior, and idempotency. Broker decode and ack/redelivery semantics belong in the adapter's tests. Usecase tests do not replace listener tests. Full coverage and placement rules: [testing.md](./testing.md).

## Wiring in main

The module's composition root exposes every listener it owns through one `Listeners` struct. Building a listener is wiring, not startup — nothing consumes yet.

```go
// <module>/<module>.go
type Listeners struct {
	OnOrderCreatedV1 *on_order_created_v1.Listener
	OnOrderPaidV1    *on_order_paid_v1.Listener
}

func New(db *sqlx.DB, pub messaging.Publisher) (*Listeners, error) {
	// repositories, transaction manager, usecase, then each listener
}
```

`Listen` blocks — it loops over the topic until the context is canceled. **Register each listener in `main`, one goroutine per topic.** Two listeners in the same goroutine means the second topic is never consumed.

```go
// cmd/<service>/main.go
listeners, err := <module>.New(db, pub)
if err != nil {
	return err
}

shutdownErrCh := make(chan error, 1)

go func() {
	if err := listener.New[order_created_v1.Message](reader(order_created_v1.Topic)).
		Listen(ctx, listeners.OnOrderCreatedV1.Handle); err != nil {
		shutdownErrCh <- err
	}
}()

go func() {
	if err := listener.New[order_paid_v1.Message](reader(order_paid_v1.Topic)).
		Listen(ctx, listeners.OnOrderPaidV1.Handle); err != nil {
		shutdownErrCh <- err
	}
}()
```

The same `ctx` from `signal.NotifyContext` stops every listener on SIGINT/SIGTERM. A failing listener pushes to the error channel so `main` exits non-zero instead of dying silently. Resource cleanup (DB, broker clients) stays in `shutdown`.

## Related

- [Architecture](./architecture.md#delivery-mechanism-layout) — where the mechanism folder lives
- [Infrastructure: Erebor](./platform.md#messaging) — ownership and messaging availability
- [External integrations](./external-integrations.md) — why messaging is not a `client`
- [Versioning](./versioning.md) — event versions at the caller-facing boundary
