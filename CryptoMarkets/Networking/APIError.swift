import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case statusCode(Int)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .statusCode(let code): return "Server responded with code \(code)."
        case .decoding(let err): return "Failed to decode response: \(err.localizedDescription)"
        }
    }
}

struct CoinGeckoService {
    static let shared = CoinGeckoService()

    /// Mirrors: /api/v3/coins/markets?vs_currency=usd
    func fetchMarkets(
        vsCurrency: String = "usd",
        perPage: Int = 250,
        page: Int = 1,
        sparkline: Bool = false,
        priceChangePercentages: [String] = ["24h"]
    ) async throws -> [Coin] {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.coingecko.com"
        components.path = "/api/v3/coins/markets"
        components.queryItems = [
            .init(name: "vs_currency", value: vsCurrency),
            .init(name: "order", value: "market_cap_desc"),
            .init(name: "per_page", value: String(perPage)),
            .init(name: "page", value: String(page)),
            .init(name: "sparkline", value: sparkline ? "true" : "false"),
            .init(name: "price_change_percentage", value: priceChangePercentages.joined(separator: ","))
        ]

        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 30

        // If you move to the Pro API:
        // request.addValue("<YOUR-KEY>", forHTTPHeaderField: "x-cg-pro-api-key")

        let (data, response) = try await URLSession.shared.dataWithContinuation(for: request)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIError.statusCode((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        let decoder = JSONDecoder.coinGeckoDecoder()
        do {
            return try decoder.decode([Coin].self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}
