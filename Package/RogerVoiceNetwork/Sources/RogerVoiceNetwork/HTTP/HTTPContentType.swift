//
//  HTTPContentType.swift
//  RogerVoiceNetwork
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public enum HTTPContentType {
    case applicationJSON
    case applicationOctetStream
    case applicationZip
    case imagePng
    case multipartFormData(String?)

    var rawValue: String {
        switch self {
            case .applicationJSON:
                return "application/json"
            case .applicationOctetStream:
                return "application/octet-stream"
            case .applicationZip:
                return "application/zip"
            case .imagePng:
                return "image/png"
            case .multipartFormData(let boundary):
                guard let boundary = boundary else { return "multipart/form-data" }
                return "multipart/form-data; boundary=\(boundary)"
        }
    }
}
