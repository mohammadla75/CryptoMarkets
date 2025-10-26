//
//  Network.swift
//  CryptoMarkets
//
//  Created by MAC on 8/3/1404 AP.
//

import Foundation

extension URLSession {
    func dataWithContinuation(for request: URLRequest) async throws -> (Data, URLResponse) {
        var task: URLSessionDataTask?

        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                task = self.dataTask(with: request) { data, response, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                        return
                    }
                    guard let data = data, let response = response else {
                        continuation.resume(throwing: URLError(.badServerResponse))
                        return
                    }
                    continuation.resume(returning: (data, response))
                }
                task?.resume()
            }
        } onCancel: {
            task?.cancel()
        }
    }

    func dataWithContinuation(from url: URL) async throws -> (Data, URLResponse) {
        try await dataWithContinuation(for: URLRequest(url: url))
    }
}
