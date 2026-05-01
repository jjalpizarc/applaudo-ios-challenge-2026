//
//  CatBreedsServiceTests.swift
//  NetworkLayerTests
//

import Combine
import Foundation
import Testing
@testable import NetworkLayer

@Suite("CatBreedsService")
struct CatBreedsServiceTests {

    @Test("decoding: JSON into [CatBreed]")
    func successDecodesBreeds() async throws {
        let json = """
        [{
          "id": "abys",
          "name": "Abyssinian",
          "description": "Active and curious.",
          "origin": "Egypt",
          "temperament": "Active, Energetic",
          "life_span": "14 - 15",
          "weight": { "imperial": "7  -  10", "metric": "3 - 5" },
          "image": { "id": "0XYvRd7oD", "url": "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg", "width": 1204, "height": 1445 },
          "reference_image_id": "0XYvRd7oD"
        }]
        """.data(using: .utf8)!

        let service = CatBreedsService(requester: StubRequester(result: .success(json)))

        let breeds = try await firstValue(service.breeds(limit: 20, page: 0))
        #expect(breeds.count == 1)
        #expect(breeds[0].id == "abys")
        #expect(breeds[0].name == "Abyssinian")
        #expect(breeds[0].lifeSpan == "14 - 15")
        #expect(breeds[0].image?.url.absoluteString == "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg")
    }

    @Test("Malformed JSON")
    func decodingFailureIsMapped() async {
        let malformed = #"{"not":"an array"}"#.data(using: .utf8)!
        let service = CatBreedsService(requester: StubRequester(result: .success(malformed)))

        do {
            _ = try await firstValue(service.breeds(limit: 20, page: 0))
            Issue.record("Expected failure")
        } catch let error as NetworkError {
            if case .decodingFailed = error {
            } else {
                Issue.record("Expected decodingFailed, got \(error)")
            }
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
}

// MARK: - Test Doubles
private struct StubRequester: NetworkingRequesterType {
    let result: Result<Data, NetworkError>

    func execute(request: NetworkingTargetType) -> AnyPublisher<Data, NetworkError> {
        result.publisher.eraseToAnyPublisher()
    }
}

// MARK: - Combine helpers
private func firstValue<Output>(
    _ publisher: AnyPublisher<Output, NetworkError>
) async throws -> Output {
    for try await value in publisher.values {
        return value
    }
    throw CancellationError()
}
