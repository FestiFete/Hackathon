//
//  IsFavoritePlaceUseCaseProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2025.
//

import Foundation

/// Protocol defining the use case for retrieving favorite places
/// This represents a single business operation in the Domain layer
public protocol IsFavoritePlaceUseCaseProtocol {
    /// Executes the use case to check if place ids favorite
    /// - Returns: Bool representing if the place is a favorite
    /// - Throws: Use case errors if retrieval fails
    func execute(place: PlaceEntity) throws -> Bool
}
