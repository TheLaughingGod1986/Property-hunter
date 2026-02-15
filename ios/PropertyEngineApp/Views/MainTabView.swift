import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            PropertyListView()
                .tabItem {
                    Label("Properties", systemImage: "house")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
