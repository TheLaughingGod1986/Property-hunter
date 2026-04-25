import Foundation
import SwiftUI

@MainActor
class PropertyViewModel: ObservableObject {
    @Published var properties: [PropertyResponse] = []
    @Published var usage: UsageResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var statusFilter: PropertyStatus?

    private let api = APIClient.shared

    func loadProperties() async {
        isLoading = true
        errorMessage = nil
        do {
            var path = "/properties"
            if let filter = statusFilter {
                path += "?status=\(filter.rawValue)"
            }
            let response: PropertyListResponse = try await api.get(path: path)
            properties = response.properties
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func loadUsage() async {
        do {
            usage = try await api.get(path: "/me/usage")
        } catch {
            // Non-critical — usage display degrades silently
        }
    }

    func createProperty(
        url: String?,
        addressLine: String?,
        postcode: String,
        bedrooms: Int,
        askingPrice: String,
        monthlyRent: String?,
        estimatedValue: String?
    ) async -> Bool {
        isLoading = true
        errorMessage = nil
        do {
            let request = PropertyCreateRequest(
                url: url?.isEmpty == true ? nil : url,
                addressLine: addressLine?.isEmpty == true ? nil : addressLine,
                postcode: postcode,
                bedrooms: bedrooms,
                askingPrice: askingPrice,
                status: PropertyStatus.watching.rawValue,
                monthlyRentOverride: monthlyRent?.isEmpty == true ? nil : monthlyRent,
                estimatedValueOverride: estimatedValue?.isEmpty == true ? nil : estimatedValue
            )
            let _: PropertyResponse = try await api.post(path: "/properties", body: request)
            await loadProperties()
            isLoading = false
            return true
        } catch let error as APIError {
            errorMessage = error.errorDescription
            isLoading = false
            return false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    func updateStatus(propertyId: String, status: PropertyStatus) async {
        do {
            let body = PropertyUpdateRequest(
                url: nil, addressLine: nil, postcode: nil,
                bedrooms: nil, askingPrice: nil,
                status: status.rawValue,
                monthlyRentOverride: nil, estimatedValueOverride: nil
            )
            let _: PropertyResponse = try await api.patch(path: "/properties/\(propertyId)", body: body)
            await loadProperties()
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteProperty(propertyId: String) async {
        do {
            try await api.delete(path: "/properties/\(propertyId)")
            await loadProperties()
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
