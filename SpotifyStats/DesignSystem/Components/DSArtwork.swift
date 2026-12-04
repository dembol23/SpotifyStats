import SwiftUI

struct DSArtwork: View {
    enum Shape { case square, circle }

    let url: URL?
    var size: CGFloat = 56
    var shape: Shape = .square
    var placeholderIcon = "music.note"
    var accessibilityTitle: String? = nil

    var body: some View {
        Group {
            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .empty:
                        placeholder.overlay { ProgressView().tint(DSColors.textSecondary) }
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: shape == .circle ? size / 2 : DSRadius.sm))
        .accessibilityLabel(accessibilityTitle ?? "")
        .accessibilityHidden(accessibilityTitle == nil)
    }

    private var placeholder: some View {
        Rectangle()
            .fill(DSColors.surfaceElevated)
            .overlay {
                Image(systemName: placeholderIcon)
                    .font(.system(size: size * 0.35))
                    .foregroundStyle(DSColors.textSecondary)
            }
    }
}

#Preview {
    HStack(spacing: DSSpacing.md) {
        DSArtwork(url: nil, size: 72)
        DSArtwork(url: nil, size: 72, shape: .circle, placeholderIcon: "person.fill")
    }
    .padding()
    .preferredColorScheme(.dark)
}
