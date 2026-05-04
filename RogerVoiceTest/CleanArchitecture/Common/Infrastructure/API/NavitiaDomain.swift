//
//  RogerVoiceDomain.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import RogerVoiceNetwork

public struct NavitiaDomain {
    let apiHostname: String?
    let apiAccessKey: String?

    public init(apiHostname: String?, apiAccessKey: String?) {
        self.apiHostname = apiHostname
        self.apiAccessKey = apiAccessKey
    }
}

extension NavitiaDomain: APIDomainable {
    public var hostname: String { apiHostname ?? "" }
    public var accessKey: String { apiAccessKey ?? "" }
    public var httpHeaders: [HTTPHeaderField]? {
        var httpHeaders = [HTTPHeaderField]()

        if !accessKey.isEmpty {
            httpHeaders.append(HTTPHeaderField.authorization(accessKey))
        }

        httpHeaders.append(HTTPHeaderField.contentType(.applicationJSON))
        httpHeaders.append(HTTPHeaderField.accept(.applicationJSON))

        return httpHeaders
    }
}
