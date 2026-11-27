# Client conventions

A niq client is a **gateway client**. These rules keep one protocol, one source
of truth, and a client that keeps working when the core moves.

## 1. Talk to the gateway, nothing else

A client starts or finds the `niq` CLI and then speaks HTTP + SSE to the gateway:

- control plane: `GET /api/projects`, `/api/projects/{id}/{start|stop|restart}`,
  `/api/templates…`, `/api/providers`, `/api/context`;
- project data plane: `/p/{id}/api/workers`, `/events/before/{id}`, `/stream`
  (SSE), `/input`, `/abort`, `/approvals…`, `/programs…`, `/upload`, and the
  worker management endpoints.

Never open the project's own loopback port directly. A project is reached
*through* the gateway at `/p/{id}/`, because that path is what the gateway
forwards (and what works when the gateway is remote). See
[`docs/client-contract.md`](docs/client-contract.md).

## 2. Do not re-implement the core

- No auth, no TLS, no port discovery, no process supervision, no state store.
- Do not read or write `~/.niq` internals except by running the CLI
  (`niq status --json` is the sanctioned snapshot).
- If the UI needs behaviour the API does not expose, the fix belongs in the
  core, not in the client.

## 3. Discover, then decide

Resolve the gateway in this order:

1. `--gateway <url>` / `NIQ_GATEWAY_URL` (explicit override, for development);
2. `niq status --json` → `gateway.url`;
3. `~/.niq/shell.json` → `{addr}` (the daemon's own record, no PATH needed);
4. default `http://127.0.0.1:9527`.

If nothing is listening, start it (`niq` with no arguments starts the control
plane in the background) and wait for `/api/projects` to answer.

## 4. Feature-probe, do not version-gate

The API is additive. When an endpoint or field may be absent, probe it and
degrade (hide the affordance) instead of comparing version strings. Every client
records the oldest core it supports, but must not refuse to run on a newer one.

## 5. The human is a peer on the bus

Human input is `worker.input` published by the `webui` worker
(`worker_id == "webui"`); replies are `reason.response`. A client that shows the
conversation must use the same alignment rule (the human's own messages on the
right) so one conversation reads the same in every client.

## 6. Packaging

- Bundle the CLI only when the client *is* the installable product (a shell
  client); a native client may assume `niq` is on `PATH` and offer `NIQ_BIN`.
- Never bundle a second copy of the WebUI: if a client needs the WebUI, load it
  from the gateway (`http://<gateway>/`) so there is exactly one build of it.
- Ad-hoc signing is fine for local use; a release needs a real identity and
  notarisation (macOS) or its platform equivalent.
- Keep generated output under `dist/` and git-ignore it.

## 7. Report state honestly

A client never fabricates liveness. If the stream is down, say so; if a worker
is offline, show it as offline; if a value is unknown, show `—`, not `0`.
