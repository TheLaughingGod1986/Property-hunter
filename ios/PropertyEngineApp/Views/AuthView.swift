import SwiftUI

enum AuthMode {
    case signIn, register
}

struct AuthView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    var initialMode: AuthMode = .signIn

    @State private var isRegistering: Bool
    @State private var email = ""
    @State private var password = ""

    init(initialMode: AuthMode = .signIn) {
        self.initialMode = initialMode
        _isRegistering = State(initialValue: initialMode == .register)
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
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
