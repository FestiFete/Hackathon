//
//  RequestScheme.swift
//  
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation

public enum RequestScheme {
    public typealias RawValue = String

    case http, https, ftp, sftp, custom(String)

    public init?(rawValue: String) {
        switch rawValue {
            case "http":
                self = .http
            case "https":
                self = .https
            case "ftp":
                self = .ftp
            case "sftp":
                self = .sftp
            default:
                self = .custom(rawValue)
        }
    }

    public var rawValue: RawValue {
        switch self {
            case .custom(let customScheme):
                return customScheme
            default:
                return "\(self)"
        }
    }
}
