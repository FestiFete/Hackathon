//
//  ToggleFavoritePlaceUseCaseProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation

/// Protocol defining the use case for toggling a place's favorite status
/// This represents a single business operation in the Domain layer
public protocol ToggleFavoritePlaceUseCaseProtocol {
    /// Executes the use case to toggle a place's favorite status
    /// If the place is already a favorite, it will be removed
    /// If the place is not a favorite, it will be added
    /// - Parameter place: The place to toggle
    /// - Returns: Updated array of all favorite places after the toggle
    /// - Throws: Use case errors if operation fails
    func execute(place: PlaceEntity) throws -> (places: [PlaceEntity], isRemoved: Bool)
}
