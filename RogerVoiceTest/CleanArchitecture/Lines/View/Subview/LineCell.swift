//
//  LineCell.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import SwiftUI
import RogerVoiceFoundation

struct LineCell: View {
    let line: LineEntity

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HStack {
                    Image(line.commercialMode.transportationImageName)

                    Text(line.code)
                        .textStyle(SwiftUITypography.line(color: Color(hex: line.textColor)))
                        .padding()
                        .frame(height: 24)
                        .background(Color(hex: line.color))
                        .clipShape(Capsule())
                }

                Text(line.name)
                    .textStyle(SwiftUITypography.secondaryDescription)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .alignement(.leading)
        }
    }
}
