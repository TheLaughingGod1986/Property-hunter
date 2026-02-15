import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var isRegistering = false
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Logo area
                VStack(spacing: 8) {
                    Image(systemName: "building.2")
                        .font(.system(size: 60))
                        .foregroundStyle(.blue)
                    Text("Property Engine")
                        .font(.largeTitle.bold())
                    Text("Investment Decision Platform")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Form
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
        }
    }
}
