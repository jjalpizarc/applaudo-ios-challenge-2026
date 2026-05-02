import Combine
import Foundation
import NetworkLayer

@MainActor
final class AddCatViewModel: ObservableObject {
    enum Step: Int, CaseIterable {
        case basics = 0
        case breed
        case description
        case confirmation
    }

    enum BreedsState: Equatable {
        case idle
        case loading
        case loaded
        case error(String)
    }

    enum Validation {
        static let nameMinLength = 2
        static let descriptionMinLength = 5
        static let maxAge = 30
    }

    // MARK: Form fields

    @Published var name: String = ""
    @Published var ageText: String = ""
    @Published var selectedBreed: CatBreed?
    @Published var notes: String = ""

    // MARK: Step + UI state

    @Published private(set) var currentStep: Step = .basics
    @Published private(set) var showErrors: Bool = false
    @Published private(set) var saveError: String?

    // MARK: Breed catalog

    @Published private(set) var availableBreeds: [CatBreed] = []
    @Published private(set) var breedsState: BreedsState = .idle

    // MARK: Dependencies

    private let store: SavedCatStoreType
    private let breedsService: CatBreedsServiceType

    init(store: SavedCatStoreType, breedsService: CatBreedsServiceType) {
        self.store = store
        self.breedsService = breedsService
    }

    // MARK: Validation

    var nameError: String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "Name is required." }
        if trimmed.count < Validation.nameMinLength {
            return "Name must be at least \(Validation.nameMinLength) characters."
        }
        return nil
    }

    var ageError: String? {
        if ageText.isEmpty { return "Age is required." }
        guard let age = Int(ageText) else { return "Age must be a whole number." }
        if age <= 0 { return "Age must be a positive number." }
        if age > Validation.maxAge { return "Age must be \(Validation.maxAge) or less." }
        return nil
    }

    var breedError: String? {
        selectedBreed == nil ? "Please pick a breed." : nil
    }

    var descriptionError: String? {
        let trimmed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "A short description is required." }
        if trimmed.count < Validation.descriptionMinLength {
            return "Description must be at least \(Validation.descriptionMinLength) characters."
        }
        return nil
    }

    var canAdvance: Bool {
        switch currentStep {
        case .basics: return nameError == nil && ageError == nil
        case .breed: return breedError == nil
        case .description: return descriptionError == nil
        case .confirmation: return false
        }
    }

    var isAtFirstStep: Bool { currentStep == .basics }
    var isAtFinalEditStep: Bool { currentStep == .description }

    // MARK: Step transitions

    func attemptAdvance() {
        guard canAdvance else {
            showErrors = true
            return
        }

        showErrors = false

        switch currentStep {
        case .basics: currentStep = .breed
        case .breed: currentStep = .description
        case .description: persistAndAdvance()
        case .confirmation: break
        }
    }

    func goBack() {
        showErrors = false
        switch currentStep {
        case .basics, .confirmation: return
        case .breed: currentStep = .basics
        case .description: currentStep = .breed
        }
    }

    func reset() {
        name = ""
        ageText = ""
        selectedBreed = nil
        notes = ""
        currentStep = .basics
        showErrors = false
        saveError = nil
    }

    // MARK: Side effects

    func loadBreedsIfNeeded() async {
        switch breedsState {
        case .loaded, .loading: return
        case .idle, .error: break
        }

        breedsState = .loading
        do {
            // not using pagination here, future enhancement
            let breeds = try await firstValue(breedsService.breeds(limit: 100, page: 0))
            availableBreeds = breeds
            breedsState = .loaded
        } catch is CancellationError {
            breedsState = .idle
        } catch {
            breedsState = .error(error.localizedDescription)
        }
    }

    private func persistAndAdvance() {
        guard let age = Int(ageText), let breed = selectedBreed else { return }

        let cat = SavedCat(
            id: UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            breedId: breed.id,
            breedName: breed.name,
            age: age,
            description: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: Date()
        )

        do {
            try store.save(cat)
            saveError = nil
            currentStep = .confirmation
        } catch {
            saveError = "Couldn't save: \(error.localizedDescription)"
        }
    }
}
