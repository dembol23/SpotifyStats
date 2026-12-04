import SwiftUI

struct DSCard<Content: View>: View {
    var padding: CGFloat
    var showsBorder: Bool
    private let content: Content

    init(padding: CGFloat = DSSpacing.md, showsBorder: Bool = false, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.showsBorder = showsBorder
        self.content = content()
    }

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(DSColors.surface, in: RoundedRectangle(cornerRadius: DSRadius.lg))
            .overlay {
                if showsBorder {
                    RoundedRectangle(cornerRadius: DSRadius.lg)
                        .strokeBorder(DSColors.border, lineWidth: 1)
                }
            }
    }
}

#Preview {
    DSCard {
        VStack(alignment: .leading, spacing: DSSpacing.sm) {
            Text("Listening time").font(DSTypography.secondary)
            Text("128 h").font(DSTypography.metric)
            Text("This month").font(DSTypography.caption)
                .foregroundStyle(DSColors.textSecondary)
        }
    }
    .padding()
    .preferredColorScheme(.dark)
}
