import SwiftUI

struct SettingsCard<Content: View>: View {
    let title: String
    var onReset: (() -> Void)?
    @ViewBuilder let content: Content
    @Environment(\.panelTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            VStack(alignment: .leading, spacing: 10) { content }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(theme.border))
        }
    }

    private var header: some View {
        HStack {
            Text(title).foregroundColor(theme.secondaryText)
            Spacer()
            if let onReset {
                Button(action: onReset) {
                    Label("Default", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.plain)
                .foregroundColor(theme.accent)
                .help("Put these settings back to default")
                .accessibilityLabel("Reset \(title) to default")
            }
        }
        .font(.system(size: 11, weight: .semibold))
        .frame(height: 14)
        .padding(.horizontal, 4)
    }
}

extension PetSettings {
    func resetAction(for section: SettingsSection) -> (() -> Void)? {
        isDefault(section) ? nil : { self.reset(section) }
    }
}

struct SettingToggle: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
    }
}

struct SettingSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: (Double) -> String
    @Environment(\.panelTheme) private var theme

    var body: some View {
        HStack(spacing: 10) {
            Text(title).frame(width: 104, alignment: .leading)
            Slider(value: steppedValue, in: range)
                .controlSize(.small)
                .accessibilityLabel(title)
                .accessibilityValue(format(value))
            Text(format(value))
                .monospacedDigit()
                .foregroundColor(theme.secondaryText)
                .frame(width: 46, alignment: .trailing)
        }
    }

    // Rounds to `step` here, because a stepped Slider draws a tick mark for every value.
    private var steppedValue: Binding<Double> {
        Binding(get: { value }, set: { value = ($0 / step).rounded() * step })
    }
}

enum ValueFormat {
    static func multiplier(_ value: Double) -> String { String(format: "%.1f×", value) }
    static func seconds(_ value: Double) -> String {
        value < 60 ? "\(Int(value)) s" : String(format: "%d:%02d", Int(value) / 60, Int(value) % 60)
    }
}
