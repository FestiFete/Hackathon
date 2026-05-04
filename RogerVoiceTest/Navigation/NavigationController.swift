//
//  NavigationController.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 10/10/2024.
//

#if DEBUG
    import Foundation
    import UIKit

    class PreviewNavigationController: UINavigationController {

        override func viewDidLoad() {
            super.viewDidLoad()

            self.view.backgroundColor = .appGreen

            self.navigationBar.tintColor = .appWhite
            self.navigationBar.prefersLargeTitles = true
            self.navigationBar.isTranslucent = false
            self.navigationBar.backgroundColor = .appGreen
        }

    }

#endif
