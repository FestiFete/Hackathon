//
//  GetFavoritePlacesUseCaseProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation

/// Protocol defining the use case for retrieving favorite places
/// This represents a single business operation in the Domain layer
public protocol GetFavoritePlacesUseCaseProtocol {
    /// Executes the use case to retrieve all favorite places
    /// - Returns: Array of PlaceEntity marked as favorites
    /// - Throws: Use case errors if retrieval fails
    func execute() throws -> [PlaceEntity]
}
