import Foundation
import SwiftUI

@MainActor
class AuthManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIClient.shared

    func register(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response: TokenResponse = try await api.post(
                path: "/auth/register",
                body: RegisterRequest(email: email, password: password)
            )
            await api.setTokens(access: response.accessToken, refresh: response.refreshToken)
            isAuthenticated = true
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response: TokenResponse = try await api.post(
                path: "/auth/login",
                body: LoginRequest(email: email, password: password)
            )
            await api.setTokens(access: response.accessToken, refresh: response.refreshToken)
            isAuthenticated = true
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func logout() async {
        await api.clearTokens()
        isAuthenticated = false
    }
}
