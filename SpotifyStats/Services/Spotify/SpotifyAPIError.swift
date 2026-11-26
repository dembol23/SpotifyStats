import Foundation

enum SpotifyAPIError: LocalizedError {
    case invalidSpotifyID
    case invalidResponse
    case httpError(statusCode: Int, message: String?)
    case rateLimited(retryAfter: Int?)
    case quotaExceeded
    var errorDescription: String? {
        switch self {
        case .invalidSpotifyID:
            return "Invalid Spotify ID."
        case .invalidResponse:
            return "Invalid HTTP response."
        case .httpError(let statusCode, let message):
            return "HTTP \(statusCode): \(message ?? "Unknown error")"
        case .rateLimited(let retryAfter):
            if let retryAfter {
                return "Rate limited. Retry in \(retryAfter) seconds."
            }
            return "Rate limited. Try again later."
        case .quotaExceeded:
            return "Spotify API quota exceeded."
        }
    }
}

struct SpotifyErrorResponse: Decodable {
    let error: Details
    struct Details: Decodable {
        let status: Int
        let message: String
        let reason: String?
    }
}
