import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var isRegistering = false
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 32) {
                    Spacer().frame(height: 60)

                    // Logo
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 100, height: 100)
                            Image(systemName: "building.2.fill")
                                .font(.system(size: 48))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }

                        Text("Property Engine")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)

                        Text("Investment Decision Platform")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.65))
                    }

                    // Form card
                    VStack(spacing: 16) {
                        GlassTextField(
                            placeholder: "Email",
                            text: $email,
                            icon: "envelope",
                            keyboardType: .emailAddress
                        )
                        .autocapitalization(.none)
                        .textContentType(.emailAddress)

                        GlassSecureField(
                            placeholder: "Password",
                            text: $password,
                            icon: "lock"
                        )
                        .textContentType(isRegistering ? .newPassword : .password)

                        if let error = authManager.errorMessage {
                            HStack {
                                Image(systemName: "exclamationmark.circle")
                                Text(error)
                            }
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(.horizontal, 4)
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
                            Group {
                                if authManager.isLoading {
                                    ProgressView().tint(.white).frame(maxWidth: .infinity)
                                } else {
                                    Text(isRegistering ? "Create Account" : "Sign In")
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .font(.headline)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .indigo],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(email.isEmpty || password.isEmpty || authManager.isLoading)

                        Button(isRegistering
                               ? "Already have an account? Sign In"
                               : "Don't have an account? Register") {
                            isRegistering.toggle()
                            authManager.errorMessage = nil
                        }
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.65))
                    }
                    .padding(24)
                    .glassCard(cornerRadius: 20)
                    .padding(.horizontal)

                    HStack(spacing: 6) {
                        Image(systemName: "gift")
                        Text("Free: 3 properties · 3 weeks data")
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))

                    Spacer().frame(height: 40)
                }
            }
        }
    }
}

// MARK: - Glass Text Fields

struct GlassTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 20)
            }
            TextField(placeholder, text: $text)
                .foregroundStyle(.white)
                .keyboardType(keyboardType)
                .tint(.blue)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}

struct GlassSecureField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 20)
            }
            SecureField(placeholder, text: $text)
                .foregroundStyle(.white)
                .tint(.blue)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}
