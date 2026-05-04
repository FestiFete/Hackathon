//
//  FavoritePlacesRepositoryProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation

/// Protocol defining operations for managing favorite places
/// This abstraction belongs to the Domain layer and defines business operations
/// without exposing implementation details
public protocol FavoritePlacesRepositoryProtocol {
    /// Retrieves all favorite places
    /// - Returns: Array of PlaceEntity marked as favorites
    /// - Throws: Repository errors if retrieval fails
    func getFavoritePlaces() throws -> [PlaceEntity]

    /// Adds a place to favorites
    /// - Parameter place: The place to add to favorites
    /// - Returns: Updated array of all favorite places
    /// - Throws: Repository errors if operation fails
    func addFavorite(place: PlaceEntity) throws -> [PlaceEntity]

    /// Removes a place from favorites
    /// - Parameter place: The place to remove from favorites
    /// - Returns: Updated array of all favorite places
    /// - Throws: Repository errors if operation fails
    func removeFavorite(place: PlaceEntity) throws -> [PlaceEntity]

    /// Checks if a place is marked as favorite
    /// - Parameter place: The place to check
    /// - Returns: true if the place is a favorite, false otherwise
    func isFavorite(place: PlaceEntity) -> Bool
}
