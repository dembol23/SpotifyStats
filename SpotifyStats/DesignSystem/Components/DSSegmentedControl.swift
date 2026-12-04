import SwiftUI
import UIKit

struct DSSegmentedControl<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    let accessibilityTitle: String

    init(
        options: [Option],
        selection: Binding<Option>,
        title: @escaping (Option) -> String,
        accessibilityTitle: String = "Options"
    ) {
        self.options = options
        self._selection = selection
        self.title = title
        self.accessibilityTitle = accessibilityTitle
        DSSegmentedControlAppearance.configure()
    }

    var body: some View {
        Picker(accessibilityTitle, selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(title(option))
                    .tag(option)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .padding(DSSpacing.xs)
        .background(DSColors.segmentedBackground)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.lg))
    }
}

@MainActor
private enum DSSegmentedControlAppearance {
    private static let configuration: Void = {
        let appearance = UISegmentedControl.appearance()
        let size = DSTypography.segmentFontSize
        appearance.selectedSegmentTintColor = DSColors.accentUIColor
        appearance.setTitleTextAttributes([
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: size, weight: .semibold)
        ], for: .selected)
        appearance.setTitleTextAttributes([
            .foregroundColor: UIColor.secondaryLabel,
            .font: UIFont.systemFont(ofSize: size, weight: .regular)
        ], for: .normal)
        appearance.setTitleTextAttributes([
            .font: UIFont.systemFont(ofSize: size, weight: .semibold)
        ], for: .highlighted)
    }()

    static func configure() { _ = configuration }
}

#Preview("Dark") {
    @Previewable @State var selection = "4 Weeks"
    DSSegmentedControl(
        options: ["7 Days", "4 Weeks", "6 Months", "Year"],
        selection: $selection,
        title: { $0 },
        accessibilityTitle: "Time range"
    )
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Light") {
    @Previewable @State var selection = "Artists"
    DSSegmentedControl(options: ["Artists", "Tracks", "Albums"], selection: $selection, title: { $0 })
        .padding()
        .preferredColorScheme(.light)
}
