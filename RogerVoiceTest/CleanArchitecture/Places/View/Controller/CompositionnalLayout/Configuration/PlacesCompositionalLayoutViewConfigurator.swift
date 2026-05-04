//
//  PlacesCompositionalLayoutViewConfigurator.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 16/10/2024.
//

import UIKit
import SwiftUI

struct PlacesCompositionalLayoutViewConfigurator {
    typealias PlacesCompositionalLayoutViewControllerProtocol = (UIViewController & UICollectionViewDelegate & UIKitHeaderViewDelegate)

    struct CollectionViewConfiguration {
        let headerView: UIKitHeaderView
        let delegate: SearchCollectionViewCellDelegate
        let viewModel: PlacesViewModelProtocol
        let registerCells: [(class: AnyClass, reuseIdentifier: String)]
        let registerHeaders: [(class: AnyClass, reuseIdentifier: String)]
    }

    static func setupNavigation(from viewController: UIViewController) {
        viewController.navigationController?.updateLargeTitleWithPrimaryTitleFont()
    }

    static func setupHeaderView(from viewController: PlacesCompositionalLayoutViewControllerProtocol) -> UIKitHeaderView {

        let headerView = UIKitHeaderView(title: String(localized: "Places"), delegate: viewController)
        headerView.backgroundColor = .appGreen

        viewController.view.addSubview(headerView)

        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.leftAnchor.constraint(equalTo: viewController.view.leftAnchor).isActive = true
        headerView.rightAnchor.constraint(equalTo: viewController.view.rightAnchor).isActive = true
        headerView.topAnchor.constraint(equalTo: viewController.view.safeAreaLayoutGuide.topAnchor).isActive = true
        return headerView
    }

    @MainActor
    static func setupCollectionView(from viewController: PlacesCompositionalLayoutViewControllerProtocol,
                                    configuration: CollectionViewConfiguration) -> (collectionView: UICollectionView, dataSource: UICollectionViewDiffableDataSource<PlacesCompositionalLayoutViewController.Section, PlaceEntity>) {
        let collectionLayoutListConfiguration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        let layout = UICollectionViewCompositionalLayout.list(using: collectionLayoutListConfiguration)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)

        // Registering our cell class with the collection view
        // and assigning our diffable data source to it:

        configuration.registerCells.forEach { registerCell in
            collectionView.register(registerCell.class.self,
                                    forCellWithReuseIdentifier: registerCell.reuseIdentifier)
        }

        configuration.registerHeaders.forEach { registerHeader in
            collectionView.register(registerHeader.class.self,
                                    forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                    withReuseIdentifier: registerHeader.reuseIdentifier)
        }

        let dataSource = setupDataSource(collectionView: collectionView, delegate: configuration.delegate, viewModel: configuration.viewModel)
        collectionView.dataSource = dataSource
        collectionView.delegate = viewController

        collectionView.collectionViewLayout = UICollectionViewLayout.placesCollectionViewLayout

        viewController.view.addSubview(collectionView)

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.leftAnchor.constraint(equalTo: viewController.view.leftAnchor).isActive = true
        collectionView.rightAnchor.constraint(equalTo: viewController.view.rightAnchor).isActive = true
        collectionView.topAnchor.constraint(equalTo: configuration.headerView.bottomAnchor).isActive = true
        collectionView.bottomAnchor.constraint(equalTo: viewController.view.bottomAnchor).isActive = true

        return (collectionView: collectionView, dataSource: dataSource)
    }


    @MainActor
    static func setupDataSource(collectionView: UICollectionView, delegate: SearchCollectionViewCellDelegate, viewModel: PlacesViewModelProtocol) -> UICollectionViewDiffableDataSource<PlacesCompositionalLayoutViewController.Section, PlaceEntity> {
        let dataSource = UICollectionViewDiffableDataSource<PlacesCompositionalLayoutViewController.Section, PlaceEntity>(collectionView: collectionView,
                                                                                                                          cellProvider: setupCellRegistration(delegate: delegate, viewModel: viewModel).cellProvider)

        dataSource.supplementaryViewProvider = { (collectionView, kind, indexPath) -> UICollectionReusableView? in
            guard let headerView = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: SectionHeaderView.reuseIdentifier,
                for: indexPath) as? SectionHeaderView else { return nil }

            headerView.titleLabel.text = "Section \(indexPath.section + 1)"

            return headerView
        }

        return dataSource
    }

    static func setupActivityIndicator(from viewController: PlacesCompositionalLayoutViewControllerProtocol) -> UIActivityIndicatorView {
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.center = viewController.view.center
        activityIndicator.hidesWhenStopped = true
        viewController.view.addSubview(activityIndicator)
        return activityIndicator
    }

    typealias PlaceCell = UICollectionViewListCell
    typealias PlacesCellRegistration = UICollectionView.CellRegistration<PlaceCell, PlaceEntity>

    static func setupCellRegistration(delegate: SearchCollectionViewCellDelegate,
                                      viewModel: PlacesViewModelProtocol) -> PlacesCellRegistration {
        PlacesCellRegistration { cell, _, item in
            cell.contentConfiguration = SearchCollectionViewCellContentConfiguration(place: item,
                                                                                     isStared: item.isFavorite,
                                                                                     delegate: delegate)
        }
    }
}
