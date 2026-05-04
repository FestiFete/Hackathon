//
//  PlacesViewController.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import UIKit
import Combine
import RogerVoiceFoundation

public class PlacesViewController: UIViewController {
    private var viewModel: PlacesViewModelProtocol
    private var coordinator: PlacesCoordinatorProtocol
    private var dataSource: TableViewDataSource<PlaceEntity>
    private var delegate: TableViewDelegate<PlaceEntity>

    private var cancellables = Set<AnyCancellable>()

    private var headerView: UIKitHeaderView!
    private var tableView: UITableView!
    private var activityIndicator: UIActivityIndicatorView!

    init(viewModel: PlacesViewModelProtocol,
         coordinator: PlacesCoordinatorProtocol,
         dataSource: TableViewDataSource<PlaceEntity>,
         delegate: TableViewDelegate<PlaceEntity>) {
        self.viewModel = viewModel
        self.coordinator = coordinator
        self.dataSource = dataSource
        self.delegate = delegate
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()

        setup()
        bind()
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        PlacesViewConfigurator.setupNavigation(from: self)
    }

}

// MARK: Setup

extension PlacesViewController {

    private func setup() {
        setupHeaderView()
        setupTableView()
        setupActivityIndicator()
    }

    private func setupHeaderView() {
        headerView = PlacesViewConfigurator.setupHeaderView(from: self)
    }

    private func setupTableView() {
        tableView = PlacesViewConfigurator.setupTableView(from: self,
                                                          headerView: headerView,
                                                          dataSource: dataSource,
                                                          delegate: delegate)
    }

    private func setupActivityIndicator() {
        activityIndicator = PlacesViewConfigurator.setupActivityIndicator(from: self)
    }

}

// MARK: Biding

extension PlacesViewController {

    private func bind() {
        bindPlacesSubject()
        bindActivityIndcatorSubject()
        bindErrorSubject()
    }

    private func bindPlacesSubject() {
        viewModel.placesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] places in
                guard let self else { return }
                self.dataSource.displayData(for: places, delegate: self, viewModel: self.viewModel)
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
            .store(in: &cancellables)
    }

    private func bindActivityIndcatorSubject() {
        viewModel.isActivityIndicatorOnPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isActivityIndicatorOn in
                guard let self else { return }
                if isActivityIndicatorOn {
                    self.activityIndicator.startAnimating()
                } else {
                    self.activityIndicator.stopAnimating()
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

extension PlacesViewController {
    private func handleError(_ error: Error) {
        LogManager.log("Error: \(error)", type: .error, category: .network)
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: UIKitHeaderViewDelegate

extension PlacesViewController: UIKitHeaderViewDelegate {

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

// MARK: SearchTableViewCellDelegate

extension PlacesViewController: SearchTableViewCellDelegate {

    func didSelectStar(for place: PlaceEntity) {
        self.viewModel.updatePersistency(for: place)
    }

}

// MARK: Preview

#if DEBUG
    import SwiftUI

    struct PlacesViewControllerPreview: PreviewProvider {
        static var previews: some View {
            PlacesViewControllerRepresentable()
                .edgesIgnoringSafeArea(.all)
        }

        struct PlacesViewControllerRepresentable: UIViewControllerRepresentable {
            func makeUIViewController(context: Context) -> UIViewController {
                let placesCoordinator = PlacesCoordinator(navigationController: PreviewNavigationController(),
                                                          container: DefaultDIContainer())
                placesCoordinator.start()

                return placesCoordinator.navigationController ?? UINavigationController()
            }

            func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
        }
    }
#endif
