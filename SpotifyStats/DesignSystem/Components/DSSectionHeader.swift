import SwiftUI

struct DSSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: DSSpacing.sm) {
            Text(title)
                .font(DSTypography.sectionTitle)
                .foregroundStyle(DSColors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: DSSpacing.sm)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(DSTypography.label)
                    .tint(DSColors.accentText)
                    .frame(minHeight: DSSpacing.minimumTapTarget)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack {
        DSSectionHeader(title: "Overview")
        DSSectionHeader(title: "Top artists", actionTitle: "See all") {}
    }
    .padding()
    .preferredColorScheme(.dark)
}
