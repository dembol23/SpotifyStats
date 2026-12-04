import SwiftUI

struct DSBadge: View {
    enum Variant { case neutral, positive, warning, negative }

    let title: String
    var variant: Variant = .neutral
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: DSSpacing.xs) {
            if let systemImage {
                Image(systemName: systemImage).accessibilityHidden(true)
            }
            Text(title)
        }
        .font(DSTypography.caption.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, DSSpacing.sm)
        .padding(.vertical, DSSpacing.xs)
        .background(tint.opacity(0.12), in: Capsule())
    }

    private var tint: Color {
        switch variant {
        case .neutral: DSColors.textSecondary
        case .positive: DSColors.positive
        case .warning: DSColors.warning
        case .negative: DSColors.negative
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: DSSpacing.sm) {
        DSBadge(title: "New")
        DSBadge(title: "Up 4 positions", variant: .positive, systemImage: "arrow.up")
        DSBadge(title: "Pending", variant: .warning)
        DSBadge(title: "Failed", variant: .negative)
    }
    .padding()
    .preferredColorScheme(.dark)
}
