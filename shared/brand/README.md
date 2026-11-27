# Brand

Assets a client needs to look like niq, copied from the core repository
(`app/client/webui/assets/src/assets`) so a client does not depend on a core
checkout to build.

| File | Use |
|---|---|
| `SometypeMono-Logo.woff2` | the WebUI's logo font subset (woff2, web) |
| `SometypeMonoLogo.ttf` | the same subset as TTF, for AppKit/CoreText |
| `niq_logo.svg` | the app icon, dark background |
| `niq_logo_reverse.svg` | the app icon, light background |
| `pin.svg` / `pinw.svg` | the small "pin" pattern mark (dark / light) |
| `AppIcon.icns` | the macOS bundle icon built from the logo |

## The wordmark

The brand is the word **niq**, set in Sometype Mono Bold, in the accent blue
`rgb(60,120,180)`.

The bundled font subset deliberately contains only the `n`, `i` and `p` glyphs.
A client renders the wordmark as those three characters **each mirrored
horizontally** — a mirrored `p` is a `q`. The WebUI's markup:

```html
<span style="transform:scaleX(-1)">n</span>
<span style="transform:scaleX(-1)">i</span>
<span style="transform:scaleX(-1)">p</span>
```

SwiftUI (`macos/Sources/Design/Logo.swift`) does the same with `scaleEffect(x:-1)`
after registering the TTF at launch. If the face cannot be loaded, fall back to
the system monospace — the lockup still reads correctly.

## The pin mark

`pin.svg` is a 3500×3500 canvas with three accent squares at (in units of 1000):
`(1.25, 0.5)`, `(2.0, 2.0)`, `(0.5, 2.0)`. It is small enough to redraw rather
than load — the macOS client draws it as three rectangles (`PinPattern`).
