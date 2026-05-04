//
//  PlacesCoordinator.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import UIKit
import RogerVoiceFoundation

@MainActor
public protocol PlacesCoordinatorProtocol {
    func start()
    func showLines(for place: PlaceEntity)
}

@MainActor
public class PlacesCoordinator {
    var navigationController: UINavigationController?
    private let container: DIContainer

    init(navigationController: UINavigationController?, container: DIContainer) {
        self.navigationController = navigationController
        self.container = container
    }
}

extension PlacesCoordinator: PlacesCoordinatorProtocol {

    public func start() {
//        startTableView()
        startCompositionnaleLayoutView()
    }

    func startTableView() {
        let placesViewController = container.makePlacesTableViewController(coordinator: self)
        placesViewController.title = String(localized: "Places")
        navigationController?.pushViewController(placesViewController, animated: true)
    }

    func startCompositionnaleLayoutView() {
        let placesViewController = container.makePlacesViewController(coordinator: self)
        placesViewController.title = String(localized: "Places")
        navigationController?.pushViewController(placesViewController, animated: true)
    }

    public func showLines(for place: PlaceEntity) {
        let coordinator = container.makeLinesCoordinator(navigationController: navigationController)
        coordinator.showLines(for: place)
    }

}
