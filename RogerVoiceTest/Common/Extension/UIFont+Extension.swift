//
//  UIFont+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import UIKit
import RogerVoiceFoundation

extension UIFont {
    static func rogerVoiceFont(_ font: Fontable, size: CGFloat) -> UIFont? {
        return UIFont(name: font.fontName, size: size)
    }
}
