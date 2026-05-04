//
//  NetworkError.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation
import RogerVoiceFoundation

public enum NetworkError: Errorable {
    case unknown
    case emptyURL
    case missingClient
    case encoding
    case badRequest // 400
    case unauthorized // 401
    case accessDenied // 403
    case notFound // 404
    case internalServerError // 500
    case serviceUnavailable // 503
    case unavailableDomain
    case missingToken
    case badResponse
    case api(statusCode: Int, errors: [String])

    public var domain: String { "navitia.error.server.\(self)" }
    public var code: Int {
        switch self {
            case .api(let status, _):
                return status
            default:
                return 0
        }
    }
    public var message: String? {
        switch self {
            case .api(_, let errors):
                return errors.description
            default:
                return nil
        }
    }

    public init(with statusCode: Int) {
        switch statusCode {
            case 400:
                #if DEBUG
                    LogManager.log("HTTP error BAD REQUEST \(statusCode)", type: .error, category: .network)
                #endif
                self = .badRequest
            case 401:
                #if DEBUG
                    LogManager.log("HTTP error UNAUTHORIZED \(statusCode)", type: .error, category: .network)
                #endif
                self = .unauthorized
            case 403:
                #if DEBUG
                    LogManager.log("HTTP error ACCESS DENIED \(statusCode)", type: .error, category: .network)
                #endif
                self = .accessDenied
            case 404:
                #if DEBUG
                    LogManager.log("HTTP error NOT FOUND \(statusCode)", type: .error, category: .network)
                #endif
                self = .notFound
            case 500:
                #if DEBUG
                    LogManager.log("HTTP error INTERNAL SERVER ERROR \(statusCode)", type: .error, category: .network)
                #endif
                self = .internalServerError
            case 503:
                #if DEBUG
                    LogManager.log("HTTP error SERVICE UNAVAILABLE \(statusCode)", type: .error, category: .network)
                #endif
                self = .serviceUnavailable
            default:
                #if DEBUG
                    LogManager.log("HTTP error codes unhandled \(statusCode)", type: .error, category: .network)
                #endif
                self = .unknown
        }
    }
}
