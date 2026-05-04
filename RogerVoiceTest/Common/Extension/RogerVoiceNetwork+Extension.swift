//
//  RogerVoiceNetwork+Extension.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 16/10/2024.
//

import RogerVoiceNetwork
import RogerVoiceFoundation

extension RogerVoiceNetwork {
    static func setupNetwork() {
        NetworkConfiguration.httpClient = HTTPClient()

        let apiHostname = (try? BundleHelper.value(for: BundleKeys.Application.apiHostName)) ?? ""
        let apiAccessKey = (try? BundleHelper.value(for: BundleKeys.Application.apiAccessKey)) ?? ""
        NetworkConfiguration.navitiaDomain = NavitiaDomain(apiHostname: apiHostname,
                                                           apiAccessKey: apiAccessKey)
    }
}
