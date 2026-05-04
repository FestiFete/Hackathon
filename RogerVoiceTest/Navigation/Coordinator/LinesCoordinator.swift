//
//  LinesCoordinator.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import UIKit

@MainActor
protocol LinesCoordinatorProtocol {
    func showLines(for place: PlaceEntity)
    func showTimetable(line: LineEntity)
}

@MainActor
public class LinesCoordinator {
    var navigationController: UINavigationController?
    private let container: DIContainer

    init(navigationController: UINavigationController?, container: DIContainer) {
        self.navigationController = navigationController
        self.container = container
    }
}

extension LinesCoordinator: LinesCoordinatorProtocol {

    func showLines(for place: PlaceEntity) {
        let linesViewModel = container.makeLinesViewModel(place: place)

        let linesViewController = LinesHostingController()
        linesViewController.viewModel = linesViewModel
        linesViewController.coordinator = self
        linesViewController.title = place.name

        let backItem = UIBarButtonItem()
        backItem.title = String(localized: "Places")

        navigationController?.viewControllers.last?.navigationItem.backBarButtonItem = backItem
        navigationController?.pushViewController(linesViewController, animated: true)
    }

    func showTimetable(line: LineEntity) {
        let coordinator = container.makeTimetableCoordinator(navigationController: navigationController)
        coordinator.showTimetable(for: line)
    }

}
