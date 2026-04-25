import SwiftUI

struct PropertyListView: View {
    @StateObject private var viewModel = PropertyViewModel()
    @State private var showingAddSheet = false
    @State private var showingPaywall = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Free-tier slot indicator — shown only when approaching or at limit
                if let usage = viewModel.usage, !usage.isPaid {
                    FreeTierBanner(usage: usage, onUpgrade: { showingPaywall = true })
                }

                // Status filter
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
                    .padding(.vertical, 8)
                }

                if viewModel.isLoading && viewModel.properties.isEmpty {
                    Spacer()
                    ProgressView("Loading properties...")
                    Spacer()
                } else if viewModel.properties.isEmpty {
                    Spacer()
                    ContentUnavailableView {
                        Label("No Properties", systemImage: "house")
                    } description: {
                        Text("Add your first property to start analysing deals.")
                    } actions: {
                        Button("Add Property") { showingAddSheet = true }
                            .buttonStyle(.borderedProminent)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(viewModel.properties) { property in
                            NavigationLink(destination: PropertyDetailView(property: property, viewModel: viewModel)) {
                                PropertyRowView(property: property)
                            }
                        }
                        .onDelete { indexSet in
                            Task {
                                for index in indexSet {
                                    await viewModel.deleteProperty(propertyId: viewModel.properties[index].id)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Properties")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddSheet = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddPropertyView(viewModel: viewModel, isPresented: $showingAddSheet)
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .task {
                await viewModel.loadProperties()
                await viewModel.loadUsage()
            }
            .refreshable {
                await viewModel.loadProperties()
                await viewModel.loadUsage()
            }
        }
    }
}

struct FreeTierBanner: View {
    let usage: UsageResponse
    let onUpgrade: () -> Void

    var body: some View {
        // Only render when at or near the limit
        guard usage.isAtLimit || usage.isNearLimit else { return AnyView(EmptyView()) }
        return AnyView(
            HStack {
                Image(systemName: usage.isAtLimit ? "exclamationmark.circle" : "info.circle")
                    .foregroundStyle(usage.isAtLimit ? .orange : .blue)
                if usage.isAtLimit {
                    Text("Free tier limit reached — \(usage.propertyCount)/\(usage.propertyLimit ?? 0) properties")
                        .font(.caption)
                } else {
                    Text("\(usage.propertiesRemaining ?? 0) free slot remaining")
                        .font(.caption)
                }
                Spacer()
                Button("Upgrade", action: onUpgrade)
                    .font(.caption.bold())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
        )
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

struct PropertyRowView: View {
    let property: PropertyResponse

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(property.displayAddress)
                    .font(.headline)
                Spacer()
                Text(property.formattedPrice)
                    .font(.headline)
                    .foregroundStyle(.blue)
            }

            HStack {
                Label(property.postcode, systemImage: "mappin")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Label("\(property.bedrooms) bed", systemImage: "bed.double")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Label(property.status.displayName, systemImage: property.status.iconName)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.systemGray5))
                    .clipShape(Capsule())

                Spacer()

                if let analysis = property.latestAnalysis {
                    ScoreBadge(score: analysis.scoreValue)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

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
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
