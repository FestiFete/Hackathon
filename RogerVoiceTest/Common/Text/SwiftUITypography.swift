//
//  Typography.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import SwiftUI
import RogerVoiceFoundation

public struct SwiftUITypography {
    public static let primaryTitle = SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.bold, size: 34), color: .appWhite)

    public static let secondaryTitle = SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.medium, size: 30), color: .appWhite)

    public static let primaryDescription = SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.regular, size: 17), color: .appGreen)

    public static let secondaryDescription = SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.regular, size: 14), color: .appGrey)

    public static func line(color: Color) -> SwiftUITextStyle {
        SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.bold, size: 14), color: color)
    }

    public static let time = SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.bold, size: 19), color: .appBlack)

    public static let search = SwiftUITextStyle(font: .rogerVoiceFont(CustomFont.regular, size: 17), color: .appBlack)
}
