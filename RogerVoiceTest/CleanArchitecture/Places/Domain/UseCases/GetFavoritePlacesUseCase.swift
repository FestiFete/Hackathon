//
//  GetFavoritePlacesUseCase.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation

/// Use case for retrieving favorite places
/// This class orchestrates the business logic for getting favorites
/// It depends on FavoritePlacesRepositoryProtocol (abstraction) not on concrete implementation
public struct GetFavoritePlacesUseCase: GetFavoritePlacesUseCaseProtocol {

    // MARK: - Properties

    private let repository: FavoritePlacesRepositoryProtocol

    // MARK: - Initialization

    /// Initializes the use case with a repository
    /// - Parameter repository: The repository for managing favorite places
    public init(repository: FavoritePlacesRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - GetFavoritePlacesUseCaseProtocol

    public func execute() throws -> [PlaceEntity] {
        try repository.getFavoritePlaces()
    }
}
