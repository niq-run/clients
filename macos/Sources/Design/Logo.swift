import SwiftUI

/// The niq wordmark.
///
/// The brand is set in Sometype Mono, but the bundled subset only carries the
/// `n` / `i` / `p` glyphs — the WebUI renders the wordmark as those three
/// characters **each mirrored horizontally**, which reads as "niq" (a mirrored
/// `p` is a `q`). We do the same here, against the same subset converted to TTF
/// and registered at launch (see `AppDelegate`).
///
/// If the face cannot be registered the glyphs fall back to the system
/// monospace, which keeps the lockup intact.
struct LogoWordmark: View {
    var size: CGFloat = 31
    var color: Color = Niq.accent

    private let glyphs = ["n", "i", "p"]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(glyphs, id: \.self) { glyph in
                Text(glyph)
                    .font(.custom("SometypeMono-Bold", size: size))
                    .scaleEffect(x: -1, y: 1)
            }
        }
        .foregroundStyle(color)
        .accessibilityLabel("niq")
        // The WebUI shifts the wordmark 3px left to optically align the
        // mirrored counters with the band's inset.
        .offset(x: -3)
        .fixedSize()
    }
}

/// The "pin" pattern mark from the brand: three accent squares on a 3.5×3.5
/// grid (the WebUI's pin.svg), drawn rather than shipped as an asset.
struct PinPattern: View {
    var size: CGFloat = 26
    var color: Color = Niq.accent

    var body: some View {
        let unit = size / 3.5
        ZStack(alignment: .topLeading) {
            Color.clear
            square(unit).offset(x: 1.25 * unit, y: 0.5 * unit)
            square(unit).offset(x: 2.0 * unit, y: 2.0 * unit)
            square(unit).offset(x: 0.5 * unit, y: 2.0 * unit)
        }
        .frame(width: size, height: size, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func square(_ side: CGFloat) -> some View {
        Rectangle().fill(color).frame(width: side, height: side)
    }
}
