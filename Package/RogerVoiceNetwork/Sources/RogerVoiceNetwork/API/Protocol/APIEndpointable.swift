//
//  APIEndpointable.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation

public protocol APIEndpointable {
    var httpMethod: HTTPMethod { get }
    var pathComponents: [APIPathComponentable]? { get }
    var additionalHttpHeaders: [HTTPHeaderField]? { get }
    var queryParameters: [(key: String, value: Any)]? { get }
    var httpBody: Data? { get }
    var dateFormatter: DateFormatter? { get }
    var keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy? { get }
    var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy? { get }
    static func endpoint(pathComponents: [String], queryItems: [URLQueryItem]?) -> Self?
}

public extension APIEndpointable {
    var httpMethod: HTTPMethod { .get }
    var pathComponents: [APIPathComponentable]? { nil }
    var additionalHttpHeaders: [HTTPHeaderField]? { nil }
    var queryParameters: [(key: String, value: Any)]? { nil }
    var httpBody: Data? { nil }
    var dateFormatter: DateFormatter? { nil }
    var keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy? { nil }
    var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy? { nil }

    var jsonDecoder: JSONDecoder {
        let jsonDecoder = JSONDecoder()

        if let dateFormatter {
            jsonDecoder.dateDecodingStrategy = .formatted(dateFormatter)
        } else if let dateDecodingStrategy {
            jsonDecoder.dateDecodingStrategy = dateDecodingStrategy
        }

        if let keyDecodingStrategy {
            jsonDecoder.keyDecodingStrategy = keyDecodingStrategy
        }

        return jsonDecoder
    }

    static func endpoint(pathComponents: [String], queryItems: [URLQueryItem]?) -> Self? { nil }
}

