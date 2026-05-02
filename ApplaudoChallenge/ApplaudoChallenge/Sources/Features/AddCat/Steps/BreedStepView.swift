import NetworkLayer
import SwiftUI

struct BreedStepView: View {
    @ObservedObject var viewModel: AddCatViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            SectionHeader(
                title: "Pick a breed",
                subtitle: "Closest match is fine.",
                systemImage: "pawprint"
            )

            content

            if viewModel.showErrors, let breedError = viewModel.breedError {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.caption)
                    Text(breedError)
                        .font(AppTheme.Fonts.caption)
                }
                .foregroundColor(AppTheme.Colors.error)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.breedsState {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .error(let message):
            EmptyStateView(
                systemImage: "exclamationmark.triangle",
                title: "Couldn't load breeds",
                message: message,
                buttonTitle: "Retry",
                action: retry
            )

        case .loaded:
            breedList
        }
    }

    private var breedList: some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.xs) {
                ForEach(viewModel.availableBreeds) { breed in
                    BreedPickerRow(
                        breed: breed,
                        isSelected: viewModel.selectedBreed == breed
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { viewModel.selectedBreed = breed }
                }
            }
        }
    }

    private func retry() {
        Task { await viewModel.loadBreedsIfNeeded() }
    }
}

private struct BreedPickerRow: View {
    let breed: CatBreed
    let isSelected: Bool

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            thumbnail
                .frame(width: 40, height: 40)
                .clipShape(Circle())

            Text(breed.name)
                .font(AppTheme.Fonts.body)
                .foregroundColor(AppTheme.Colors.textPrimary)
                .lineLimit(1)

            Spacer()

            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundColor(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.border)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(isSelected ? AppTheme.Colors.primary.opacity(0.08) : AppTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let url = breed.image?.url {
            AsyncImage(url: url) { phase in
                if case .success(let image) = phase {
                    image.resizable().scaledToFill()
                } else {
                    fallback
                }
            }
        } else {
            fallback
        }
    }

    private var fallback: some View {
        Image(systemName: "cat")
            .font(.callout)
            .foregroundColor(AppTheme.Colors.primary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.Colors.primary.opacity(0.1))
    }
}
