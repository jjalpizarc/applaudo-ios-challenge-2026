//
//  CatBreedsTarget.swift
//  NetworkLayer
//

import Foundation
import Moya

// MARK: - Cat Breeds Target
enum CatBreedsTarget {
    case list(limit: Int, page: Int)
}

// MARK: - NetworkingTargetType Conformance
extension CatBreedsTarget: NetworkingTargetType {
    var requestPath: String {
        switch self {
        case .list:
            return "breeds"
        }
    }

    var requestMethod: RequestMethod {
        switch self {
        case .list:
            return .get
        }
    }

    var task: Moya.Task {
        switch self {
        case .list(let limit, let page):
            return .requestParameters(
                parameters: ["limit": limit, "page": page],
                encoding: URLEncoding.queryString
            )
        }
    }
}
