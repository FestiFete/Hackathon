//
//  UIKitTypography.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import UIKit
import RogerVoiceFoundation

public struct UIKitTypography {
    public static let primaryTitle = UIKitTextStyle(font: .rogerVoiceFont(CustomFont.bold, size: 34), color: .appWhite)

    public static let secondaryTitle = UIKitTextStyle(font: .rogerVoiceFont(CustomFont.medium, size: 30), color: .appWhite)

    public static let primaryDescription = UIKitTextStyle(font: .rogerVoiceFont(CustomFont.regular, size: 17), color: .appGreen)

    public static let secondaryDescription = UIKitTextStyle(font: .rogerVoiceFont(CustomFont.regular, size: 14), color: .appGrey)

    public static func line(color: UIColor) -> UIKitTextStyle {
        UIKitTextStyle(font: .rogerVoiceFont(CustomFont.bold, size: 14), color: color)
    }

    public static let time = UIKitTextStyle(font: .rogerVoiceFont(CustomFont.bold, size: 19), color: .appBlack)

    public static let search = UIKitTextStyle(font: .rogerVoiceFont(CustomFont.regular, size: 17), color: .appBlack)
}
