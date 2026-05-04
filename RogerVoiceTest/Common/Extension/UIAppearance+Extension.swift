//
//  UIAppearance+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 16/10/2024.
//

import UIKit

extension UIAppearance {
    static func setupAppearance() {
        setupUINavigationBarAppearance()
    }

    private static func setupUINavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .appGreen
        appearance.shadowColor = UIColor.clear
        appearance.shadowImage = nil

        if let font = UIKitTypography.primaryTitle.font {
            appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                   .font: font]
        }

        if let font = UIKitTypography.primaryDescription.font {
            appearance.titleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                              .font: font]
        }

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance

        UINavigationBar.appearance().tintColor = .appWhite
        UINavigationBar.appearance().prefersLargeTitles = true
        UINavigationBar.appearance().isTranslucent = false
        UINavigationBar.appearance().barTintColor = .appGreen
    }
}
