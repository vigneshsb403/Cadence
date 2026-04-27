import SwiftUI

/// A simple progress bar component
struct ProgressBar: View {
    let percent: Double
    var tint: Color = .accentColor

    private var clamped: Double {
        min(100, max(0, percent))
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Track (background)
                Capsule()
                    .fill(Color.secondary.opacity(0.2))

                // Fill (foreground)
                Capsule()
                    .fill(tint)
                    .frame(width: geometry.size.width * (clamped / 100))
            }
        }
        .frame(height: 6)
        .accessibilityValue("\(Int(clamped)) percent")
    }
}
