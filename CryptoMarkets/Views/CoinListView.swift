//
//  CoinListView.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import SwiftUI

struct CoinListView: View {
    @StateObject private var vm = CoinListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading && vm.coins.isEmpty {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Loading coins…")
                            .font(.callout)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let message = vm.errorMessage, vm.coins.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text("Couldn't load coins")
                            .font(.headline)
                        Text(message)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(vm.filteredCoins) { coin in
                        NavigationLink(value: coin) {
                            CoinRowView(coin: coin)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Crypto Markets")
            .searchable(text: $vm.query, prompt: "Search name or symbol")
            .refreshable { await vm.refresh() }
            .navigationDestination(for: Coin.self) { coin in
                CoinDetailView(coin: coin)
            }
        }
        .task { await vm.load() }
    }
}
