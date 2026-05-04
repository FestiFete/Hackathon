//
//  NetworkConfiguration.swift
//  
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation

public struct NetworkConfiguration {
    private static var _navitiaDomain: APIDomainable?
    private static let domainQueue = DispatchQueue(label: "navitiaDomainQueue")

    public static var navitiaDomain: APIDomainable? {
        get {
            return domainQueue.sync { _navitiaDomain }
        }
        set {
            domainQueue.async(flags: .barrier) {
                _navitiaDomain = newValue
            }
        }
    }

    private static var _httpClient: HTTPClientable?
    private static let httpClientQueue = DispatchQueue(label: "httpClientQueue")

    public static var httpClient: HTTPClientable? {
        get {
            return httpClientQueue.sync { _httpClient }
        }
        set {
            httpClientQueue.async(flags: .barrier) {
                _httpClient = newValue
            }
        }
    }
}
