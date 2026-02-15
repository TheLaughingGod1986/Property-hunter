import SwiftUI

// MARK: - Invite Partner

struct InvitePartnerView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var success = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Partner Email") {
                    TextField("partner@example.com", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }

                if let error = errorMessage {
                    Section {
                        Text(error).foregroundStyle(.red).font(.caption)
                    }
                }

                if success {
                    Section {
                        Label("Partner invited successfully!", systemImage: "checkmark.circle")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Invite Partner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Invite") {
                        Task { await invite() }
                    }
                    .disabled(email.isEmpty || isLoading)
                }
            }
        }
    }

    private func invite() async {
        isLoading = true
        errorMessage = nil
        // In production: POST /api/v1/groups/invite
        success = true
        isLoading = false
    }
}

// MARK: - Rating View

struct RatingView: View {
    let propertyId: String
    @State private var rating: Int = 5
    @State private var note = ""
    @State private var isLoading = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Your Rating") {
                    HStack {
                        ForEach(1...10, id: \.self) { value in
                            Button {
                                rating = value
                            } label: {
                                Text("\(value)")
                                    .font(.headline)
                                    .frame(width: 28, height: 28)
                                    .background(value <= rating ? Color.blue : Color(.systemGray5))
                                    .foregroundStyle(value <= rating ? .white : .primary)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Note (Optional)") {
                    TextField("What do you think?", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Rate Property")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") {
                        Task { await submitRating() }
                    }
                    .disabled(isLoading)
                }
            }
        }
    }

    private func submitRating() async {
        isLoading = true
        // In production: POST /api/v1/properties/{propertyId}/ratings
        dismiss()
    }
}

// MARK: - Alignment Indicator

struct AlignmentIndicator: View {
    let average: Double
    let variance: Double
    let aligned: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: aligned ? "hands.clap" : "hand.raised")
                .foregroundStyle(aligned ? .green : .orange)
            VStack(alignment: .leading) {
                Text(aligned ? "Aligned" : "Not Aligned")
                    .font(.subheadline.bold())
                    .foregroundStyle(aligned ? .green : .orange)
                Text("Avg: \(String(format: "%.1f", average))/10 · Var: \(String(format: "%.1f", variance))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Photo Gallery

struct PhotoGalleryView: View {
    let propertyId: String
    @State private var showingCamera = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Photos")
                    .font(.headline)
                Spacer()
                Button {
                    showingCamera = true
                } label: {
                    Image(systemName: "camera.badge.ellipsis")
                }
            }

            Text("No photos yet. Tap the camera to add viewing photos.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
