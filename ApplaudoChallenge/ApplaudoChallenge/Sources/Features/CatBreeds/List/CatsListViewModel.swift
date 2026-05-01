import Combine
import Foundation
import NetworkLayer

@MainActor
final class CatsListViewModel: ObservableObject {

    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case empty
        case error(String)
    }

    @Published private(set) var state: LoadState = .idle
    @Published private(set) var breeds: [CatBreed] = []
    @Published private(set) var isLoadingNextPage = false
    @Published private(set) var hasMorePages = true

    private let service: CatBreedsServiceType
    private let pageSize: Int
    private var currentPage = 0

    init(service: CatBreedsServiceType, pageSize: Int = 20) {
        self.service = service
        self.pageSize = pageSize
    }

    func load() async {
        guard state != .loading else { return }

        state = .loading
        currentPage = 0
        hasMorePages = true
        isLoadingNextPage = false

        do {
            let fetched = try await firstValue(service.breeds(limit: pageSize, page: 0))
            breeds = fetched
            hasMorePages = fetched.count == pageSize
            state = fetched.isEmpty ? .empty : .loaded
        } catch is CancellationError {
            return
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func loadNextPage() async {
        guard case .loaded = state, hasMorePages, !isLoadingNextPage else { return }

        let nextPage = currentPage + 1
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }

        do {
            let newBreeds = try await firstValue(service.breeds(limit: pageSize, page: nextPage))
            breeds.append(contentsOf: newBreeds)
            currentPage = nextPage
            hasMorePages = newBreeds.count == pageSize
        } catch is CancellationError {
            return
        } catch {
            hasMorePages = false
        }
    }

    private func firstValue<Output>(
        _ publisher: AnyPublisher<Output, NetworkError>
    ) async throws -> Output {
        for try await value in publisher.values {
            return value
        }
        throw CancellationError()
    }
}
