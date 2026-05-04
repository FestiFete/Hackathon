//
//  HTTPClient.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation
import RogerVoiceFoundation
import Combine

public class HTTPClient: HTTPClientable {

    private var cancellables = Set<AnyCancellable>()

    public init() {}
}

extension HTTPClient {
    public func requestObject<T: Decodable>(request: URLRequest, decoder: JSONDecoder = JSONDecoder()) async throws -> T  {
        guard request.url != nil else {
            throw(NetworkError.emptyURL)
        }

        // Perform the request asynchronously
        let (data, response) = try await URLSession.shared.data(for: request)

        // Ensure the response is an HTTP response and check the status code
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.badResponse
        }

        guard httpResponse.statusCode == 200 else {
            #if DEBUG
                LogManager.log(String(data: data, encoding: .utf8), type: .error, category: .network)
            #endif
            let apiError = try decoder.decode(APIError.self, from: data)
            throw NetworkError.api(statusCode: httpResponse.statusCode, errors: [apiError.message])
        }
        //#if DEBUG
//        Logger.error(String(data: data, encoding: .utf8), type: .networkLogMode)
        //#endif
        return try decoder.decode(T.self, from: data)
    }
}
