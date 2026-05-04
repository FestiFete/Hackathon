//
//  PlacesViewModel.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Combine
import RogerVoiceFoundation
import RogerVoicePersistency
import Observation

@MainActor
public protocol PlacesViewModelProtocol: Observable {
    var placesPublisher: Published<[PlaceEntity]>.Publisher { get }
    var errorPublisher: Published<Error?>.Publisher { get }
    var isActivityIndicatorOnPublisher: Published<Bool>.Publisher { get }
    var favoritePlaceIdsPublisher: Published<Set<String>>.Publisher { get }

    func clearPlaces()
    func fetchPlaces(query: String) async throws
    func updatePersistency(for place: PlaceEntity)
    func isPlaceFavorite(placeId: String) -> Bool
}

@MainActor
public class PlacesViewModel: PlacesViewModelProtocol, Observable {
    public var placesPublisher: Published<[PlaceEntity]>.Publisher { $places }
    public var errorPublisher: Published<Error?>.Publisher { $error }
    public var isActivityIndicatorOnPublisher: Published<Bool>.Publisher { $isActivityIndicatorOn }
    public var favoritePlaceIdsPublisher: Published<Set<String>>.Publisher { $favoritePlaceIds }

    @Published internal var places: [PlaceEntity] = []
    @Published internal var error: Error?
    @Published internal var isActivityIndicatorOn: Bool = false
    @Published internal var favoritePlaceIds: Set<String> = []

    private let fetchPlaceUseCase: FetchPlaceUseCaseProtocol
    private let isFavoritePlaceUseCase: IsFavoritePlaceUseCaseProtocol
    private let getFavoritePlacesUseCase: GetFavoritePlacesUseCaseProtocol
    private let toogleFavoritePlaceUseCase: ToggleFavoritePlaceUseCaseProtocol
    private var usingPersistedData: Bool

    public init(fetchPlaceUseCase: FetchPlaceUseCaseProtocol,
                isFavoritePlaceUseCase: IsFavoritePlaceUseCaseProtocol,
                getFavoritePlacesUseCase: GetFavoritePlacesUseCaseProtocol,
                toogleFavoritePlaceUseCase: ToggleFavoritePlaceUseCaseProtocol) {
        self.fetchPlaceUseCase = fetchPlaceUseCase
        self.isFavoritePlaceUseCase = isFavoritePlaceUseCase
        self.getFavoritePlacesUseCase = getFavoritePlacesUseCase
        self.toogleFavoritePlaceUseCase = toogleFavoritePlaceUseCase
        self.usingPersistedData = false
        self.clearPlaces()
    }

}

// MARK: PlacesViewModelProtocol

extension PlacesViewModel {

    public func clearPlaces() {
        self.usingPersistedData = true
        self.places = persistedPlaces()
    }

    public func fetchPlaces(query: String) async throws {
        do {
            try await updatePlaces(query: query)
        } catch {
            handleFetchError(error)
        }
    }

    private func updatePlaces(query: String) async throws {
        if query.isEmpty {
            self.usingPersistedData = true
            self.places = persistedPlaces()
        } else {
            self.usingPersistedData = false
            toggleActivityIndicator(true)
            self.places = try await fetchPlaceUseCase.fetchPlaces(query: query)
            toggleActivityIndicator(false)
        }
    }

    private func handleFetchError(_ error: Error) {
        toggleActivityIndicator(false)
        self.error = error
    }

    private func toggleActivityIndicator(_ state: Bool) {
        isActivityIndicatorOn = state
    }

    public func updatePersistency(for place: PlaceEntity) {
        do {
            let (updatedFavorites, isRemoved) = try toogleFavoritePlaceUseCase.execute(place: place)

            // Track favorite IDs
            favoritePlaceIds = Set(updatedFavorites.map { $0.id })

            if usingPersistedData == true, isRemoved {
                // Remove the place from the list if we're showing favorites
                places.removeAll(where: { $0.id == place.id })
            } else {
                // Force UI refresh by creating a new array
                // This triggers Combine's @Published to notify observers
                self.places = places.map { $0 }
            }
        } catch {
            #if DEBUG
                LogManager.log("Failed to updatePersistency with error: \(error)", type: .error, category: .persistency)
            #endif
        }
    }

    public func isPlaceFavorite(placeId: String) -> Bool {
        favoritePlaceIds.contains(placeId)
    }

}

// MARK: Persistency

extension PlacesViewModel {

    private func persistedPlaces() -> [PlaceEntity] {
        do {
            let places = try getFavoritePlacesUseCase.execute()
            // Populate favorite IDs
            favoritePlaceIds = Set(places.map { $0.id })
            return places
        } catch {
            return []
        }
    }

}
