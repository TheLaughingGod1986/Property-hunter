import WidgetKit
import SwiftUI

// MARK: - Widget Entry

struct PropertyWidgetEntry: TimelineEntry {
    let date: Date
    let topProperties: [WidgetProperty]
    let totalCount: Int
}

struct WidgetProperty: Identifiable {
    let id: String
    let address: String
    let price: String
    let score: Double
    let status: String
    let isBest: Bool
}

// MARK: - Timeline Provider

struct PropertyWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> PropertyWidgetEntry {
        PropertyWidgetEntry(
            date: Date(),
            topProperties: [
                WidgetProperty(id: "1", address: "123 High Street", price: "£350,000", score: 78, status: "Watching",   isBest: true),
                WidgetProperty(id: "2", address: "45 Park Road",    price: "£425,000", score: 62, status: "Viewing Booked", isBest: false),
            ],
            totalCount: 2
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PropertyWidgetEntry) -> Void) {
        let entry = placeholder(in: context)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PropertyWidgetEntry>) -> Void) {
        // In production: fetch from shared UserDefaults / App Group containing cached properties
        let entry = PropertyWidgetEntry(
            date: Date(),
            topProperties: loadCachedProperties(),
            totalCount: loadTotalCount()
        )
        // Refresh every 30 minutes
        let refreshDate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(refreshDate))
        completion(timeline)
    }

    private func loadCachedProperties() -> [WidgetProperty] {
        // Read from App Group shared UserDefaults (key: "cached_top_properties")
        let defaults = UserDefaults(suiteName: "group.com.propertyengine.app")
        guard let data = defaults?.data(forKey: "cached_top_properties"),
              let decoded = try? JSONDecoder().decode([CachedProperty].self, from: data) else {
            return []
        }
        return decoded.prefix(3).enumerated().map { idx, p in
            WidgetProperty(
                id: p.id,
                address: p.displayAddress,
                price: p.formattedPrice,
                score: p.score,
                status: p.status,
                isBest: idx == 0
            )
        }
    }

    private func loadTotalCount() -> Int {
        let defaults = UserDefaults(suiteName: "group.com.propertyengine.app")
        return defaults?.integer(forKey: "total_property_count") ?? 0
    }
}

struct CachedProperty: Codable {
    let id: String
    let displayAddress: String
    let formattedPrice: String
    let score: Double
    let status: String
}

// MARK: - Widget Views

struct PropertyWidgetEntryView: View {
    var entry: PropertyWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: Small Widget

struct SmallWidgetView: View {
    let entry: PropertyWidgetEntry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.08, blue: 0.20), Color(red: 0.08, green: 0.04, blue: 0.22)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "building.2.fill")
                        .foregroundStyle(.blue)
                        .font(.caption.bold())
                    Text("Property Engine")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }

                if let top = entry.topProperties.first {
                    Divider().background(Color.white.opacity(0.15))
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "crown.fill")
                                .font(.caption2)
                                .foregroundStyle(.yellow)
                            Text("Best Pick")
                                .font(.caption2.bold())
                                .foregroundStyle(.yellow)
                        }
                        Text(top.address)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .lineLimit(2)
                        Text(top.price)
                            .font(.caption)
                            .foregroundStyle(.cyan)
                        ScoreIndicator(score: top.score)
                    }
                } else {
                    Text("\(entry.totalCount) properties")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text("tracked")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                }
            }
            .padding(14)
        }
    }
}

// MARK: Medium Widget

struct MediumWidgetView: View {
    let entry: PropertyWidgetEntry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.08, blue: 0.20), Color(red: 0.08, green: 0.04, blue: 0.22)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 10) {
                // Header
                HStack {
                    Image(systemName: "building.2.fill")
                        .foregroundStyle(.blue)
                    Text("Property Engine")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    Spacer()
                    Text("\(entry.totalCount) tracked")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                }

                Divider().background(Color.white.opacity(0.15))

                if entry.topProperties.isEmpty {
                    Text("No properties added yet")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                } else {
                    ForEach(entry.topProperties.prefix(2)) { property in
                        WidgetPropertyRow(property: property)
                    }
                }
            }
            .padding(14)
        }
    }
}

// MARK: Large Widget

struct LargeWidgetView: View {
    let entry: PropertyWidgetEntry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.08, blue: 0.20), Color(red: 0.08, green: 0.04, blue: 0.22)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "building.2.fill")
                        .foregroundStyle(.blue)
                        .font(.title3)
                    Text("Property Engine")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 1) {
                        Text("\(entry.totalCount)")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                        Text("properties")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }

                Divider().background(Color.white.opacity(0.15))

                if entry.topProperties.isEmpty {
                    Spacer()
                    Text("Add properties to start tracking")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                    Spacer()
                } else {
                    Text("Top Properties")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.55))
                    ForEach(entry.topProperties) { property in
                        WidgetPropertyRow(property: property)
                        if property.id != entry.topProperties.last?.id {
                            Divider().background(Color.white.opacity(0.08))
                        }
                    }
                }
                Spacer()
            }
            .padding(16)
        }
    }
}

// MARK: - Sub-views

struct WidgetPropertyRow: View {
    let property: WidgetProperty

    var scoreColor: Color {
        if property.score >= 70 { return .green }
        if property.score >= 40 { return .orange }
        return .red
    }

    var body: some View {
        HStack(spacing: 8) {
            if property.isBest {
                Image(systemName: "crown.fill")
                    .font(.caption2)
                    .foregroundStyle(.yellow)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(property.address)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(property.price)
                    .font(.caption2)
                    .foregroundStyle(.cyan)
            }
            Spacer()
            ScoreIndicator(score: property.score)
        }
    }
}

struct ScoreIndicator: View {
    let score: Double

    var color: Color {
        if score >= 70 { return .green }
        if score >= 40 { return .orange }
        return .red
    }

    var body: some View {
        Text("\(Int(score))")
            .font(.caption.bold())
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(color.opacity(0.2))
            .foregroundStyle(color)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
    }
}

// MARK: - Widget Declaration

@main
struct PropertyEngineWidget: Widget {
    let kind: String = "PropertyEngineWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PropertyWidgetProvider()) { entry in
            PropertyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Property Engine")
        .description("Track your top investment properties at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Preview

struct PropertyEngineWidget_Previews: PreviewProvider {
    static var previews: some View {
        let entry = PropertyWidgetEntry(
            date: Date(),
            topProperties: [
                WidgetProperty(id: "1", address: "123 High Street", price: "£350,000", score: 78, status: "Watching",       isBest: true),
                WidgetProperty(id: "2", address: "45 Park Road",    price: "£425,000", score: 62, status: "Viewing Booked", isBest: false),
                WidgetProperty(id: "3", address: "7 Mill Lane",     price: "£280,000", score: 51, status: "Watching",       isBest: false),
            ],
            totalCount: 3
        )

        Group {
            PropertyWidgetEntryView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemSmall))
            PropertyWidgetEntryView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemMedium))
            PropertyWidgetEntryView(entry: entry)
                .previewContext(WidgetPreviewContext(family: .systemLarge))
        }
    }
}
