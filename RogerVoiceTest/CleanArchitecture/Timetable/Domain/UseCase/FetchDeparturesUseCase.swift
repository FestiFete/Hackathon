//
//  FetchDeparturesUseCase.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

/// Use case for fetching departures for a specific line
/// This class belongs to the Domain layer and orchestrates business logic
/// It depends on PlaceRepositoryProtocol (abstraction) not on concrete implementation
///
/// ✅ CLEAN ARCHITECTURE: This UseCase no longer manipulates DTOs
/// The Repository handles the DTO → Entity conversion
public struct FetchDeparturesUseCase {
    let appConfiguration: AppConfigurationProtocol
    let repository: PlaceRepositoryProtocol

    public init(appConfiguration: AppConfigurationProtocol,
                repository: PlaceRepositoryProtocol) {
        self.appConfiguration = appConfiguration
        self.repository = repository
    }
}

extension FetchDeparturesUseCase: FetchDeparturesUseCaseProtocol {
    /// Executes the use case to fetch departures
    /// - Parameters:
    ///   - region: The region identifier
    ///   - lineId: The line identifier
    ///   - date: The date string for departures
    /// - Returns: Array of DepartureEntity (pure Domain objects)
    /// - Throws: Repository errors if fetching fails
    ///
    /// ✅ This method is now ultra-simple and focused on business logic:
    /// 1. Delegate to repository (which handles DTO conversion)
    /// 2. Return Entities to the presentation layer
    public func fetchPlaceDepartures(lineId: String, date: String) async throws -> [DepartureEntity] {
        // Simple delegation to repository
        // No DTO manipulation - the Repository handles that
        try await repository.fetchPlaceDepartures(region: appConfiguration.defaultRegion,
                                                  lineId: lineId,
                                                  date: date)
    }
}
