import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 16) {

                        // Subscription card
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Subscription", icon: "crown.fill")

                            Button {
                                showingPaywall = true
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.yellow.opacity(0.2))
                                            .frame(width: 38, height: 38)
                                        Image(systemName: "crown.fill")
                                            .foregroundStyle(.yellow)
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Upgrade to Pro")
                                            .font(.subheadline.bold())
                                            .foregroundStyle(.white)
                                        Text("£5.99/month · unlimited properties")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.55))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.4))
                                }
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Button {
                                // In production: call /api/v1/subscriptions/portal
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.blue.opacity(0.2))
                                            .frame(width: 38, height: 38)
                                        Image(systemName: "creditcard.fill")
                                            .foregroundStyle(.blue)
                                    }
                                    Text("Manage Subscription")
                                        .font(.subheadline)
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                            }
                        }
                        .padding(20)
                        .glassCard()

                        // Free tier info
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Free Tier", icon: "gift.fill")

                            VStack(alignment: .leading, spacing: 8) {
                                InfoRow(icon: "house.fill",   color: .blue,  text: "Up to 3 properties")
                                InfoRow(icon: "clock.fill",   color: .orange, text: "Data retained for 3 weeks")
                                InfoRow(icon: "person.fill",  color: .teal,   text: "Single user only")
                            }
                        }
                        .padding(20)
                        .glassCard()

                        // Account
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Account", icon: "person.circle.fill")

                            Button(role: .destructive) {
                                Task { await authManager.logout() }
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.red.opacity(0.2))
                                            .frame(width: 38, height: 38)
                                        Image(systemName: "rectangle.portrait.and.arrow.right.fill")
                                            .foregroundStyle(.red)
                                    }
                                    Text("Sign Out")
                                        .font(.subheadline)
                                        .foregroundStyle(.red)
                                    Spacer()
                                }
                            }
                        }
                        .padding(20)
                        .glassCard()

                        // About
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeader(title: "About", icon: "info.circle.fill")
                            HStack {
                                Text("Version").foregroundStyle(.white.opacity(0.6))
                                Spacer()
                                Text("1.0.0").foregroundStyle(.white.opacity(0.4))
                            }
                            .font(.subheadline)
                        }
                        .padding(20)
                        .glassCard()
                    }
                    .padding()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }
}
