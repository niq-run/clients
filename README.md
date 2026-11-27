# niq clients

Third-party clients for [niq](https://github.com/niq-run/niq).

## What lives where

The **core** repository (`niq-run/niq`) owns the product: the CLI (`niq`), the
control plane and gateway, the **WebUI** it serves, the **TUI**, and one
installable **desktop shell** (`app/client/desktop`, Tauri + the CLI as a
sidecar, which loads the gateway's own WebUI). Its scope is deliberately narrow
and its review bar is high.

**This** repository is where everything else happens. It is open to a much wider
set of contributions: native clients, mobile clients, alternative front-ends,
editor integrations, experiments.

| Directory | What it is | Status |
|---|---|---|
| [`macos/`](macos/) | Native macOS app — SwiftUI + Liquid Glass, reproduces the WebUI's screens, menu bar item | shipping |
| [`shared/brand/`](shared/brand/) | The wordmark font subset, logo SVGs and icon sources, so every client looks like niq | — |
| [`docs/client-contract.md`](docs/client-contract.md) | What a client may rely on (short version; the core has the full guide) | — |

Reserved for later, same shape as `macos/` — one directory per client, with its
own README, build entry point and `dist/` output:

- `ios/`, `android/` — mobile clients against the same gateway API;
- `windows/`, `linux/` — native desktop clients;
- `web/` — an alternative front-end (e.g. its own UI bundled with Electron)
  using the gateway API;
- `vscode/`, `jetbrains/` — editor integrations.

To add one: create the directory, write a README that states the client's shape,
its build command and the oldest core it supports, and follow
[`CONVENTIONS.md`](CONVENTIONS.md).

## Two ways to build a client

1. **Native UI** (`macos/`): rebuild the screens in the platform's toolkit. Best
   integration, most work per platform.
2. **Web UI, own shell**: reuse the gateway's WebUI (or write your own) and ship
   a wrapper that launches the CLI. The core's `desktop` shell is the reference
   implementation of this shape; a client here can take it further (its own
   branding, extra panes, terminal integration).

Either way the rules are the same: the client talks HTTP + SSE to the gateway,
never re-implements auth or state, and never bundles a second copy of the
official WebUI.

## Build

Each client is self-contained; there is no top-level build.

```sh
# macOS app — Command Line Tools only, no Xcode needed
macos/publish/build.sh && ./bin/miq
```

Outputs go to `dist/` at the repository root and are git-ignored.

## Layout

```
clients/
├── README.md              this file
├── CONVENTIONS.md         the rules a client follows
├── docs/                  the API contract, in brief
├── shared/brand/          wordmark font, logos, icon sources
└── macos/                 the native macOS client
    ├── Sources/           Core / State / Design / Shell / Features / App
    ├── Resources/         bundled fonts
    ├── publish/           build.sh + the miq launcher
    └── README.md          its own architecture notes
```

## Conventions

Read [`CONVENTIONS.md`](CONVENTIONS.md) before writing code: gateway-only,
discover-then-decide, feature-probe rather than version-gate, and honest state.
