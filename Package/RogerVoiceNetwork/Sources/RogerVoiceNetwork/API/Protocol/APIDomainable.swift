//
//  APIDomainable.swift
//  
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//


import Foundation
import RogerVoiceFoundation

public protocol APIDomainable {
    var scheme: RequestScheme { get }
    var hostname: String { get }
    var rootPath: String? { get }
    var httpHeaders: [HTTPHeaderField]? { get }
    var defaultQueryParameters: [(key: String, value: Any)]? { get }
    var cachePolicy: URLRequest.CachePolicy { get }
    var timeoutInterval: TimeInterval { get }
}

public extension APIDomainable {
    var scheme: RequestScheme { .https }
    var rootPath: String? { nil }
    var httpHeaders: [HTTPHeaderField]? { nil }
    var defaultQueryParameters: [(key: String, value: Any)]? { nil }
    var cachePolicy: URLRequest.CachePolicy { RequestManager.defaultCachePolicy }
    var timeoutInterval: TimeInterval { RequestManager.defaultTimeout }
}

public extension APIDomainable {

    var rootUrl: URL? { rootUrlComponents?.url }

    var rootUrlComponents: URLComponents? {
        guard !hostname.isEmpty else { return nil }

        var urlComponents = URLComponents()
        urlComponents.scheme = scheme.rawValue
        urlComponents.host = hostname

        if let rootPath = rootPath {
            urlComponents.path = String.slash + rootPath
        }

        return urlComponents
    }

    func urlComponents(endpoint: APIEndpointable) -> URLComponents? {
        guard let rootUrlComponents = rootUrlComponents else { return nil }

        var urlComponents = rootUrlComponents

        if endpoint.pathComponents?.isEmpty == false {
            var pathComponentRoutes = [String]()
            if let rootPath = rootPath {
                pathComponentRoutes.append(rootPath)
            }
            if let pathComponents = endpoint.pathComponents {
                pathComponentRoutes.append(contentsOf: pathComponents.compactMap({ $0.route }))
            }
            if !pathComponentRoutes.isEmpty {
                urlComponents.path = String.slash + pathComponentRoutes.joined(separator: String.slash)
            }
        }

        var queryItems: [URLQueryItem] = []
        if let parameters = defaultQueryParameters {
            queryItems.append(contentsOf: parameters.compactMap({ URLQueryItem(name: $0.key, value: RequestManager.stringifyParam($0.value)) }))
        }
        if let parameters = endpoint.queryParameters {
            queryItems.append(contentsOf: parameters.compactMap({ URLQueryItem(name: $0.key, value: RequestManager.stringifyParam($0.value)) }))
        }
        if !queryItems.isEmpty {
            urlComponents.queryItems = queryItems
        }

        return urlComponents
    }

    func path(endpoint: APIEndpointable) -> String? {
        return urlComponents(endpoint: endpoint)?.path
    }

    func url(endpoint: APIEndpointable) -> URL? {
        return urlComponents(endpoint: endpoint)?.url
    }

    func urlComponentsForDomain(urlString: String) -> URLComponents? {
        guard let urlComponents = URLComponents(string: urlString),
              urlComponents.scheme == scheme.rawValue,
              urlComponents.host == hostname else { return nil }
        return urlComponents
    }

    func pathComponents(urlComponents: URLComponents, includesRootPath: Bool = false) -> [String]? {
        var pathComponents = urlComponents.path.components(separatedBy: String.slash).filter { !$0.isEmpty }

        guard rootPath == nil || rootPath == pathComponents.first else {
            return nil
        }

        if includesRootPath && rootPath != nil {
            pathComponents.removeFirst()
        }

        return pathComponents
    }

    func endpoint<T: APIEndpointable>(urlString: String) -> T? {
        guard let urlComponents = urlComponentsForDomain(urlString: urlString),
              let pathComponents = pathComponents(urlComponents: urlComponents) else { return nil }
        #if DEBUG
            LogManager.log("urlComponents \(urlComponents) - pathComponents \(pathComponents)", type: .debug, category: .network)
        #endif
        return T.endpoint(pathComponents: pathComponents, queryItems: urlComponents.queryItems)
    }

    func request(endpoint: APIEndpointable) throws -> URLRequest {
        guard let url = url(endpoint: endpoint) else {
            #if DEBUG
                LogManager.log("Cannot build URL for endpoint(\(endpoint))", type: .error, category: .network)
            #endif
            throw(NetworkError.emptyURL)
        }

        var request = URLRequest(url: url, cachePolicy: cachePolicy, timeoutInterval: timeoutInterval)

        request.httpMethod = endpoint.httpMethod.rawValue

        let processHeaderBlock: ((HTTPHeaderField) -> Void) = {
            guard let value = $0.value else { return }
            request.setValue(value, forHTTPHeaderField: $0.key)
        }
        httpHeaders?.forEach(processHeaderBlock)
        endpoint.additionalHttpHeaders?.forEach(processHeaderBlock)

        request.httpBody = endpoint.httpBody

        return request
    }
}
