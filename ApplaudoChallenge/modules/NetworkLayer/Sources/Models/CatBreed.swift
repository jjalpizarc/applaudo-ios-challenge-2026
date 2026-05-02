//
//  CatBreed.swift
//  NetworkLayer
//

import Foundation

// MARK: - Cat Breed
public struct CatBreed: Decodable, Identifiable, Equatable, Hashable {
    public let id: String
    public let name: String
    public let description: String
    public let origin: String
    public let temperament: String
    public let lifeSpan: String
    public let weight: Weight?
    public let image: BreedImage?
    public let referenceImageId: String?

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case origin
        case temperament
        case lifeSpan = "life_span"
        case weight
        case image
        case referenceImageId = "reference_image_id"
    }

    public init(
        id: String,
        name: String,
        description: String,
        origin: String,
        temperament: String,
        lifeSpan: String,
        weight: Weight? = nil,
        image: BreedImage? = nil,
        referenceImageId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.origin = origin
        self.temperament = temperament
        self.lifeSpan = lifeSpan
        self.weight = weight
        self.image = image
        self.referenceImageId = referenceImageId
    }
}

// MARK: - Weight
public extension CatBreed {
    struct Weight: Decodable, Equatable, Hashable {
        public let imperial: String
        public let metric: String

        public init(imperial: String, metric: String) {
            self.imperial = imperial
            self.metric = metric
        }
    }
}

// MARK: - Breed Image
public extension CatBreed {
    struct BreedImage: Decodable, Equatable, Hashable {
        public let id: String
        public let url: URL
        public let width: Int?
        public let height: Int?

        public init(id: String, url: URL, width: Int? = nil, height: Int? = nil) {
            self.id = id
            self.url = url
            self.width = width
            self.height = height
        }
    }
}
