import SwiftUI

// MARK: - Collaboration Tab Root

struct CollaborationTabView: View {
    @State private var showingInvite = false
    @State private var showingCreateGroup = false

    // Placeholder group state — wired to API in production
    @State private var groupName: String? = nil
    @State private var members: [MockMember] = []

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        if groupName == nil {
                            // No group yet
                            VStack(spacing: 20) {
                                Spacer().frame(height: 40)
                                Image(systemName: "person.3.fill")
                                    .font(.system(size: 52))
                                    .foregroundStyle(.white.opacity(0.35))
                                Text("No Team Yet")
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                                Text("Create a group and invite partners to collaborate on properties.")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.55))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)

                                Button {
                                    showingCreateGroup = true
                                } label: {
                                    Label("Create Group", systemImage: "plus.circle.fill")
                                        .font(.headline)
                                        .padding(.horizontal, 28)
                                        .padding(.vertical, 14)
                                        .background(
                                            LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .foregroundStyle(.white)
                                        .clipShape(Capsule())
                                }

                                // Paid only notice
                                HStack(spacing: 6) {
                                    Image(systemName: "crown.fill")
                                        .foregroundStyle(.yellow)
                                    Text("Collaboration requires a Pro subscription")
                                }
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.45))
                            }
                        } else {
                            // Group view
                            GroupHeaderCard(name: groupName ?? "My Group", memberCount: members.count)

                            // Members list
                            VStack(alignment: .leading, spacing: 10) {
                                SectionHeader(title: "Members", icon: "person.2.fill")
                                ForEach(members) { member in
                                    MemberRow(member: member)
                                }

                                Button {
                                    showingInvite = true
                                } label: {
                                    Label("Invite Partner", systemImage: "envelope.badge.plus")
                                        .font(.subheadline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(.ultraThinMaterial)
                                        .foregroundStyle(.blue)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.blue.opacity(0.3), lineWidth: 1))
                                }
                            }
                            .padding(18)
                            .glassCard()

                            // How it works
                            CollaborationInfoCard()
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Team")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingInvite) {
                InvitePartnerView()
            }
            .sheet(isPresented: $showingCreateGroup) {
                CreateGroupView(onCreated: { name in
                    groupName = name
                    showingCreateGroup = false
                })
            }
        }
    }
}

// MARK: - Group Header Card

struct GroupHeaderCard: View {
    let name: String
    let memberCount: Int

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().fill(Color.blue.opacity(0.2)).frame(width: 56, height: 56)
                Image(systemName: "person.3.fill")
                    .foregroundStyle(.blue)
                    .font(.title3)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(memberCount) member\(memberCount == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
        }
        .padding(18)
        .glassCard()
    }
}

// MARK: - Member Row

struct MockMember: Identifiable {
    let id = UUID()
    let email: String
    let role: String
    let grade: Int  // 1-10 grading
}

struct MemberRow: View {
    let member: MockMember

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.indigo.opacity(0.25))
                    .frame(width: 38, height: 38)
                Text(String(member.email.prefix(1)).uppercased())
                    .font(.headline)
                    .foregroundStyle(.indigo)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(member.email)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(member.role.capitalized)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            // Grade badge
            VStack(spacing: 1) {
                Text("\(member.grade)")
                    .font(.headline.bold())
                    .foregroundStyle(.orange)
                Text("grade")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
    }
}

// MARK: - Collaboration Info Card

struct CollaborationInfoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "How It Works", icon: "info.circle.fill")
            VStack(alignment: .leading, spacing: 8) {
                InfoRow(icon: "star.fill",       color: .yellow, text: "Each partner grades properties 1–10")
                InfoRow(icon: "camera.fill",     color: .pink,   text: "Take viewing photos from any device")
                InfoRow(icon: "chart.bar.fill",  color: .green,  text: "Alignment score shows group consensus")
                InfoRow(icon: "crown.fill",      color: .orange, text: "Best property highlighted automatically")
            }
        }
        .padding(18)
        .glassCard()
    }
}

struct InfoRow: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 20)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
    }
}

// MARK: - Create Group Sheet

