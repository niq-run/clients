# Brand

Assets a client needs to look like niq, copied from the core repository
(`app/client/webui/assets/src/assets`) so a client does not depend on a core
checkout to build.

| File | Use |
|---|---|
| `SometypeMono-Logo.woff2` | the WebUI's logo font subset (woff2, web) |
| `SometypeMonoLogo.ttf` | the same subset as TTF, for AppKit/CoreText |
| `niq_logo.svg` | the wordmark, dark background |
| `niq_logo_reverse.svg` | the wordmark, light background |
| `pin.svg` / `pinw.svg` | the small "pin" pattern mark (dark / light) |
| `niq_icon.svg` | the app icon source: the three-cube mark on black |
| `AppIcon.icns` | the macOS bundle icon, built from `niq_icon.svg` |

## The app icon

The icon is the three-cube mark on black: white top faces, `#DFDFDF` left and
`#C4C4C4` right, no outline. `niq_icon.svg` is the source; `AppIcon.icns`
carries the ten sizes macOS wants (16 → 512@2x). The artwork is square and
**not** rounded — macOS masks app icons itself.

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
