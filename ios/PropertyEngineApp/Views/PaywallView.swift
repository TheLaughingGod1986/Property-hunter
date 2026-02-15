import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Header
                VStack(spacing: 8) {
                    Image(systemName: "crown")
                        .font(.system(size: 48))
                        .foregroundStyle(.yellow)
                    Text("Upgrade to Pro")
                        .font(.title.bold())
                    Text("Unlock the full property investment toolkit")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Feature list
                VStack(alignment: .leading, spacing: 12) {
                    FeatureRow(icon: "infinity", text: "Unlimited properties")
                    FeatureRow(icon: "person.2", text: "Collaborate with partners")
                    FeatureRow(icon: "camera", text: "Upload viewing photos")
                    FeatureRow(icon: "square.and.arrow.up", text: "Export to CSV")
                    FeatureRow(icon: "clock", text: "No data retention limit")
                }
                .padding(.horizontal, 32)

                Spacer()

                // Price
                VStack(spacing: 4) {
                    Text("£9.99/month")
                        .font(.title2.bold())
                    Text("Cancel anytime")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // Subscribe button
                Button {
                    Task { await subscribe() }
                } label: {
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Subscribe Now")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 32)
                .disabled(isLoading)

                Button("Maybe Later") { dismiss() }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.bottom)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func subscribe() async {
        isLoading = true
        // In production: call /api/v1/subscriptions/checkout
        // and open the returned URL in Safari/SFSafariViewController
        isLoading = false
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            Text(text)
                .font(.body)
        }
    }
}
