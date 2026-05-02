import NetworkLayer
import SwiftUI

struct CatsListView: View {
    @StateObject private var viewModel: CatsListViewModel

    init(viewModel: @autoclosure @escaping () -> CatsListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        content
            .navigationTitle("Cat Breeds")
            .navigationDestination(for: CatBreed.self) { breed in
                CatDetailView(breed: breed)
            }
            .task {
                if viewModel.state == .idle {
                    await viewModel.load()
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
                .progressViewStyle(.circular)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .empty:
            EmptyStateView(
                systemImage: "cat.fill",
                title: "No breeds yet",
                message: "We couldn't find any breeds. Try again in a moment.",
                buttonTitle: "Retry",
                action: retry
            )

        case .error(let message):
            EmptyStateView(
                systemImage: "exclamationmark.triangle",
                title: "Something went wrong",
                message: message,
                buttonTitle: "Retry",
                action: retry
            )

        case .loaded:
            breedsList
        }
    }

    private func retry() {
        Task { await viewModel.load() }
    }

    private var breedsList: some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(viewModel.breeds) { breed in
                    NavigationLink(value: breed) {
                        AppCard(
                            title: breed.name,
                            subtitle: breed.description,
                            imageURL: breed.image?.url,
                            imageSystemName: "cat"
                        )
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        if breed.id == viewModel.breeds.last?.id {
                            Task { await viewModel.loadNextPage() }
                        }
                    }
                }

                if viewModel.isLoadingNextPage {
                    ProgressView()
                        .padding(.vertical, AppTheme.Spacing.md)
                }
            }
            .padding(AppTheme.Spacing.md)
        }
    }
}
