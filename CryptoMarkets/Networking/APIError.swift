//
//  APIError.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//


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
