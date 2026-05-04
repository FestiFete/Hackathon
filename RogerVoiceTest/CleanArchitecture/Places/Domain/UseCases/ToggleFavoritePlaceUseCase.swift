//
//  ToggleFavoritePlaceUseCase.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation
import RogerVoiceFoundation

/// Use case for toggling a place's favorite status
/// This class orchestrates the business logic for adding/removing favorites
/// It depends on FavoritePlacesRepositoryProtocol (abstraction) not on concrete implementation
public struct ToggleFavoritePlaceUseCase: ToggleFavoritePlaceUseCaseProtocol {

    // MARK: - Properties

    private let repository: FavoritePlacesRepositoryProtocol

    // MARK: - Initialization

    /// Initializes the use case with a repository
    /// - Parameter repository: The repository for managing favorite places
    public init(repository: FavoritePlacesRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - ToggleFavoritePlaceUseCaseProtocol

    public func execute(place: PlaceEntity) throws -> (places: [PlaceEntity], isRemoved: Bool) {
        // Check if the place is already a favorite
        let isFavorite = repository.isFavorite(place: place)

        #if DEBUG
            LogManager.log("Toggling favorite for place: \(place.name), currently favorite: \(isFavorite)", type: .debug, category: .persistency)
        #endif

        // Toggle the favorite status
        if isFavorite {
            let places = try repository.removeFavorite(place: place)
            return (places: places, isRemoved: true)
        } else {
            let places = try repository.addFavorite(place: place)
            return (places: places, isRemoved: false)
        }
    }
}
