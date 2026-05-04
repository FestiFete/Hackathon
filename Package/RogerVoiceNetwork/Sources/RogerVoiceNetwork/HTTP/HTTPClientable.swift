//
//  HTTPClientable.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation

public protocol HTTPClientable: AnyObject {
    func requestObject<T: Decodable>(request: URLRequest, decoder: JSONDecoder) async throws -> T
}
