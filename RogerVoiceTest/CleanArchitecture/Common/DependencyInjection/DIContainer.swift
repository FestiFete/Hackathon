//
//  DIContainer.swift
//  RogerVoiceTest
//
//  Created by Claude Code on 25/10/2024.
//

import Foundation
import UIKit
import RogerVoiceFoundation

// MARK: - DIContainer Protocol

/// Dependency Injection Container protocol
/// Centralizes all dependency creation to achieve full Dependency Inversion Principle compliance
public protocol DIContainer {
    // MARK: ViewModels
    @MainActor func makePlacesViewModel() -> PlacesViewModelProtocol
    func makeLinesViewModel(place: PlaceEntity) -> LinesViewModel
    func makeTimetableViewModel(line: LineEntity) -> TimetableViewModel

    // MARK: ViewControllers
    @MainActor func makePlacesViewController(coordinator: PlacesCoordinatorProtocol) -> PlacesCompositionalLayoutViewController
    @MainActor func makePlacesTableViewController(coordinator: PlacesCoordinatorProtocol) -> PlacesViewController

    // MARK: Coordinators
    @MainActor func makePlacesCoordinator(navigationController: UINavigationController?) -> PlacesCoordinator
    @MainActor func makeLinesCoordinator(navigationController: UINavigationController?) -> LinesCoordinator
    @MainActor func makeTimetableCoordinator(navigationController: UINavigationController?) -> TimetableCoordinator

    // MARK: Repositories
    func makePlaceRepository() -> PlaceRepositoryProtocol
    func makeFavoritePlacesRepository() -> FavoritePlacesRepositoryProtocol

    // MARK: DataSources
    func makeLocalDataSource() -> LocalDataSourceProtocol
    func makeRemoteDataSource() -> RemoteDatasourceProtocol

    // MARK: Use Cases - Places
    func makeFetchPlaceUseCase() -> FetchPlaceUseCaseProtocol
    func makeGetFavoritePlacesUseCase() -> GetFavoritePlacesUseCaseProtocol
    func makeToggleFavoritePlaceUseCase() -> ToggleFavoritePlaceUseCaseProtocol
    func makeIsFavoritePlaceUseCase() -> IsFavoritePlaceUseCaseProtocol

    // MARK: Use Cases - Departures
    func makeFetchDeparturesUseCase() -> FetchDeparturesUseCaseProtocol

    // MARK: Configuration
    func makeAppConfiguration() -> AppConfigurationProtocol
}

// MARK: - Default Implementation

/// Default implementation of DIContainer
/// Creates all dependencies with proper dependency injection
public class DefaultDIContainer: DIContainer {

    // Singleton instances for stateless services
    private lazy var appConfiguration: AppConfigurationProtocol = AppConfiguration()
    private lazy var remoteDataSource: RemoteDatasourceProtocol = RemoteDatasource()
    private lazy var localDataSource: LocalDataSourceProtocol = LocalDataSource(key: .favoritePlaces)

    public init() {}

    // MARK: - ViewModels

    @MainActor
    public func makePlacesViewModel() -> PlacesViewModelProtocol {
        PlacesViewModel(
            fetchPlaceUseCase: makeFetchPlaceUseCase(),
            isFavoritePlaceUseCase: makeIsFavoritePlaceUseCase(),
            getFavoritePlacesUseCase: makeGetFavoritePlacesUseCase(),
            toogleFavoritePlaceUseCase: makeToggleFavoritePlaceUseCase()
        )
    }

    public func makeLinesViewModel(place: PlaceEntity) -> LinesViewModel {
        LinesViewModel(place: place)
    }

    public func makeTimetableViewModel(line: LineEntity) -> TimetableViewModel {
        TimetableViewModel(
            line: line,
            fetchDeparturesUseCase: makeFetchDeparturesUseCase()
        )
    }

    // MARK: - ViewControllers

    @MainActor
    public func makePlacesViewController(coordinator: PlacesCoordinatorProtocol) -> PlacesCompositionalLayoutViewController {
        PlacesCompositionalLayoutViewController(
            viewModel: makePlacesViewModel(),
            coordinator: coordinator
        )
    }

    @MainActor
    public func makePlacesTableViewController(coordinator: PlacesCoordinatorProtocol) -> PlacesViewController {
        let dataSource = TableViewDataSource<PlaceEntity>(reuseIdentifier: SearchTableViewCell.cellReuseIdentifier)
        let delegate = TableViewDelegate<PlaceEntity>(dataSource: dataSource) { place in
            coordinator.showLines(for: place)
        }

        return PlacesViewController(
            viewModel: makePlacesViewModel(),
            coordinator: coordinator,
            dataSource: dataSource,
            delegate: delegate
        )
    }

    // MARK: - Coordinators

    @MainActor
    public func makePlacesCoordinator(navigationController: UINavigationController?) -> PlacesCoordinator {
        PlacesCoordinator(
            navigationController: navigationController,
            container: self
        )
    }

    @MainActor
    public func makeLinesCoordinator(navigationController: UINavigationController?) -> LinesCoordinator {
        LinesCoordinator(
            navigationController: navigationController,
            container: self
        )
    }

    @MainActor
    public func makeTimetableCoordinator(navigationController: UINavigationController?) -> TimetableCoordinator {
        TimetableCoordinator(
            navigationController: navigationController,
            container: self
        )
    }

    // MARK: - Repositories

    public func makePlaceRepository() -> PlaceRepositoryProtocol {
        PlaceRepository(remoteDatasource: makeRemoteDataSource())
    }

    public func makeFavoritePlacesRepository() -> FavoritePlacesRepositoryProtocol {
        FavoritePlacesRepository(localDataSource: makeLocalDataSource())
    }

    // MARK: - DataSources

    public func makeLocalDataSource() -> LocalDataSourceProtocol {
        localDataSource
    }

    public func makeRemoteDataSource() -> RemoteDatasourceProtocol {
        remoteDataSource
    }

    // MARK: - Use Cases - Places

    public func makeFetchPlaceUseCase() -> FetchPlaceUseCaseProtocol {
        FetchPlaceUseCase(
            repository: makePlaceRepository(),
            configuration: makeAppConfiguration()
        )
    }

    public func makeGetFavoritePlacesUseCase() -> GetFavoritePlacesUseCaseProtocol {
        GetFavoritePlacesUseCase(
            repository: makeFavoritePlacesRepository()
        )
    }

    public func makeToggleFavoritePlaceUseCase() -> ToggleFavoritePlaceUseCaseProtocol {
        ToggleFavoritePlaceUseCase(
            repository: makeFavoritePlacesRepository()
        )
    }

    public func makeIsFavoritePlaceUseCase() -> IsFavoritePlaceUseCaseProtocol {
        IsFavoritePlaceUseCase(
            repository: makeFavoritePlacesRepository()
        )
    }

    // MARK: - Use Cases - Departures

    public func makeFetchDeparturesUseCase() -> FetchDeparturesUseCaseProtocol {
        FetchDeparturesUseCase(
            appConfiguration: makeAppConfiguration(),
            repository: makePlaceRepository()
        )
    }

    // MARK: - Configuration

    public func makeAppConfiguration() -> AppConfigurationProtocol {
        appConfiguration
    }

}
