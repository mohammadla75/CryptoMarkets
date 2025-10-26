//
//  CoinGeckoService.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import Foundation

struct CoinGeckoService {
    static let shared = CoinGeckoService()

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