struct CreateGroupView: View {
    let onCreated: (String) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var name = "My Property Group"
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Group Name", icon: "person.3.fill")
                        GlassTextField(placeholder: "e.g. Family Investors", text: $name, icon: "textformat")
                    }
                    .padding(20)
                    .glassCard(cornerRadius: 18)
                    .padding(.horizontal)

                    Button {
                        Task {
                            isLoading = true
                            // In production: POST /api/v1/groups
                            onCreated(name)
                            isLoading = false
                        }
                    } label: {
                        Group {
                            if isLoading {
                                ProgressView().tint(.white).frame(maxWidth: .infinity)
                            } else {
                                Label("Create Group", systemImage: "checkmark.circle.fill")
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .font(.headline)
                        .padding(.vertical, 16)
                        .background(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)
                    .disabled(name.isEmpty || isLoading)
                    Spacer()
                }
                .padding(.top, 24)
            }
            .navigationTitle("Create Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

// MARK: - Invite Partner View

struct InvitePartnerView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var success = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Partner Email", icon: "envelope.fill")
                        GlassTextField(
                            placeholder: "partner@example.com",
                            text: $email,
                            icon: "at",
                            keyboardType: .emailAddress
                        )
                        .autocapitalization(.none)

                        if let error = errorMessage {
                            HStack {
                                Image(systemName: "exclamationmark.circle")
                                Text(error)
                            }
                            .font(.caption)
                            .foregroundStyle(.red)
                        }

                        if success {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Invitation sent!")
                            }
                            .font(.subheadline.bold())
                            .foregroundStyle(.green)
                        }
                    }
                    .padding(20)
                    .glassCard(cornerRadius: 18)
                    .padding(.horizontal)

                    Button {
                        Task { await invite() }
                    } label: {
                        Group {
                            if isLoading {
                                ProgressView().tint(.white).frame(maxWidth: .infinity)
                            } else {
                                Label("Send Invite", systemImage: "envelope.badge.plus")
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .font(.headline)
                        .padding(.vertical, 16)
                        .background(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)
                    .disabled(email.isEmpty || isLoading)
                    Spacer()
                }
                .padding(.top, 24)
            }
            .navigationTitle("Invite Partner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private func invite() async {
        isLoading = true
        errorMessage = nil
        // In production: POST /api/v1/groups/invite
        try? await Task.sleep(nanoseconds: 500_000_000)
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
    @State private var submitted = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 20) {
                    // Rating picker
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Your Rating", icon: "star.fill")
                        HStack(spacing: 6) {
                            ForEach(1...10, id: \.self) { value in
                                Button {
                                    rating = value
                                } label: {
                                    Text("\(value)")
                                        .font(.subheadline.bold())
                                        .frame(width: 30, height: 30)
                                        .background(value <= rating
                                            ? LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing)
                                            : LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                                        )
                                        .foregroundStyle(.white)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(20)
                    .glassCard(cornerRadius: 18)
                    .padding(.horizontal)

                    // Note
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: "Notes (optional)", icon: "note.text")
                        ZStack(alignment: .topLeading) {
                            if note.isEmpty {
                                Text("What do you think about this property?")
                                    .foregroundStyle(.white.opacity(0.35))
                                    .padding(.top, 4)
                                    .font(.subheadline)
                            }
                            TextEditor(text: $note)
                                .foregroundStyle(.white)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 80)
                                .tint(.blue)
                        }
                        .padding(14)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15), lineWidth: 1))
                    }
                    .padding(20)
                    .glassCard(cornerRadius: 18)
                    .padding(.horizontal)

                    if submitted {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Rating submitted!")
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.green)
                    }

                    Button {
                        Task { await submitRating() }
                    } label: {
                        Group {
                            if isLoading {
                                ProgressView().tint(.white).frame(maxWidth: .infinity)
                            } else {
                                Label("Submit Rating", systemImage: "checkmark.circle.fill")
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .font(.headline)
                        .padding(.vertical, 16)
                        .background(LinearGradient(colors: [.purple, .indigo], startPoint: .leading, endPoint: .trailing))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal)
                    .disabled(isLoading)
                    Spacer()
                }
                .padding(.top, 24)
            }
            .navigationTitle("Rate Property")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private func submitRating() async {
        isLoading = true
        // In production: POST /api/v1/properties/{propertyId}/ratings
        try? await Task.sleep(nanoseconds: 400_000_000)
        submitted = true
        isLoading = false
        try? await Task.sleep(nanoseconds: 800_000_000)
        dismiss()
    }
}

// MARK: - Alignment Indicator

struct AlignmentIndicator: View {
    let average: Double
    let variance: Double
    let aligned: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: aligned ? "hands.clap.fill" : "hand.raised.fill")
                .foregroundStyle(aligned ? .green : .orange)
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(aligned ? "Group Aligned" : "Not Aligned")
                    .font(.subheadline.bold())
                    .foregroundStyle(aligned ? .green : .orange)
                Text("Avg: \(String(format: "%.1f", average))/10 · Var: \(String(format: "%.1f", variance))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
        }
        .padding(16)
        .glassCard()
    }
}

// MARK: - Photo Gallery

struct PhotoGalleryView: View {
    let propertyId: String
    @State private var showingCamera = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Photos", icon: "photo.stack.fill")
                Spacer()
                Button {
                    showingCamera = true
                } label: {
                    Image(systemName: "camera.badge.plus")
                        .font(.title3)
                        .foregroundStyle(.blue)
                }
            }

            Text("No photos yet. Tap the camera to add viewing photos.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.45))
                .padding(.vertical, 8)
        }
        .padding(16)
        .glassCard()
    }
}
