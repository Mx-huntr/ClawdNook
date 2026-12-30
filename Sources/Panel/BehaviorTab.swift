import SwiftUI

/// Where Clawd lives and how he moves.
struct BehaviorTab: View {
    @ObservedObject var settings: PetSettings

    var body: some View {
        VStack(spacing: 14) {
            homeCard
            walkingCard
            parachuteCard
            styleCard
        }
    }

    private var homeCard: some View {
        SettingsCard(title: "Home", onReset: settings.resetAction(for: .home)) {
            Picker("Where he lives", selection: $settings.home) {
                ForEach(Home.allCases) { home in Text(home.title).tag(home) }
            }
        }
    }

    private var walkingCard: some View {
        SettingsCard(title: "Walking", onReset: settings.resetAction(for: .walking)) {
            SettingToggle(title: "Walk around", isOn: $settings.walksAround)
            Group {
                SettingSlider(title: "Speed", value: $settings.walkSpeed, range: 0.3...3, step: 0.1, format: ValueFormat.multiplier)
                SettingSlider(title: "Rest between", value: $settings.restDuration, range: 5...120, step: 5, format: ValueFormat.seconds)
            }
            .disabled(!settings.walksAround)
        }
    }

    private var parachuteCard: some View {
        SettingsCard(title: "Parachute", onReset: settings.resetAction(for: .parachute)) {
            SettingSlider(title: "Fall speed", value: $settings.fallSpeed, range: 0.3...3, step: 0.1, format: ValueFormat.multiplier)
            SettingSlider(title: "Wind", value: $settings.windStrength, range: 0...3, step: 0.1, format: ValueFormat.multiplier)
        }
    }

    private var styleCard: some View {
        SettingsCard(title: "Style changes", onReset: settings.resetAction(for: .styleChanges)) {
            SettingToggle(title: "Change style automatically", isOn: $settings.changesOutfit)
            SettingSlider(title: "Every", value: $settings.outfitInterval, range: 15...600, step: 15, format: ValueFormat.seconds)
                .disabled(!settings.changesOutfit)
        }
    }
}
