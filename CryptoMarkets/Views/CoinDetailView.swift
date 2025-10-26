//
//  CoinDetailView.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import SwiftUI

struct CoinDetailView: View {
    let coin: Coin

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                Divider().padding(.vertical, 4)
                VStack(spacing: 8) {
                    StatRow(label: "Market Cap", value: coin.marketCap.map { $0.usdCurrency } ?? "—")
                    StatRow(label: "24h Volume", value: coin.totalVolume.map { $0.usdCurrency } ?? "—")
                    StatRow(label: "24h High / Low", value: pair(coin.high24h, coin.low24h))

                    StatRow(label: "Circulating Supply",
                            value: coin.circulatingSupply.map { $0.compactNumber } ?? "—")
                    StatRow(label: "Total Supply",
                            value: coin.totalSupply.map { $0.compactNumber } ?? "—")
                    StatRow(label: "Max Supply",
                            value: coin.maxSupply.map { $0.compactNumber } ?? "—")

                    StatRow(label: "All‑Time High (ATH)",
                            value: coin.ath.map { $0.usdCurrency } ?? "—")
                    if let athChange = coin.athChangePercentage {
                        StatRow(label: "Since ATH",
                                value: (athChange / 100).formatted(.percent.precision(.fractionLength(2))))
                    }

                    StatRow(label: "All‑Time Low (ATL)",
                            value: coin.atl.map { $0.usdCurrency } ?? "—")
                    if let atlChange = coin.atlChangePercentage {
                        StatRow(label: "Since ATL",
                                value: (atlChange / 100).formatted(.percent.precision(.fractionLength(2))))
                    }

                    if let updated = coin.lastUpdated {
                        StatRow(label: "Last Updated",
                                value: updated.formatted(date: .abbreviated, time: .shortened))
                    }
                }
            }
            .padding()
        }
        .navigationTitle(coin.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        HStack(spacing: 16) {
            AsyncImage(url: URL(string: coin.image)) { phase in
                switch phase {
                case .empty: ProgressView().frame(width: 64, height: 64)
                case .success(let image):
                    image.resizable().scaledToFit()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                case .failure:
                    Image(systemName: "bitcoinsign.circle")
                        .resizable().scaledToFit()
                        .frame(width: 64, height: 64)
                        .foregroundColor(.secondary)
                @unknown default:
                    EmptyView()
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(coin.name).font(.title2).bold()
                Text(coin.symbol.uppercased()).foregroundColor(.secondary)
                if let rank = coin.marketCapRank {
                    Label("Rank \(rank)", systemImage: "number")
                        .font(.caption)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                if let price = coin.currentPrice {
                    Text(price, format: .currency(code: "USD")).font(.title3).bold()
                }
                if let pct = coin.priceChangePercentage24h {
                    let up = pct >= 0
                    Text(pct / 100, format: .percent.precision(.fractionLength(2)))
                        .foregroundColor(up ? .green : .red)
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
    }

    private func pair(_ high: Double?, _ low: Double?) -> String {
        guard let h = high, let l = low else { return "—" }
        return "\(h.usdCurrency) / \(l.usdCurrency)"
    }
}

private struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value).bold().multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 6)
    }
}

private extension Double {
    var usdCurrency: String { self.formatted(.currency(code: "USD")) }
    var compactNumber: String { self.formatted(.number.notation(.compactName)) }
}
