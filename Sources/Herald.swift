import SwiftUI

struct Herald: View {
    private static let portrait = Parade.spriteSheet?.cropping(to: CGRect(origin: .zero, size: Parade.cell))

    var body: some View {
        if let portrait = Self.portrait {
            Image(decorative: portrait, scale: 1)
                .resizable()
                .interpolation(.none)
                .scaledToFit()
                .accessibilityHidden(true)
        }
    }
}
