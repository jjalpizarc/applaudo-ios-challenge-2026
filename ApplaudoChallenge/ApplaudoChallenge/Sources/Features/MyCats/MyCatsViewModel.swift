import Foundation

@MainActor
final class MyCatsViewModel: ObservableObject {
    @Published private(set) var cats: [SavedCat] = []
    @Published private(set) var pendingDeletion: SavedCat?
    @Published private(set) var deleteError: String?

    private let store: SavedCatStoreType

    init(store: SavedCatStoreType) {
        self.store = store
    }

    func reload() {
        cats = store.loadAll().sorted { $0.createdAt > $1.createdAt }
    }

    func requestDelete(_ cat: SavedCat) {
        deleteError = nil
        pendingDeletion = cat
    }

    func cancelDelete() {
        pendingDeletion = nil
    }

    func dismissDeleteError() {
        deleteError = nil
    }

    func confirmDelete() {
        guard let cat = pendingDeletion else { return }
        pendingDeletion = nil
        do {
            try store.delete(id: cat.id)
            reload()
        } catch {
            deleteError = "Couldn't delete \(cat.name): \(error.localizedDescription)"
        }
    }
}
