import SwiftUI

struct PropertyDetailView: View {
    let property: PropertyResponse
    @ObservedObject var viewModel: PropertyViewModel
    @State private var showingRating = false

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 16) {

                    // Header card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(property.displayAddress)
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                                Label(property.postcode, systemImage: "mappin")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                            Spacer()
                            Label("\(property.bedrooms) bed", systemImage: "bed.double.fill")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                        }

                        if let dom = property.daysOnMarketLabel {
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .foregroundStyle(property.isLongOnMarket ? .orange : .white.opacity(0.55))
                                Text(dom)
                                    .foregroundStyle(property.isLongOnMarket ? .orange : .white.opacity(0.65))
                                if property.isLongOnMarket {
                                    Text("· Potential negotiation leverage")
                                        .foregroundStyle(.orange.opacity(0.8))
                                }
                            }
                            .font(.caption)
                        }
                    }
                    .padding(18)
                    .glassCard()

                    // Price & Status card
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Asking Price")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.55))
                            Text(property.formattedPrice)
                                .font(.largeTitle.bold())
                                .foregroundStyle(
                                    LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                                )
                        }
                        Spacer()
                        StatusPicker(
                            currentStatus: property.status,
                            onSelect: { newStatus in
                                Task {
                                    await viewModel.updateStatus(
                                        propertyId: property.id,
                                        status: newStatus
                                    )
                                }
                            }
                        )
                    }
                    .padding(18)
                    .glassCard()

                    // Score Card
                    if let analysis = property.latestAnalysis {
                        ScoreCardView(analysis: analysis)
                    }

                    // Key metrics row
                    if let analysis = property.latestAnalysis {
                        HStack(spacing: 12) {
                            if let rent = analysis.avgRentEstimate {
                                MetricPill(label: "Avg Rent", value: "£\(formattedDecimal(rent))/mo", color: .blue)
                            }
                            if let growth = analysis.pastGrowth5yrProxy {
                                MetricPill(label: "5yr Growth", value: "\(growth)%", color: .green)
                            }
                            if let cagr = analysis.futureProjectionCagr {
                                MetricPill(label: "Proj. CAGR", value: "\(cagr)", color: .teal)
                            }
                        }
                    }

                    // Listing URL card
                    if let url = property.url, !url.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Listing URL", systemImage: "link")
                                .font(.caption.bold())
                                .foregroundStyle(.white.opacity(0.6))
                            Link(destination: URL(string: url) ?? URL(string: "https://example.com")!) {
                                Text(url)
                                    .font(.footnote)
                                    .foregroundStyle(.blue)
                                    .lineLimit(2)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(16)
                        .glassCard()
                    }

                    // Rate button
                    Button {
                        showingRating = true
                    } label: {
                        Label("Rate This Property", systemImage: "star.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Photo gallery
                    PhotoGalleryView(propertyId: property.id)
                }
                .padding()
            }
        }
        .navigationTitle(property.displayAddress)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingRating) {
            RatingView(propertyId: property.id)
        }
    }

    private func formattedDecimal(_ val: some CustomStringConvertible) -> String {
        guard let d = Double(val.description) else { return val.description }
        return "\(Int(d))"
    }
}

// MARK: - Status Picker

struct StatusPicker: View {
    let currentStatus: PropertyStatus
    let onSelect: (PropertyStatus) -> Void

    var color: Color {
        switch currentStatus {
        case .watching:      return .blue
        case .viewingBooked: return .orange
        case .offerMade:     return .green
        case .rejected:      return .red
        case .completed:     return .teal
        }
    }

    var body: some View {
        Menu {
            ForEach(PropertyStatus.allCases, id: \.self) { status in
                Button {
                    if status != currentStatus { onSelect(status) }
                } label: {
                    HStack {
                        Text(status.displayName)
                        if status == currentStatus { Image(systemName: "checkmark") }
                    }
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: currentStatus.iconName)
                Text(currentStatus.displayName)
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .font(.caption.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(color.opacity(0.18))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: 1))
        }
    }
}
