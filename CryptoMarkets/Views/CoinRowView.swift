//
//  CoinRowView.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import SwiftUI

struct CoinRowView: View {
    let coin: Coin

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: coin.image)) { phase in
                switch phase {
                case .empty:
                    ProgressView().frame(width: 32, height: 32)
                case .success(let image):
                    image.resizable().scaledToFit()
                        .frame(width: 32, height: 32)
                        .clipShape(Circle())
                case .failure:
                    Image(systemName: "bitcoinsign.circle")
                        .resizable().scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.secondary)
                @unknown default:
                    EmptyView()
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(coin.name).font(.headline)
                Text(coin.symbol.uppercased())
                    .font(.subheadline).foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if let price = coin.currentPrice {
                    Text(price, format: .currency(code: "USD")).font(.headline)
                } else {
                    Text("—").foregroundColor(.secondary)
                }

                if let pct = coin.priceChangePercentage24h {
                    let up = pct >= 0
                    Text(pct / 100, format: .percent.precision(.fractionLength(2)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(up ? .green : .red)
                } else {
                    Text("--").font(.subheadline).foregroundColor(.secondary)
                }
            }
        }
        .contentShape(Rectangle())
    }
}
