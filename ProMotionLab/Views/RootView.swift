import SwiftUI

struct RootView: View {
    @State private var tab: AppTab = .display

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            Group {
                switch tab {
                case .display:
                    DisplayView()
                case .toolbox:
                    FPSMeterView()
                case .settings:
                    SettingsView()
                default:
                    PlaceholderView(tab: tab)
                }
            }
            .transition(.opacity)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(selection: $tab)
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    RootView()
}
