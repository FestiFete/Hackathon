//
//  HTTPMethod.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation

public enum HTTPMethod {
    case connect, delete, get, head, options, patch, post, put, trace
    public var rawValue: String { "\(self)".uppercased() }
}
