//
//  RemoteDatasourceProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

/// Protocol for remote data source with TYPE-SAFE methods
/// ✅ CLEAN ARCHITECTURE: Returns DTOs directly, not wrapped responses
/// ✅ TYPE SAFETY: Compiler enforces correct types at compile-time
/// ✅ SINGLE RESPONSIBILITY: Only deals with data fetching, not response structure
public protocol RemoteDatasourceProtocol {
    /// Fetches places from the remote API
    /// - Parameters:
    ///   - region: The region to search in
    ///   - query: The search query
    /// - Returns: Array of PlaceDto objects
    func fetchPlaces(region: String, query: String) async throws -> [PlaceDto]

    /// Fetches departures from the remote API
    /// - Parameters:
    ///   - region: The region to search in
    ///   - lineId: The line identifier
    ///   - date: The date for departures
    /// - Returns: Array of DepartureDto objects
    func fetchPlaceDepartures(region: String, lineId: String, date: String) async throws -> [DepartureDto]
}
