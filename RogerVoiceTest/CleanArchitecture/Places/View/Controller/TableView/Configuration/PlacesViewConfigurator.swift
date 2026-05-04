//
//  PlacesViewConfigurator.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 16/10/2024.
//

import UIKit
import RogerVoiceFoundation

struct PlacesViewConfigurator {
    typealias PlacesControllerProtocol = (UIViewController & UIKitHeaderViewDelegate)

    static func setupNavigation(from viewController: UIViewController) {
        viewController.navigationController?.updateLargeTitleWithPrimaryTitleFont()
    }

    static func setupHeaderView(from viewController: PlacesControllerProtocol) -> UIKitHeaderView {
        let headerView = UIKitHeaderView(title: String(localized: "Places"), delegate: viewController)
        headerView.backgroundColor = .appGreen

        viewController.view.addSubview(headerView)

        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.leftAnchor.constraint(equalTo: viewController.view.leftAnchor).isActive = true
        headerView.rightAnchor.constraint(equalTo: viewController.view.rightAnchor).isActive = true
        headerView.topAnchor.constraint(equalTo: viewController.view.safeAreaLayoutGuide.topAnchor).isActive = true
        return headerView
    }

    static func setupTableView(from viewController: PlacesControllerProtocol,
                               headerView: UIKitHeaderView,
                               dataSource: TableViewDataSource<PlaceEntity>?,
                               delegate: TableViewDelegate<PlaceEntity>?) -> UITableView? {
        let tableView = UITableView()
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        tableView.dataSource = dataSource
        tableView.delegate = delegate
        tableView.separatorInset = UIEdgeInsets(top: .zero, left: 48, bottom: .zero, right: .zero)
        tableView.backgroundColor = .appBackground
        tableView.register(SearchTableViewCell.self, forCellReuseIdentifier: SearchTableViewCell.cellReuseIdentifier)
        tableView.separatorColor = .appGreen.withAlphaComponent(0.2)

        viewController.view.addSubview(tableView)

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.leftAnchor.constraint(equalTo: viewController.view.leftAnchor).isActive = true
        tableView.rightAnchor.constraint(equalTo: viewController.view.rightAnchor).isActive = true
        tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor).isActive = true
        tableView.bottomAnchor.constraint(equalTo: viewController.view.bottomAnchor).isActive = true
        return tableView
    }

    static func setupActivityIndicator(from viewController: PlacesControllerProtocol) -> UIActivityIndicatorView? {
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.center = viewController.view.center
        activityIndicator.hidesWhenStopped = true
        viewController.view.addSubview(activityIndicator)
        return activityIndicator
    }
}
