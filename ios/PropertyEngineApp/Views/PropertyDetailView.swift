import SwiftUI

struct PropertyDetailView: View {
    let property: PropertyResponse
    @ObservedObject var viewModel: PropertyViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(property.displayAddress)
                        .font(.title2.bold())
                    HStack {
                        Label(property.postcode, systemImage: "mappin")
                        Spacer()
                        Label("\(property.bedrooms) bed", systemImage: "bed.double")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Price & Status
                HStack {
                    VStack(alignment: .leading) {
                        Text("Asking Price")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(property.formattedPrice)
                            .font(.title.bold())
                            .foregroundStyle(.blue)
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
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Score Card
                if let analysis = property.latestAnalysis {
                    ScoreCardView(analysis: analysis)
                }

                // URL
                if let url = property.url, !url.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Listing URL")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(url)
                            .font(.footnote)
                            .foregroundStyle(.blue)
                            .lineLimit(2)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StatusPicker: View {
    let currentStatus: PropertyStatus
    let onSelect: (PropertyStatus) -> Void

    var body: some View {
        Menu {
            ForEach(PropertyStatus.allCases, id: \.self) { status in
                Button {
                    if status != currentStatus {
                        onSelect(status)
                    }
                } label: {
                    HStack {
                        Text(status.displayName)
                        if status == currentStatus {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Label(currentStatus.displayName, systemImage: currentStatus.iconName)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(.systemGray5))
                .clipShape(Capsule())
        }
    }
}
