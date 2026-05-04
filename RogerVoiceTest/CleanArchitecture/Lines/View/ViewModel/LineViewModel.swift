//
//  PlaceViewModel.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation
import Observation
import RogerVoiceFoundation

protocol LinesViewModelProtocol {
    var placeName: String { get }
    var placeLines: [LineEntity]? { get }
}

@Observable
public class LinesViewModel {
    let place: PlaceEntity

    public init(place: PlaceEntity) {
        self.place = place
    }
}

extension LinesViewModel: LinesViewModelProtocol {
    var placeName: String {
        place.name
    }

    var placeLines: [LineEntity]? {
        place.stopArea?.lines
    }
}
