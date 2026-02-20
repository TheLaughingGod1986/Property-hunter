import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Glass background gradient
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.10, blue: 0.25),
                        Color(red: 0.10, green: 0.05, blue: 0.30),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Decorative blobs
                Circle()
                    .fill(Color.purple.opacity(0.25))
                    .frame(width: 280)
                    .blur(radius: 60)
                    .offset(x: -80, y: -180)

                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 220)
                    .blur(radius: 50)
                    .offset(x: 100, y: 100)

                ScrollView {
                    VStack(spacing: 28) {

                        // Crown header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(.ultraThinMaterial)
                                    .frame(width: 96, height: 96)
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 44))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.yellow, .orange],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }

                            Text("Upgrade to Pro")
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)

                            Text("Unlock the full property investment toolkit")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.75))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 24)

                        // Feature cards
                        VStack(spacing: 10) {
                            GlassFeatureRow(icon: "infinity",                   color: .blue,   text: "Unlimited properties")
                            GlassFeatureRow(icon: "person.2.fill",              color: .purple, text: "Collaborate with partners")
                            GlassFeatureRow(icon: "camera.fill",                color: .pink,   text: "Upload viewing photos")
                            GlassFeatureRow(icon: "chart.line.uptrend.xyaxis",  color: .green,  text: "Past & future growth analytics")
                            GlassFeatureRow(icon: "square.and.arrow.up",        color: .orange, text: "Export to CSV")
                            GlassFeatureRow(icon: "clock.arrow.circlepath",     color: .teal,   text: "No data retention limit")
                        }
                        .padding(.horizontal)

                        // Pricing card
                        VStack(spacing: 6) {
                            Text("£5.99")
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("per month · cancel anytime")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                        .padding(.horizontal)

                        // Subscribe button
                        Button {
                            Task { await subscribe() }
                        } label: {
                            Group {
                                if isLoading {
                                    ProgressView()
                                        .tint(.white)
                                        .frame(maxWidth: .infinity)
                                } else {
                                    Label("Subscribe Now", systemImage: "crown.fill")
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .font(.headline)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .padding(.horizontal)
                        .disabled(isLoading)

                        Button("Maybe Later") { dismiss() }
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.bottom, 32)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.white.opacity(0.7))
                    }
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

struct GlassFeatureRow: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.25))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .font(.system(size: 16, weight: .semibold))
            }
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: "checkmark")
                .font(.caption.bold())
                .foregroundStyle(.green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

// Retained for any legacy references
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
