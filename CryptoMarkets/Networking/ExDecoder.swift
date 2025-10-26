//
//  Decoder.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import Foundation

extension JSONDecoder {
    static func coinGeckoDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()

        // CoinGecko returns ISO-8601 timestamps sometimes with fractional seconds (e.g. ...Z or ...000Z).
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime]

        let isoFrac = ISO8601DateFormatter()
        isoFrac.formatOptions = [.withInternetDateTime, .withDashSeparatorInDate, .withColonSeparatorInTime, .withFractionalSeconds]

        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)
            if let d = isoFrac.date(from: str) ?? iso.date(from: str) {
                return d
            }
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid ISO8601 date: \(str)")
        }
        return decoder
    }
}
