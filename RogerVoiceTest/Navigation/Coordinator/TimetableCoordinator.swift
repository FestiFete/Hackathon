//
//  TimetableCoordinator.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import UIKit
import SwiftUI

@MainActor
public class TimetableCoordinator {
    var navigationController: UINavigationController?
    private let container: DIContainer

    init(navigationController: UINavigationController?, container: DIContainer) {
        self.navigationController = navigationController
        self.container = container
    }

    func showTimetable(for line: LineEntity) {
        let viewModel = container.makeTimetableViewModel(line: line)

        let view = TimetableView(viewModel: viewModel)
        let timetableViewHostingView = UIHostingController(rootView: view)
        timetableViewHostingView.title = line.name

        let backItem = UIBarButtonItem()
        backItem.title = String(localized: "Lines")

        navigationController?.viewControllers.last?.navigationItem.backBarButtonItem = backItem
        navigationController?.pushViewController(timetableViewHostingView, animated: true)
    }
}
