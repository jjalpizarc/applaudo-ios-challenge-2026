//
//  CatBreedsService.swift
//  NetworkLayer
//

import Combine
import Foundation
import Moya

// MARK: - Cat Breeds Service Type
public protocol CatBreedsServiceType {
    func breeds(limit: Int, page: Int) -> AnyPublisher<[CatBreed], NetworkError>
}

// MARK: - Cat Breeds Service
public struct CatBreedsService: CatBreedsServiceType {
    private let requester: NetworkingRequesterType

    public init() {
        self.requester = NetworkingRequester(provider: .networkingProvider())
    }

    init(requester: NetworkingRequesterType) {
        self.requester = requester
    }

    public func breeds(limit: Int, page: Int) -> AnyPublisher<[CatBreed], NetworkError> {
        requester.execute(request: CatBreedsTarget.list(limit: limit, page: page))
    }
}
