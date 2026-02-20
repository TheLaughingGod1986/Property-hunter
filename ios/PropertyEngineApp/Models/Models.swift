import Foundation

// MARK: - Auth

struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let tokenType: String
}

struct RegisterRequest: Codable {
    let email: String
    let password: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct RefreshRequest: Codable {
    let refreshToken: String
}

// MARK: - Property

enum PropertyStatus: String, Codable, CaseIterable {
    case watching = "watching"
    case viewingBooked = "viewing_booked"
    case offerMade = "offer_made"
    case rejected = "rejected"
    case completed = "completed"

    var displayName: String {
        switch self {
        case .watching: return "Watching"
        case .viewingBooked: return "Viewing Booked"
        case .offerMade: return "Offer Made"
        case .rejected: return "Rejected"
        case .completed: return "Completed"
        }
    }

    var iconName: String {
        switch self {
        case .watching: return "eye"
        case .viewingBooked: return "calendar"
        case .offerMade: return "paperplane"
        case .rejected: return "xmark.circle"
        case .completed: return "checkmark.circle"
        }
    }
}

struct PropertyCreateRequest: Codable {
    let url: String?
    let addressLine: String?
    let postcode: String
    let bedrooms: Int
    let askingPrice: String
    let status: String
    let daysOnMarket: Int?
    let monthlyRentOverride: String?
    let estimatedValueOverride: String?
}

struct PropertyUpdateRequest: Codable {
    let url: String?
    let addressLine: String?
    let postcode: String?
    let bedrooms: Int?
    let askingPrice: String?
    let status: String?
    let daysOnMarket: Int?
    let monthlyRentOverride: String?
    let estimatedValueOverride: String?
}

struct PropertyResponse: Codable, Identifiable {
    let id: String
    let userId: String
    let url: String?
    let addressLine: String?
    let postcode: String
    let bedrooms: Int
    let askingPrice: String
    let status: PropertyStatus
    let daysOnMarket: Int?
    let listedAt: String?
    let createdAt: String
    let updatedAt: String
    let latestAnalysis: AnalysisSnapshotResponse?

    var formattedPrice: String {
        if let price = Double(askingPrice) {
            return "£\(Int(price).formatted())"
        }
        return "£\(askingPrice)"
    }

    var displayAddress: String {
        addressLine ?? postcode
    }

    var daysOnMarketLabel: String? {
        guard let days = daysOnMarket else { return nil }
        return days == 1 ? "1 day on market" : "\(days) days on market"
    }

    /// True if the property has been on the market a long time (potential negotiation lever)
    var isLongOnMarket: Bool {
        guard let days = daysOnMarket else { return false }
        return days >= 90
    }
}

struct PropertyListResponse: Codable {
    let properties: [PropertyResponse]
    let total: Int
    let bestPropertyId: String?
}

// MARK: - Analysis

struct AnalysisSnapshotResponse: Codable, Identifiable {
    let id: String
    let propertyId: String
    let avgRentEstimate: String?
    let grossYield: String?
    let pastGrowth5yrProxy: String?
    let futureProjectionCagr: String?
    let estimatedMarketValueProxy: String?
    let priceVsEstimatePct: String?
    let investmentScore: String
    let dataConfidence: String
    let explanationBreakdown: ScoreBreakdown
    let createdAt: String

    var scoreValue: Double {
        Double(investmentScore) ?? 0
    }

    var confidenceValue: Double {
        Double(dataConfidence) ?? 0
    }

    var scoreColor: String {
        if scoreValue >= 70 { return "green" }
        if scoreValue >= 40 { return "orange" }
        return "red"
    }
}

struct ScoreBreakdown: Codable {
    let yield_: ScoreDetail?
    let discount: ScoreDetail?
    let growth: ScoreDetail?
    let confidence: ScoreDetail?

    enum CodingKeys: String, CodingKey {
        case yield_ = "yield"
        case discount
        case growth
        case confidence
    }
}

struct ScoreDetail: Codable {
    let score: Double
    let weight: Double
    let detail: String
}
