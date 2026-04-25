import SwiftUI

/// Root view for unauthenticated users.
///
/// Shows app identity, what the free tier includes, and exactly two CTAs:
/// Sign In and Create Free Account. No marketing copy, no before/after
/// sections, no trial-library preview, no subscription banners.
struct LoggedOutDashboardView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showingAuth = false
    @State private var authMode: AuthMode = .signIn

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                appHeader
                    .padding(.top, 48)
                    .padding(.bottom, 32)

                freeTierCard
                    .padding(.horizontal, 24)

                Spacer()

                ctaButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showingAuth) {
            AuthSheetView(mode: authMode)
                .environmentObject(authManager)
        }
    }

    // MARK: - Subviews

    private var appHeader: some View {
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
    }

    private var freeTierCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Free account includes")
                .font(.headline)

            VStack(alignment: .leading, spacing: 10) {
                DashboardFeatureRow(icon: "house.fill",           text: "Analyse up to 3 properties")
                DashboardFeatureRow(icon: "chart.bar.fill",       text: "Investment scoring & yield analysis")
                DashboardFeatureRow(icon: "mappin.circle.fill",   text: "Postcode & area data")
                DashboardFeatureRow(icon: "arrow.up.right.circle.fill", text: "Upgrade anytime for unlimited deals")
            }
        }
        .padding(20)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var ctaButtons: some View {
        VStack(spacing: 12) {
            Button {
                authMode = .signIn
                showingAuth = true
            } label: {
                Text("Sign In")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("logged-out-sign-in")

            Button {
                authMode = .register
                showingAuth = true
            } label: {
                Text("Create Free Account")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .accessibilityIdentifier("logged-out-create-account")
        }
    }
}

// MARK: - Supporting types

enum AuthMode { case signIn, register }

private struct DashboardFeatureRow: View {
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
