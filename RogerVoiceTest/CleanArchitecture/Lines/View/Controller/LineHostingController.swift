//
//  LinesHostingController.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import UIKit
import SwiftUI

class LinesHostingController: UIViewController {

    var viewModel: LinesViewModelProtocol?
    var coordinator: LinesCoordinatorProtocol?

    private lazy var onTimetableCellTap: (LineEntity) -> Void = { line in
        self.coordinator?.showTimetable(line: line)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()

        guard let viewModel else { return }

        let placeDetailView = LinesView(viewModel: viewModel, onTimetableCellTap: onTimetableCellTap)

        let hostingController = UIHostingController(rootView: placeDetailView)

        addChild(hostingController)

        view.addSubview(hostingController.view)

        hostingController.view.translatesAutoresizingMaskIntoConstraints = false

        hostingController.view.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        hostingController.view.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        hostingController.view.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true

        hostingController.didMove(toParent: self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigation()
    }

    func setupNavigation() {
        self.navigationController?.updateLargeTitleWithSecondaryTitleFont()
    }

}

#if DEBUG
    import SwiftUI

    struct LinesHostingControllerPreview: PreviewProvider {
        static var previews: some View {
            LinesHostingControllerRepresentable()
                .edgesIgnoringSafeArea(.all)
        }

        struct LinesHostingControllerRepresentable: UIViewControllerRepresentable {
            func makeUIViewController(context: Context) -> UIViewController {
                let commercialMode = LineCommercialModeEntity(id: "commercial_mode:Bus", name: "Bus")
                let line = LineEntity(id: "line:IDFM:C00163", name: "Rambouillet - Gros Billot", commercialMode: commercialMode, color: "E180AD", textColor: "FFFFFF", code: "1")
                let stopArea = StopAreaEntity(lines: [line])
                let place = PlaceEntity(id: "id", name: "Rambouillet (Rambouillet)", stopArea: stopArea, isFavorite: false)

                let container = DefaultDIContainer()
                let placesCoordinator = PlacesCoordinator(navigationController: PreviewNavigationController(),
                                                          container: container)
                placesCoordinator.start()
                placesCoordinator.showLines(for: place)

                return placesCoordinator.navigationController ?? UINavigationController()
            }

            func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
        }
    }
#endif
