import SwiftUI

struct SmartbandView: View {
    @State private var isScanningPreview = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "BLE HARDWARE LINK", title: "Smartband Interface")
                HUDPanel(accent: HunterTheme.neonCyan) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BLUETOOTH ENGINE: READY FOR STAGE 4").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundStyle(HunterTheme.neonCyan)
                            Text("No Smartband Connected").font(.system(size: 20, weight: .bold, design: .rounded)).foregroundStyle(HunterTheme.textPrimary)
                            Text("CoreBluetooth live scanner activates in Stage 4.").font(.system(size: 12)).foregroundStyle(HunterTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "antenna.radiowaves.left.and.right").font(.largeTitle).foregroundStyle(HunterTheme.neonCyan)
                    }
                    Button { HapticEngine.tap(); isScanningPreview.toggle() } label: {
                        HStack {
                            Image(systemName: isScanningPreview ? "stop.circle.fill" : "dot.radiowaves.left.and.right")
                            Text(isScanningPreview ? "STOP BLE DISCOVERY" : "SCAN FOR NEARBY BLE BANDS")
                        }
                        .font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(HunterTheme.voidBlack)
                        .frame(maxWidth: .infinity).padding(.vertical, 12).background(HunterTheme.cyanBlueGradient, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                HUDPanel(accent: HunterTheme.amberAlert) {
                    HUDSectionHeader(tag: "PROTOCOL NOTICE", title: "Compatibility Layer", accent: HunterTheme.amberAlert)
                    Text("Many smartbands use proprietary BLE protocols or require their official companion app for initial setup. In Stage 4, ARISE BAND will scan your band's real GATT UUIDs before mapping telemetry in Stage 5.")
                        .font(.system(size: 13)).foregroundStyle(HunterTheme.textSecondary)
                }
            }
            .padding(16)
        }
    }
}
