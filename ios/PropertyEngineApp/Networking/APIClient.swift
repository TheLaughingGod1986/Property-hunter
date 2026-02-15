import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case unauthorized
    case forbidden(String)
    case notFound
    case conflict(String)
    case serverError(String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .unauthorized: return "Please log in again"
        case .forbidden(let msg): return msg
        case .notFound: return "Not found"
        case .conflict(let msg): return msg
        case .serverError(let msg): return msg
        case .decodingError(let err): return "Decoding error: \(err.localizedDescription)"
        case .networkError(let err): return err.localizedDescription
        }
    }
}

actor APIClient {
    static let shared = APIClient()

    private let baseURL: String
    private let session: URLSession
    private var accessToken: String?
    private var refreshToken: String?

    private init() {
        // Configure base URL — change for production
        self.baseURL = "http://localhost:8000/api/v1"
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    func setTokens(access: String, refresh: String) {
        self.accessToken = access
        self.refreshToken = refresh
    }

    func clearTokens() {
        self.accessToken = nil
        self.refreshToken = nil
    }

    // MARK: - Request Building

    private func buildRequest(path: String, method: String, body: Encodable? = nil) throws -> URLRequest {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            let encoder = JSONEncoder()
            encoder.keyEncodingStrategy = .convertToSnakeCase
            request.httpBody = try encoder.encode(body)
        }

        return request
    }

    // MARK: - Response Handling

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) : (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError("Invalid response")
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401:
            throw APIError.unauthorized
        case 403:
            let detail = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.forbidden(detail?.detail ?? "Forbidden")
        case 404:
            throw APIError.notFound
        case 409:
            let detail = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.conflict(detail?.detail ?? "Conflict")
        default:
            let detail = try? JSONDecoder().decode(ErrorResponse.self, from: data)
            throw APIError.serverError(detail?.detail ?? "Server error \(httpResponse.statusCode)")
        }

        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Public API Methods

    func get<T: Decodable>(path: String) async throws -> T {
        let request = try buildRequest(path: path, method: "GET")
        return try await perform(request)
    }

    func post<T: Decodable>(path: String, body: Encodable? = nil) async throws -> T {
        let request = try buildRequest(path: path, method: "POST", body: body)
        return try await perform(request)
    }

    func patch<T: Decodable>(path: String, body: Encodable) async throws -> T {
        let request = try buildRequest(path: path, method: "PATCH", body: body)
        return try await perform(request)
    }

    func delete(path: String) async throws {
        let request = try buildRequest(path: path, method: "DELETE")
        let (_, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError("Delete failed")
        }
    }
}

private struct ErrorResponse: Decodable {
    let detail: String
}
