import SwiftUI

struct PropertyListView: View {
    @StateObject private var viewModel = PropertyViewModel()
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                VStack(spacing: 0) {
                    // Status filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "All", isSelected: viewModel.statusFilter == nil) {
                                viewModel.statusFilter = nil
                                Task { await viewModel.loadProperties() }
                            }
                            ForEach(PropertyStatus.allCases, id: \.self) { status in
                                FilterChip(
                                    title: status.displayName,
                                    isSelected: viewModel.statusFilter == status
                                ) {
                                    viewModel.statusFilter = status
                                    Task { await viewModel.loadProperties() }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                    }

                    if viewModel.isLoading && viewModel.properties.isEmpty {
                        Spacer()
                        ProgressView("Loading properties…")
                            .foregroundStyle(.white)
                            .tint(.white)
                        Spacer()
                    } else if viewModel.properties.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "house.and.flag")
                                .font(.system(size: 52))
                                .foregroundStyle(.white.opacity(0.35))
                            Text("No Properties Yet")
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                            Text("Add your first property to start analysing deals.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.55))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                            Button {
                                showingAddSheet = true
                            } label: {
                                Label("Add Property", systemImage: "plus")
                                    .font(.headline)
                                    .padding(.horizontal, 28)
                                    .padding(.vertical, 14)
                                    .background(
                                        LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.properties) { property in
                                    NavigationLink(destination: PropertyDetailView(property: property, viewModel: viewModel)) {
                                        PropertyRowView(
                                            property: property,
                                            isBest: viewModel.bestPropertyId == property.id
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            Task { await viewModel.deleteProperty(propertyId: property.id) }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 16)
                        }
                        .refreshable { await viewModel.loadProperties() }
                    }
                }
            }
            .navigationTitle("Properties")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(
                                LinearGradient(colors: [.blue, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddPropertyView(viewModel: viewModel, isPresented: $showingAddSheet)
            }
            .task { await viewModel.loadProperties() }
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    isSelected
                    ? AnyShapeStyle(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                    : AnyShapeStyle(Color.white.opacity(0.1))
                )
                .foregroundStyle(.white)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? Color.clear : Color.white.opacity(0.2), lineWidth: 1))
        }
    }
}

// MARK: - Property Row

struct PropertyRowView: View {
    let property: PropertyResponse
    var isBest: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Top row: address + price + score
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        if isBest {
                            Image(systemName: "crown.fill")
                                .font(.caption.bold())
                                .foregroundStyle(
                                    LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                                )
                        }
                        Text(property.displayAddress)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                    Label(property.postcode, systemImage: "mappin")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(property.formattedPrice)
                        .font(.headline)
                        .foregroundStyle(
                            LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                        )
                    if let analysis = property.latestAnalysis {
                        ScoreBadge(score: analysis.scoreValue)
                    }
                }
            }

            // Mid row: beds / days on market / status
            HStack(spacing: 12) {
                Label("\(property.bedrooms) bed", systemImage: "bed.double.fill")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))

                if let dom = property.daysOnMarketLabel {
                    Label(dom, systemImage: "clock")
                        .font(.caption)
                        .foregroundStyle(property.isLongOnMarket ? .orange : .white.opacity(0.65))
                }

                Spacer()
                StatusBadge(status: property.status)
            }

            // Metrics row
            if let analysis = property.latestAnalysis {
                HStack(spacing: 16) {
                    if let gy = analysis.grossYield {
                        MiniMetric(label: "Yield", value: "\(gy)%", color: .green)
                    }
                    if let pvs = analysis.priceVsEstimatePct, let pct = Double(pvs.description) {
                        MiniMetric(
                            label: pct < 0 ? "Below est." : "Above est.",
                            value: "\(abs(Int(pct)))%",
                            color: pct < 0 ? .green : .orange
                        )
                    }
                    if let rent = analysis.avgRentEstimate, let rentVal = Double(rent.description) {
                        MiniMetric(label: "Est. rent", value: "£\(Int(rentVal))/mo", color: .blue)
                    }
                    Spacer()
                }
            }
        }
        .padding(16)
        .glassCard(cornerRadius: 16)
        .overlay(
            isBest
            ? RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(colors: [.yellow.opacity(0.55), .orange.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1.5
                )
            : nil
        )
    }
}

struct MiniMetric: View {
    let label: String
    let value: String
    var color: Color = .blue

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value)
                .font(.caption.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.45))
        }
    }
}

// MARK: - Score Badge

struct ScoreBadge: View {
    let score: Double

    var color: Color {
        if score >= 70 { return .green }
        if score >= 40 { return .orange }
        return .red
    }

    var body: some View {
        Text("\(Int(score))")
            .font(.caption.bold())
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .foregroundStyle(color)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
    }
}
