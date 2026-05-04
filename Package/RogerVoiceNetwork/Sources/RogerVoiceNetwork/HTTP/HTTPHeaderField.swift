//
//  HTTPHeaderField.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation

public enum HTTPHeaderField {
    case authorization(String)
    case accept(HTTPContentType)
    case contentType(HTTPContentType)
    case custom(key: String, value: String)

    public var key: String {
        switch self {
            case .accept:
                return "Accept"
            case .authorization:
                return "Authorization"
            case .contentType:
                return "Content-Type"
            case .custom(let key, _):
                return key
        }
    }
    public var value: String? {
        switch self {
            case .accept(let type):
                return type.rawValue
            case .authorization(let accessKey):
                return accessKey
            case .contentType(let type):
                return type.rawValue
            case .custom(_, let value):
                return value
        }
    }
}
