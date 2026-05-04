//
//  IsFavoritePlaceUseCase.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2025.
//

import RogerVoiceFoundation

/// Use case for toggling a place's favorite status
/// This class orchestrates the business logic for adding/removing favorites
/// It depends on FavoritePlacesRepositoryProtocol (abstraction) not on concrete implementation
public struct IsFavoritePlaceUseCase: IsFavoritePlaceUseCaseProtocol {

    // MARK: - Properties

    private let repository: FavoritePlacesRepositoryProtocol

    // MARK: - Initialization

    /// Initializes the use case with a repository
    /// - Parameter repository: The repository for managing favorite places
    public init(repository: FavoritePlacesRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - ToggleFavoritePlaceUseCaseProtocol

    public func execute(place: PlaceEntity) throws -> Bool {
        // Check if the place is already a favorite
        repository.isFavorite(place: place)
    }
}
