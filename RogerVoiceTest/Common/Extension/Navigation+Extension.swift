//
//  Navigation+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 10/10/2024.
//

import UIKit

extension UINavigationController {
    func updateLargeTitleWithPrimaryTitleFont() {
        if let font = UIKitTypography.primaryTitle.font {
            self.navigationBar.standardAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                                              .font: font]
            self.navigationBar.scrollEdgeAppearance?.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                                                 .font: font]
            self.navigationBar.compactAppearance?.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                                              .font: font]
        }
    }
    func updateLargeTitleWithSecondaryTitleFont() {
        if let font = UIKitTypography.secondaryTitle.font {
            self.navigationBar.standardAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                                              .font: font]
            self.navigationBar.scrollEdgeAppearance?.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                                                 .font: font]
            self.navigationBar.compactAppearance?.largeTitleTextAttributes = [.foregroundColor: UIColor.appWhite,
                                                                              .font: font]
        }
    }
}
