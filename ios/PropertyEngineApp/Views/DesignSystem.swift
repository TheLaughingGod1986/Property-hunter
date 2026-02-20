import SwiftUI

// MARK: - App Gradient Background

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.08, blue: 0.20),
                    Color(red: 0.08, green: 0.04, blue: 0.22),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Ambient blobs
            Circle()
                .fill(Color.blue.opacity(0.18))
                .frame(width: 320)
                .blur(radius: 80)
                .offset(x: -100, y: -200)

            Circle()
                .fill(Color.purple.opacity(0.15))
                .frame(width: 260)
                .blur(radius: 70)
                .offset(x: 120, y: 80)
        }
    }
}

// MARK: - Glass Card Modifier

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let status: PropertyStatus

    var color: Color {
        switch status {
        case .watching:      return .blue
        case .viewingBooked: return .orange
        case .offerMade:     return .green
        case .rejected:      return .red
        case .completed:     return .teal
        }
    }

    var body: some View {
        Label(status.displayName, systemImage: status.iconName)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.18))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: 1))
    }
}

// MARK: - Metric Pill

struct MetricPill: View {
    let label: String
    let value: String
    var color: Color = .blue

    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassCard(cornerRadius: 12)
    }
}
