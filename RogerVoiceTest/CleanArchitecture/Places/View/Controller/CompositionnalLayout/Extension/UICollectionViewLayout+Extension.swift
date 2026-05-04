//
//  UICollectionViewLayout+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 16/10/2024.
//

import UIKit

extension UICollectionViewLayout {
    static var placesCollectionViewLayout: UICollectionViewLayout {
        UICollectionViewCompositionalLayout { sectionIndex, _ in

            switch PlacesCompositionalLayoutViewController.Section(rawValue: sectionIndex) {
                case .featured, .onSale:
                    return .placesGridLayoutSection
                case .all:
                    return .placesListLayoutSection
                case nil:
                    return nil
            }
        }
    }
}
