//
//  Font+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import SwiftUI
import RogerVoiceFoundation

extension Font {
    static func rogerVoiceFont(_ font: Fontable, size: CGFloat) -> Font {
        return custom(font.fontName, size: size)
    }
}
