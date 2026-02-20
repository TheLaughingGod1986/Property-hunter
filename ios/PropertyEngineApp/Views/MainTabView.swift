import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            PropertyListView()
                .tabItem {
                    Label("Properties", systemImage: "house.fill")
                }

            CollaborationTabView()
                .tabItem {
                    Label("Team", systemImage: "person.2.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(.blue)
    }
}
