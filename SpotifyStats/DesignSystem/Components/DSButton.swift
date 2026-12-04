import SwiftUI

struct DSButton: View {
    enum Variant { case primary, secondary, destructive }

    let title: String
    var variant: Variant = .primary
    var systemImage: String? = nil
    var isLoading = false
    var isDisabled = false
    var fullWidth = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.sm) {
                if isLoading {
                    ProgressView().tint(foreground)
                        .accessibilityHidden(true)
                } else if let systemImage {
                    Image(systemName: systemImage).accessibilityHidden(true)
                }
                Text(title)
                    .multilineTextAlignment(.center)
            }
            .font(DSTypography.label)
            .padding(.horizontal, DSSpacing.md)
            .padding(.vertical, DSSpacing.sm)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(minHeight: DSSpacing.minimumTapTarget)
            .foregroundStyle(foreground)
            .background(background, in: RoundedRectangle(cornerRadius: DSRadius.lg))
            .overlay {
                if variant == .secondary {
                    RoundedRectangle(cornerRadius: DSRadius.lg)
                        .strokeBorder(DSColors.border, lineWidth: 1)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: DSRadius.lg))
        }
        .buttonStyle(PressStyle())
        .disabled(isDisabled || isLoading)
        .accessibilityValue(isLoading ? "Loading" : "")
    }

    private var background: Color {
        switch variant {
        case .primary: DSColors.accent
        case .secondary: DSColors.surface
        case .destructive: DSColors.destructiveBackground
        }
    }

    private var foreground: Color {
        switch variant {
        case .primary: DSColors.onAccent
        case .secondary: DSColors.textPrimary
        case .destructive: DSColors.onDestructive
        }
    }

    private struct PressStyle: ButtonStyle {
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .opacity(!isEnabled ? 0.5 : configuration.isPressed ? 0.8 : 1)
                .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: configuration.isPressed)
        }
    }
}

#Preview {
    VStack(spacing: DSSpacing.sm) {
        DSButton(title: "Connect Spotify", systemImage: "music.note") {}
        DSButton(title: "Import history", variant: .secondary) {}
        DSButton(title: "Delete history", variant: .destructive) {}
        DSButton(title: "Connecting…", isLoading: true) {}
        DSButton(title: "Unavailable", isDisabled: true) {}
    }
    .padding()
    .preferredColorScheme(.dark)
}
