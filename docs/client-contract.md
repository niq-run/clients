# The client contract

This is the short version of what a client may rely on. The authoritative guide
lives in the core repository:
[`doc/how-to-build-a-client.md`](https://github.com/niq-run/niq/blob/dev/doc/how-to-build-a-client.md).

## Who launches whom

```
client ──(1) resolve──> niq CLI ──(2) start──> gateway (control plane)
   │                                              │
   └──(3) HTTP + SSE ─────────────────────────────┘
```

1. **Resolve.** `NIQ_GATEWAY_URL` → `niq status --json` (`gateway.url`) →
   `~/.niq/shell.json` (`addr`) → `127.0.0.1:9527`.
2. **Start if needed.** `niq` with no arguments starts the control plane in the
   background and reports on it when it is already running. `niq w` runs the
   browser shell in the foreground; `niq stop` stops the control plane.
3. **Speak the API.** Everything below is plain HTTP; the stream is SSE.

## Control plane

| Endpoint | Notes |
|---|---|
| `GET /api/context` | `{mode: "control" \| "project", project?, bus_port?}` |
| `GET /api/projects` | `[{id, running, ports{bus,webui}, dir, created_at}]` |
| `POST /api/projects/{id}/{start\|stop\|restart}` | start/restart answer with ports |
| `POST /api/projects` | `{id, template}` — create and start |
| `POST /api/projects/link` | `{path}` — link an existing directory |
| `GET /api/projects/dirs?path=` | server-side directory browser |
| `GET/POST /api/templates`, `GET/PUT/DELETE /api/templates/{name}` | template catalog |
| `POST /api/templates/import` | multipart `.zip` |
| `GET/PUT /api/providers` | `provider.json` verbatim |

## Project data plane (`/p/{id}/api/…`)

| Endpoint | Notes |
|---|---|
| `GET /workers` | roster: `id, type, label, online, managed, placement, state, params, publish_allow, subscribe_allow, credential` |
| `GET /stream` | SSE: `event: watermark` then `data: {event}` frames; `:` heartbeats |
| `GET /events/before/{id}?limit=&trace=&worker=…` | history, newest first |
| `GET /events/by-request/{rid}` | an invocation + its answer |
| `POST /input` | `{content:[blocks], targets:[…], target, input_mode}` |
| `POST /abort` | `{target}` |
| `GET/POST /workers/{wid}/provider[s]` | reason worker model switch |
| `POST /workers/{wid}/{start\|stop\|restart\|suspend\|resume}` | lifecycle |
| `PUT /workers/{wid}/{meta\|params\|allow}` | display metadata, params, ACL |
| `POST /workers/{wid}/event` | publish an event to a worker; returns `request_id` |
| `GET/POST/DELETE /workers/{wid}/mounts…` | workspace mounts |
| `GET /workers/{wid}/context` | `context.status` snapshot |
| `POST /workers/create`, `DELETE /workers/{wid}`, `POST /workers/{wid}/archived` | create / remove / archive |
| `GET /approvals`, `POST /approvals/{id}/decision` | approvals |
| `GET/PUT/DELETE /programs…` | programs |
| `POST /upload` | multipart, field `file` |

## Events

```json
{"id":"…","type":"worker.input","worker_id":"webui","target_worker_id":"niq",
 "request_id":"…","trace_id":"…","timestamp":1795634836,"transient":false,
 "recipients":["niq"],"payload":{…},"specversion":"niq/1.0"}
```

- The human's own messages are `worker.input` with `worker_id == "webui"`.
- A reply is `reason.response`; its `payload.meta.usage` carries the round's
  context accounting (`context_window`, `input_tokens`, `output_tokens`,
  `cache_read_tokens`, `cache_hit_percent`, `breakdown[]`, `model`).
- Tool calls are domain-typed events (the capability's own name, e.g. `bash`,
  `run`, `directory.search`) carrying a `request_id`; `request.completed` /
  `failed` / `rejected` answer them, and `request.progressed` streams partial
  output.
- `transient: true` events (the `*_delta` streams) are never persisted; they are
  for live rendering only.

## "Ask" — how to query a worker

Some reads are bus capabilities rather than HTTP endpoints (readme, MCP servers,
context, mounts). The pattern is:

1. `POST /workers/{wid}/event {type, payload}` → `{request_id}`;
2. poll `GET /events/by-request/{request_id}` until a `request.completed` /
   `failed` / `rejected` appears;
3. for `completed`, the answer is `payload.result` (or the payload itself for
   object replies).

Timeouts matter: mutations (e.g. `mcp.server.add`) connect to a remote server
before replying, so allow 30s+; a read is usually under a second.
