import Foundation
import SwiftUI

@MainActor
class PropertyViewModel: ObservableObject {
    @Published var properties: [PropertyResponse] = []
    @Published var bestPropertyId: String? = nil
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
            bestPropertyId = response.bestPropertyId
            // Update widget cache so the home-screen widget stays current
            updateWidgetCache(from: response)
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func createProperty(
        url: String?,
        addressLine: String?,
        postcode: String,
        bedrooms: Int,
        askingPrice: String,
        daysOnMarket: Int?,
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
                daysOnMarket: daysOnMarket,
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
                daysOnMarket: nil,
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

    // MARK: - Widget Cache

    private func updateWidgetCache(from response: PropertyListResponse) {
        let defaults = UserDefaults(suiteName: "group.com.propertyengine.app")
        // Sort by score descending, take top 3
        let sorted = response.properties.sorted {
            ($0.latestAnalysis?.scoreValue ?? 0) > ($1.latestAnalysis?.scoreValue ?? 0)
        }.prefix(3)

        struct CachedProp: Codable {
            let id, displayAddress, formattedPrice, status: String
            let score: Double
        }
        let cached = sorted.map {
            CachedProp(
                id: $0.id,
                displayAddress: $0.displayAddress,
                formattedPrice: $0.formattedPrice,
                status: $0.status.displayName,
                score: $0.latestAnalysis?.scoreValue ?? 0
            )
        }
        if let encoded = try? JSONEncoder().encode(cached) {
            defaults?.set(encoded, forKey: "cached_top_properties")
        }
        defaults?.set(response.total, forKey: "total_property_count")
    }
}
