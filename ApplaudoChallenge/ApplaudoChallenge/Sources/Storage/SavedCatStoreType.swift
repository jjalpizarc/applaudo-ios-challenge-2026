import Foundation

protocol SavedCatStoreType {
    func save(_ cat: SavedCat) throws
    func loadAll() -> [SavedCat]
    func delete(id: UUID) throws
}
