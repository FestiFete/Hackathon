//
//  NavitiaEndpoint.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import RogerVoiceNetwork

public enum NavitiaEndpoint: APIEndpointable {
    case places(region: String, query: String)
    case placeDepartures(region: String, lineId: String, date: String)

    public var pathComponents: [APIPathComponentable]? {
        let pathComponents: [NavitiaPathComponent]
        switch self {
            case .places(let region, _):
                pathComponents = [.v1, .coverage, .custom(value: region), .places]
            case .placeDepartures(let region, let lineId, _):
                pathComponents = [.v1, .coverage, .custom(value: region), .lines, .custom(value: lineId), .departures]
        }
        return pathComponents
    }

    public var queryParameters: [(key: String, value: Any)]? {
        switch self {
            case .places(_, let query):
                return [(key: "q", value: query)]
            case .placeDepartures(_, _, let date):
                return [(key: "from_datetime", value: date)]
        }
    }

    public var dateFormatter: DateFormatter? {
        return DateFormatter.navitiaApiFormatter
    }

//    public var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy? {
//        return .iso8601
//    }

    public var keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy? {
        return .convertFromSnakeCase
    }
}
