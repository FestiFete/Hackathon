//
//  UICollectionViewCellRegistration+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 16/10/2024.
//

@preconcurrency import UIKit

extension UICollectionView.CellRegistration where Item: Sendable {
    var cellProvider: (UICollectionView, IndexPath, Item) -> Cell {
        return { [registration = self] collectionView, indexPath, product in
            collectionView.dequeueConfiguredReusableCell(using: registration,
                                                         for: indexPath,
                                                         item: product)
        }
    }
}
