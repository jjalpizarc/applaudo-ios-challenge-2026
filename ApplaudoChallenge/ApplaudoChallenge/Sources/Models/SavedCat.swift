import Foundation

struct SavedCat: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let breedId: String
    let breedName: String
    let age: Int
    let description: String
    let createdAt: Date
}
