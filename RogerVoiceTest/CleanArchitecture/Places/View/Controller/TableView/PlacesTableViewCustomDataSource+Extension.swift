//
//  PlacesTableViewCustomDataSource+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import UIKit
import RogerVoiceFoundation

extension TableViewDataSource where T == PlaceEntity {

    func displayData(for itemLists: [T],
                     delegate: SearchTableViewCellDelegate,
                     viewModel: PlacesViewModelProtocol) {
        self.updateModels(models: itemLists)

        updateContent(cellConfigurator: { (data, cell) in
            guard let searchTableViewCell = cell as? SearchTableViewCell else { return }

            let isStared = viewModel.isPlaceFavorite(placeId: data.id)

            searchTableViewCell.configure(isStared: isStared,
                                          place: data,
                                          delegate: delegate)
        })
    }

    private func updateContent(cellConfigurator: @escaping CellConfigurator) {
        self.cellConfigurator = cellConfigurator
    }
}
