import SwiftUI

struct LoggedOutDashboardView: View {
    @State private var showingAuth = false
    @State private var startRegistering = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // App header
                VStack(spacing: 8) {
                    Image(systemName: "building.2.crop.circle")
                        .font(.system(size: 56))
                        .foregroundStyle(.blue)
                    Text("Property Engine")
                        .font(.largeTitle.bold())
                    Text("UK Property Investment Decisions")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 48)
                .padding(.bottom, 32)

                // Free tier info card — what a free account gives you
                freeTierCard
                    .padding(.horizontal, 24)

                Spacer()

                // Primary and secondary CTAs
                VStack(spacing: 12) {
                    Button {
                        startRegistering = false
                        showingAuth = true
                    } label: {
                        Text("Sign In")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Button {
                        startRegistering = true
                        showingAuth = true
                    } label: {
                        Text("Create Free Account")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showingAuth) {
            AuthView(initialMode: startRegistering ? .register : .signIn)
        }
    }

    private var freeTierCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Free account includes")
                .font(.headline)

            VStack(alignment: .leading, spacing: 10) {
                TierFeatureRow(icon: "house.fill", text: "Analyse up to 3 properties")
                TierFeatureRow(icon: "chart.bar.fill", text: "Investment scoring & yield analysis")
                TierFeatureRow(icon: "mappin.circle.fill", text: "Postcode & area data")
                TierFeatureRow(icon: "arrow.up.right.circle.fill", text: "Upgrade anytime for unlimited deals")
            }
        }
        .padding(20)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct TierFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 22)
            Text(text)
                .font(.subheadline)
        }
    }
}
