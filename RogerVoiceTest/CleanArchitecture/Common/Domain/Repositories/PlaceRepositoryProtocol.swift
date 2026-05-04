//
//  PlaceRepositoryProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

/// Repository protocol for managing place-related data operations
/// This belongs to the Domain layer and defines business contracts
/// without exposing infrastructure details (DTOs, network, etc.)
public protocol PlaceRepositoryProtocol {
    /// Fetches places based on region and search query
    /// - Parameters:
    ///   - region: The region to search in (e.g., "fr-idf")
    ///   - query: The search query string
    /// - Returns: Array of PlaceEntity (Domain objects, not DTOs)
    /// - Throws: Repository errors if fetching fails
    func fetchPlaces(region: String, query: String) async throws -> [PlaceEntity]

    /// Fetches departures for a specific line
    /// - Parameters:
    ///   - region: The region identifier
    ///   - lineId: The line identifier
    ///   - date: The date string for departures
    /// - Returns: Array of DepartureEntity (Domain objects, not DTOs)
    /// - Throws: Repository errors if fetching fails
    func fetchPlaceDepartures(region: String, lineId: String, date: String) async throws -> [DepartureEntity]
}
