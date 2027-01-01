//
//  URLSession+Protocol.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/19.
//

import Foundation

/// A protocol that abstracts `URLSession` to enable dependency injection and facilitate testing.
/// Implement this protocol in types that need to perform network requests, such as `URLSession` or mock objects in test cases.
protocol URLSessionProtocol {
    func data(from url: URL) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

extension URLSessionProtocol {
    /// Returns the body, or throws if the server responded with an HTTP error.
    func successfulData(from url: URL) async throws -> Data {
        let (data, response) = try await data(from: url)
        if let statusCode = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(statusCode) {
            throw CLIError(message: "Failed to download \(url): HTTP \(statusCode).")
        }
        return data
    }
}
