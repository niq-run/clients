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

The icon is the three-cube mark on black: white top faces, `#CCCCCC` left and
`#4D4D4D` right, no outline. `niq_icon.svg` is the source.

`AppIcon.icns` carries the ten sizes macOS wants (16 → 512@2x), drawn as a
full-bleed squircle: the tile touches all four edges and only the corners are
transparent (radius ≈ 22% of the canvas). Keep it that way — a flat *opaque*
square makes macOS 26+ composite the art onto its own light plate and shrink it,
which reads as an icon that does not fill its tile. (macOS still insets and
plates the artwork at 16–32 px: that is the system's own treatment for legacy
`.icns` icons and is not something the file can avoid.)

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
