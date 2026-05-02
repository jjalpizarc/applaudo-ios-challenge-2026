import Foundation

final class UserDefaultsSavedCatStore: SavedCatStoreType {
    private let defaults: UserDefaults
    private let key: String

    init(
        defaults: UserDefaults = .standard,
        key: String = "applaudo.savedCats.v1"
    ) {
        self.defaults = defaults
        self.key = key
    }

    func save(_ cat: SavedCat) throws {
        var current = loadAll()
        current.append(cat)
        try persist(current)
    }

    func loadAll() -> [SavedCat] {
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([SavedCat].self, from: data)) ?? []
    }

    func delete(id: UUID) throws {
        let remaining = loadAll().filter { $0.id != id }
        try persist(remaining)
    }

    private func persist(_ cats: [SavedCat]) throws {
        let data = try JSONEncoder().encode(cats)
        defaults.set(data, forKey: key)
    }
}
