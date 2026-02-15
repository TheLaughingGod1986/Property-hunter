import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section("Subscription") {
                    Button {
                        showingPaywall = true
                    } label: {
                        HStack {
                            Label("Upgrade to Pro", systemImage: "crown")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                    }

                    Button("Manage Subscription") {
                        // In production: call /api/v1/subscriptions/portal
                        // and open the returned URL
                    }
                }

                Section("Account") {
                    Button("Sign Out", role: .destructive) {
                        Task { await authManager.logout() }
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("0.1.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }
}
