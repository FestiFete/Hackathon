//
//  RequestManager.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation
import RogerVoiceFoundation
import Combine

public class RequestManager {
    
    // MARK: Contants
    
    static let defaultCachePolicy: URLRequest.CachePolicy = .reloadIgnoringLocalAndRemoteCacheData
    static let defaultTimeout: TimeInterval = 30.0
    
    // MARK: Values
    
    public static func stringifyParam(_ param: Any) -> String { "\(param)" }
    
    // MARK: Actions
    
    public static func request(endpoint: APIEndpointable, for domain: APIDomainable) throws -> URLRequest {
        guard NetworkConfiguration.httpClient != nil else { fatalError("HTTP client is not defined") }
        
        do {
            let request = try domain.request(endpoint: endpoint)
            #if DEBUG
                LogManager.log("Send request \(request.httpMethod ?? "") \(request)", type: .debug, category: .network)
            #endif
            return request
        } catch {
            #if DEBUG
                LogManager.log("Cannot build request for endpoint(\(endpoint)) from domain(\(domain))", type: .error, category: .network)
            #endif
            throw(error)
        }
    }
}

extension RequestManager {
    public static func requestObject<T: Decodable>(endpoint: APIEndpointable, for domain: APIDomainable) async throws -> T {
        let request = try Self.request(endpoint: endpoint, for: domain)
        guard let client = NetworkConfiguration.httpClient else {
            throw NetworkError.missingClient
        }
        return try await client.requestObject(request: request, decoder: endpoint.jsonDecoder)
    }
}
