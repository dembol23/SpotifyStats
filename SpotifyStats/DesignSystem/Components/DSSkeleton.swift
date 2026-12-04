import SwiftUI

/// A decorative loading placeholder. Give the loading section a separate accessible status.
struct DSSkeleton: View {
    var width: CGFloat? = nil
    var height: CGFloat = 16
    var cornerRadius: CGFloat = DSRadius.sm

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulsing = false

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(DSColors.placeholder)
            .frame(width: width, height: height)
            .opacity(reduceMotion ? 1 : pulsing ? 0.45 : 1)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulsing)
            .onAppear { pulsing = !reduceMotion }
            .onChange(of: reduceMotion) { _, value in pulsing = !value }
            .onDisappear { pulsing = false }
            .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: DSSpacing.md) {
        ForEach(0..<3) { _ in
            HStack(spacing: DSSpacing.sm) {
                DSSkeleton(width: 48, height: 48)
                VStack(alignment: .leading, spacing: DSSpacing.xs) {
                    DSSkeleton(height: 14)
                    DSSkeleton(width: 100, height: 10)
                }
            }
        }
    }
    .padding()
    .preferredColorScheme(.dark)
}
