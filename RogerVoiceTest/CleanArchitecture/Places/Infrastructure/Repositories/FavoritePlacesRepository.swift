//
//  FavoritePlacesRepository.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation

/// Implementation of FavoritePlacesRepositoryProtocol
/// ✅ STRUCT: Stateless repository - coherent with PlaceRepository
/// This struct uses LocalDataSource to persist favorite places
/// It belongs to the Infrastructure layer and implements Domain protocols
public struct FavoritePlacesRepository: FavoritePlacesRepositoryProtocol {

    // MARK: - Properties

    private let localDataSource: LocalDataSourceProtocol

    // MARK: - Initialization

    /// Initializes the repository with a local data source
    /// - Parameter localDataSource: The data source for local storage operations
    public init(localDataSource: LocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }

    // MARK: - FavoritePlacesRepositoryProtocol

    public func getFavoritePlaces() throws -> [PlaceEntity] {
        let favoritesSet: Set<PlaceEntity> = try localDataSource.read()
        return Array(favoritesSet)
    }

    public func addFavorite(place: PlaceEntity) throws -> [PlaceEntity] {
        let updatedSet = try localDataSource.write(object: place)
        return Array(updatedSet)
    }

    public func removeFavorite(place: PlaceEntity) throws -> [PlaceEntity] {
        let updatedSet = try localDataSource.delete(object: place)
        return Array(updatedSet)
    }

    public func isFavorite(place: PlaceEntity) -> Bool {
        do {
            let favorites: Set<PlaceEntity> = try localDataSource.read()
            return favorites.contains(where: { $0.id == place.id })
        } catch {
            // If we can't read favorites, assume the place is not a favorite
            return false
        }
    }
}
