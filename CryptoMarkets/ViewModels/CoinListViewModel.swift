//
//  CoinListViewModel.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import Foundation
import Combine

@MainActor
final class CoinListViewModel: ObservableObject {    
    @Published private(set) var coins: [Coin] = []
    @Published var query: String = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    func load() async { await fetch() }
    func refresh() async { await fetch() }

    private func fetch() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            coins = try await CoinGeckoService.shared.fetchMarkets()
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    var filteredCoins: [Coin] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return coins }
        let q = trimmed.lowercased()
        return coins.filter { $0.name.lowercased().contains(q) || $0.symbol.lowercased().contains(q) }
    }
}
