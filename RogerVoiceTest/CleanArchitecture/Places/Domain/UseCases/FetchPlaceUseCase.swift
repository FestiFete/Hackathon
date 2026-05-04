//
//  FetchPlaceUseCase.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

/// Use case for fetching places based on a search query
/// This class belongs to the Domain layer and orchestrates business logic
/// It depends on PlaceRepositoryProtocol (abstraction) not on concrete implementation
///
/// ✅ CLEAN ARCHITECTURE: This UseCase no longer manipulates DTOs
/// The Repository handles the DTO → Entity conversion
public struct FetchPlaceUseCase {
    let repository: PlaceRepositoryProtocol
    var configuration: AppConfigurationProtocol

    public init(repository: PlaceRepositoryProtocol,
                configuration: AppConfigurationProtocol) {
        self.repository = repository
        self.configuration = configuration
    }
}

extension FetchPlaceUseCase: FetchPlaceUseCaseProtocol {
    /// Executes the use case to fetch places
    /// - Parameter query: The search query string
    /// - Returns: Array of PlaceEntity (pure Domain objects)
    /// - Throws: Repository errors if fetching fails
    ///
    /// ✅ This method is now ultra-simple and focused on business logic:
    /// 1. Get the region from configuration
    /// 2. Delegate to repository (which handles DTO conversion)
    /// 3. Return Entities to the presentation layer
    public func fetchPlaces(query: String) async throws -> [PlaceEntity] {
        // Simple delegation to repository
        // No DTO manipulation - the Repository handles that
        try await repository.fetchPlaces(region: configuration.defaultRegion, query: query)
    }
}
