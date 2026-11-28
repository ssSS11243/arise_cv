import SwiftUI

struct SmartbandView: View {
    @State private var isScanningPreview = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "BLE HARDWARE LINK", title: "Smartband Interface")
                
                // Connection Status Card
                HUDPanel(accent: HunterTheme.neonCyan) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BLUETOOTH ENGINE: STAGE 1 UI")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.neonCyan)
                            Text("No Smartband Connected")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(HunterTheme.textPrimary)
                            Text("CoreBluetooth live scanner activates in Stage 4.")
                                .font(.system(size: 12))
                                .foregroundStyle(HunterTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.largeTitle)
                            .foregroundStyle(HunterTheme.neonCyan)
                    }
                    
                    Button {
                        HapticEngine.tap()
                        isScanningPreview.toggle()
                    } label: {
                        HStack {
                            Image(systemName: isScanningPreview ? "stop.circle.fill" : "dot.radiowaves.left.and.right")
                            Text(isScanningPreview ? "STOP BLE DISCOVERY" : "SCAN FOR NEARBY BLE BANDS")
                        }
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.voidBlack)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(HunterTheme.cyanBlueGradient, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                
                // Device Compatibility Notice
                HUDPanel(accent: HunterTheme.amberAlert) {
                    HUDSectionHeader(tag: "PROTOCOL NOTICE", title: "Compatibility Layer", accent: HunterTheme.amberAlert)
                    Text("Many fitness bands use encrypted or proprietary GATT characteristics and require their official companion app for initial pairing or Apple Health sync. In Stage 4, ARISE BAND will inspect your band's real advertised UUIDs so we can map your exact device protocol in Stage 5 without inventing readings.")
                        .font(.system(size: 13))
                        .foregroundStyle(HunterTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                // Discovered Devices Container
                HUDPanel(accent: HunterTheme.electricBlue) {
                    HUDSectionHeader(tag: "DISCOVERY RADAR", title: "Nearby BLE Peripherals", accent: HunterTheme.electricBlue)
                    
                    VStack(spacing: 10) {
                        Image(systemName: "wave.3.right.circle")
                            .font(.system(size: 36))
                            .foregroundStyle(HunterTheme.textMuted)
                        Text(isScanningPreview ? "Ready for CoreBluetooth CBCentralManager in Stage 4..." : "Tap Scan above once Stage 4 BLE Engine is enabled.")
                            .font(.system(size: 13))
                            .foregroundStyle(HunterTheme.textMuted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                }
            }
            .padding(16)
        }
    }
}
