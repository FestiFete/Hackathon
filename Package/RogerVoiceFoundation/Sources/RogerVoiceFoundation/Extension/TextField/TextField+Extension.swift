//
//  TextField+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import UIKit

public extension UITextField {
    func applyTextStyle(_ style: UIKitTextStyle) {
        self.font = style.font
        self.textColor = style.color
    }
}
