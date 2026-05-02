import Combine
import Foundation
import Testing
@testable import ApplaudoChallenge
import NetworkLayer

@MainActor
@Suite("CatsListViewModel")
struct CatsListViewModelTests {

    @Test("Loaded no empty")
    func loadSuccess() async {
        let breed = makeBreed(id: "abys", name: "Abyssinian")
        let service = StubService(pages: [.success([breed])])
        let viewModel = CatsListViewModel(service: service, pageSize: 20)

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.breeds == [breed])
        #expect(viewModel.hasMorePages == false)
    }

    @Test("Empty on success")
    func loadEmpty() async {
        let service = StubService(pages: [.success([])])
        let viewModel = CatsListViewModel(service: service, pageSize: 20)

        await viewModel.load()

        #expect(viewModel.state == .empty)
        #expect(viewModel.breeds.isEmpty)
        #expect(viewModel.hasMorePages == false)
    }

    @Test("Server error scenario")
    func loadError() async {
        let service = StubService(pages: [.failure(.serverError(statusCode: 500, data: Data()))])
        let viewModel = CatsListViewModel(service: service, pageSize: 20)

        await viewModel.load()

        guard case .error = viewModel.state else {
            return
        }
    }

    @Test("loadNextPage appends to breeds and updates hasMorePages when there are only a few pages")
    func paginationAppendsAndStops() async {
        let firstPage = (0..<2).map { makeBreed(id: "id\($0)", name: "Breed \($0)") }
        let secondPage = [makeBreed(id: "idtest", name: "Random Breed")]
        let service = StubService(pages: [.success(firstPage), .success(secondPage)])
        let viewModel = CatsListViewModel(service: service, pageSize: 2)

        await viewModel.load()
        #expect(viewModel.state == .loaded)
        #expect(viewModel.breeds.count == 2)
        #expect(viewModel.hasMorePages == true)

        await viewModel.loadNextPage()

        #expect(viewModel.breeds.count == 3)
        #expect(viewModel.breeds.last == secondPage[0])
        #expect(viewModel.hasMorePages == false)
        #expect(viewModel.isLoadingNextPage == false)
    }

    @Test("loadNextPage fails: preserves loaded list and stops pagination")
    func paginationFailureKeepsListVisible() async {
        let firstPage = (0..<2).map { makeBreed(id: "id\($0)", name: "Breed \($0)") }
        let service = StubService(pages: [
            .success(firstPage),
            .failure(.serverError(statusCode: 503, data: Data()))
        ])
        let viewModel = CatsListViewModel(service: service, pageSize: 2)

        await viewModel.load()
        await viewModel.loadNextPage()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.breeds == firstPage)
        #expect(viewModel.hasMorePages == false)
        #expect(viewModel.isLoadingNextPage == false)
    }
}

// MARK: - Test Doubles
private final class StubService: CatBreedsServiceType, @unchecked Sendable {
    private var pages: [Result<[CatBreed], NetworkError>]

    init(pages: [Result<[CatBreed], NetworkError>]) {
        self.pages = pages
    }

    func breeds(limit: Int, page: Int) -> AnyPublisher<[CatBreed], NetworkError> {
        let next = pages.isEmpty ? .success([]) : pages.removeFirst()
        return next.publisher.eraseToAnyPublisher()
    }
}

private func makeBreed(id: String, name: String) -> CatBreed {
    CatBreed(
        id: id,
        name: name,
        description: "Test breed",
        origin: "Test",
        temperament: "Calm",
        lifeSpan: "10 - 12"
    )
}
