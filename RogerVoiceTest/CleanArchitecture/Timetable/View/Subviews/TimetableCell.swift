//
//  TimetableCell.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import SwiftUI
import RogerVoiceFoundation

struct TimetableCell: View {
    let departure: DepartureEntity

    var body: some View {
        HStack(alignment: .top) {
            HStack {
                Image(departure.displayInformations.commercialMode.transportationImageName)

                Text(departure.displayInformations.label)
                    .textStyle(SwiftUITypography.line(color: Color(hex: departure.displayInformations.textColor)))
                    .padding()
                    .frame(height: 24)
                    .background(Color(hex: departure.displayInformations.color))
                    .clipShape(Capsule())
            }

            VStack(alignment: .leading) {
                Text(departure.stopDateTime.departureDateTime.toHourMin)
                    .textStyle(SwiftUITypography.time)

                Text(departure.displayInformations.direction)
                    .textStyle(SwiftUITypography.secondaryDescription)
                    .lineLimit(2)
            }
        }
        .alignement(.leading)
    }
}
