import SwiftUI

struct DSEmptyState: View {
    let title: String
    let message: String
    var systemImage = "tray"
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: DSSpacing.sm) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(DSColors.textSecondary)
                .accessibilityHidden(true)
            Text(title)
                .font(DSTypography.sectionTitle)
                .foregroundStyle(DSColors.textPrimary)
            Text(message)
                .font(DSTypography.secondary)
                .foregroundStyle(DSColors.textSecondary)
            if let actionTitle, let action {
                DSButton(title: actionTitle, fullWidth: false, action: action)
                    .padding(.top, DSSpacing.sm)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(DSSpacing.lg)
    }
}

#Preview {
    DSEmptyState(
        title: "No listening data",
        message: "Import your Spotify history to see more detailed statistics.",
        systemImage: "chart.bar",
        actionTitle: "Import history"
    ) {}
    .preferredColorScheme(.dark)
}
