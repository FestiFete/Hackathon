//
//  PlacesCompositionalLayoutViewController.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 13/10/2024.
//

import UIKit
import Combine
import RogerVoiceFoundation

public class PlacesCompositionalLayoutViewController: UIViewController {
    enum Section: Int, CaseIterable {
        case featured
        case onSale
        case all
    }

    var viewModel: PlacesViewModelProtocol
    var coordinator: PlacesCoordinatorProtocol

    private var cancellables = Set<AnyCancellable>()

    private var headerView: UIKitHeaderView!
    private var collectionView: UICollectionView!
    //    private lazy var dataSource = makeDataSource()
    var dataSource: UICollectionViewDiffableDataSource<PlacesCompositionalLayoutViewController.Section, PlaceEntity>?

    private var activityIndicator: UIActivityIndicatorView!

    init(viewModel: PlacesViewModelProtocol, coordinator: PlacesCoordinatorProtocol) {
        self.viewModel = viewModel
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        self.headerView = PlacesCompositionalLayoutViewConfigurator.setupHeaderView(from: self)

        let configuration = PlacesCompositionalLayoutViewConfigurator.CollectionViewConfiguration(
            headerView: headerView,
            delegate: self,
            viewModel: viewModel,
            registerCells: [(class: SearchCollectionViewCell.self, reuseIdentifier: SearchCollectionViewCell.reuseIdentifier)],
            registerHeaders: [(class: SectionHeaderView.self, reuseIdentifier: SectionHeaderView.reuseIdentifier)]
        )

        let collectionViewConfig = PlacesCompositionalLayoutViewConfigurator.setupCollectionView(from: self,
                                                                                                 configuration: configuration)
        self.collectionView = collectionViewConfig.collectionView
        self.dataSource = collectionViewConfig.dataSource
        self.activityIndicator = PlacesCompositionalLayoutViewConfigurator.setupActivityIndicator(from: self)
        bind()
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        PlacesCompositionalLayoutViewConfigurator.setupNavigation(from: self)
    }
}

// MARK: Biding

extension PlacesCompositionalLayoutViewController {
    private func bind() {
        bindPlacesSubject()
        bindActivityIndcatorSubject()
        bindErrorSubject()
    }

    private func bindPlacesSubject() {
        viewModel.placesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] places in
                var snapshot = NSDiffableDataSourceSnapshot<Section, PlaceEntity>()
                snapshot.appendSections(Section.allCases)

                snapshot.appendItems(Array(places), toSection: .featured)
                snapshot.appendItems(Array(places), toSection: .onSale)
                snapshot.appendItems(Array(places), toSection: .all)

                self?.dataSource?.apply(snapshot)
            }
            .store(in: &cancellables)
    }

    private func bindActivityIndcatorSubject() {
        viewModel.isActivityIndicatorOnPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isActivityIndicatorOn in
                if isActivityIndicatorOn {
                    self?.activityIndicator.startAnimating()
                } else {
                    self?.activityIndicator.stopAnimating()
                }
            }
            .store(in: &cancellables)
    }

    private func bindErrorSubject() {
        viewModel.errorPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                guard let self, let error else { return }
                self.handleError(error)
            }
            .store(in: &cancellables)
    }
}

// MARK: Error

extension PlacesCompositionalLayoutViewController {
    private func handleError(_ error: Error) {
        LogManager.log("Error: \(error)", type: .error, category: .network)
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

}

// MARK: UICollectionViewDelegate

extension PlacesCompositionalLayoutViewController: UICollectionViewDelegate {
    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let place = dataSource?.itemIdentifier(for: indexPath) else { return }
        coordinator.showLines(for: place)
    }
}

// MARK: UIKitHeaderViewDelegate

extension PlacesCompositionalLayoutViewController: UIKitHeaderViewDelegate {
    func textFieldDidChange(text: String) {
        if text.isEmpty {
            viewModel.clearPlaces()
        } else {
            Task {
                do {
                    try await viewModel.fetchPlaces(query: text)
                } catch {
                    LogManager.log("Error: \(error.localizedDescription)", type: .error, category: .network)
                }
            }
        }
    }

    func textFieldDidClear() {
        viewModel.clearPlaces()
    }
}

extension PlacesCompositionalLayoutViewController: SearchCollectionViewCellDelegate {
    func didSelectStar(for place: PlaceEntity) {
        self.viewModel.updatePersistency(for: place)
        // ✅ No need to call reloadData() with DiffableDataSource
        // The snapshot will be updated automatically via bindPlacesSubject()
    }

}

#if DEBUG
    import SwiftUI

    struct PlacesCompositionalLayoutViewPreview: PreviewProvider {
        static var previews: some View {
            PlacesCompositionalLayoutViewRepresentable()
                .edgesIgnoringSafeArea(.all)
        }

        struct PlacesCompositionalLayoutViewRepresentable: UIViewControllerRepresentable {
            func makeUIViewController(context: Context) -> UIViewController {
                let container = DefaultDIContainer()
                let placesCoordinator = PlacesCoordinator(navigationController: PreviewNavigationController(),
                                                          container: container)
                placesCoordinator.start()

                return placesCoordinator.navigationController ?? UINavigationController()
            }

            func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
        }
    }
#endif
