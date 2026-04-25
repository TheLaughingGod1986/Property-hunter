import SwiftUI

/// Login / register form, presented as a sheet from LoggedOutDashboardView.
struct AuthSheetView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    let mode: AuthMode

    @State private var isRegistering: Bool
    @State private var email = ""
    @State private var password = ""

    init(mode: AuthMode) {
        self.mode = mode
        _isRegistering = State(initialValue: mode == .register)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 8) {
                    Image(systemName: "building.2")
                        .font(.system(size: 60))
                        .foregroundStyle(.blue)
                    Text("Property Engine")
                        .font(.largeTitle.bold())
                    Text(isRegistering ? "Create your free account" : "Welcome back")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textContentType(isRegistering ? .newPassword : .password)
                        .textFieldStyle(.roundedBorder)

                    if let error = authManager.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .accessibilityIdentifier("auth-error")
                    }

                    Button {
                        Task {
                            if isRegistering {
                                await authManager.register(email: email, password: password)
                            } else {
                                await authManager.login(email: email, password: password)
                            }
                        }
                    } label: {
                        if authManager.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text(isRegistering ? "Create Account" : "Sign In")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(email.isEmpty || password.isEmpty || authManager.isLoading)
                    .accessibilityIdentifier("auth-submit")

                    Button(isRegistering ? "Already have an account? Sign In" : "Don't have an account? Register") {
                        isRegistering.toggle()
                        authManager.errorMessage = nil
                    }
                    .font(.footnote)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        authManager.errorMessage = nil
                        dismiss()
                    }
                }
            }
        }
    }
}
