import NetworkLayer
import SwiftUI

struct CatDetailView: View {

    let breed: CatBreed

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                heroImage

                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    quickFacts
                    textSection(title: "Temperament", systemImage: "sparkles", text: breed.temperament)
                    textSection(title: "About", systemImage: "doc.text", text: breed.description)
                }
                .padding(.horizontal, AppTheme.Spacing.md)
            }
            .padding(.bottom, AppTheme.Spacing.lg)
        }
        .navigationTitle(breed.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var heroImage: some View {
        AsyncImage(url: breed.image?.url) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .empty, .failure:
                heroPlaceholder
            @unknown default:
                heroPlaceholder
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 280)
        .clipped()
        .background(AppTheme.Colors.surface)
    }

    private var heroPlaceholder: some View {
        Image(systemName: "cat.fill")
            .font(.system(size: 80))
            .foregroundColor(AppTheme.Colors.primary.opacity(0.3))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.Colors.surface)
    }

    private var quickFacts: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
            fact(label: "Origin", value: breed.origin, systemImage: "globe")
            fact(label: "Life span", value: lifeSpanText, systemImage: "heart")
        }
    }

    private var lifeSpanText: String {
        breed.lifeSpan.isEmpty ? "" : "\(breed.lifeSpan) yrs"
    }

    private func fact(
        label: String,
        value: String,
        systemImage: String
    ) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundColor(AppTheme.Colors.primary)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                Text(value.isEmpty ? "—" : value)
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(2)
            }

            Spacer(minLength: 0)
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
    }

    @ViewBuilder
    private func textSection(
        title: String,
        systemImage: String,
        text: String
    ) -> some View {
        if !text.isEmpty {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SectionHeader(title: title, systemImage: systemImage)
                Text(text)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

#Preview("With image") {
    NavigationStack {
        CatDetailView(breed: .preview)
    }
}

#Preview("No image") {
    NavigationStack {
        CatDetailView(breed: .previewWithoutImage)
    }
}

private extension CatBreed {
    static let preview = CatBreed(
        id: "1",
        name: "Abyssinian",
        description: "The Abyssinian is easy to care for, and a joy to have in your home. They're affectionate cats and love both people and other animals.",
        origin: "Egypt",
        temperament: "Active, Energetic, Independent, Intelligent, Gentle",
        lifeSpan: "14 - 15",
        image: BreedImage(
            id: "0XYvRd7oD",
            url: URL(string: "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg")!
        )
    )

    static let previewWithoutImage = CatBreed(
        id: "2",
        name: "American Bobtail",
        description: "A rare breed distinguished by deep blue eyes regardless of coat color.",
        origin: "United States",
        temperament: "Affectionate, Friendly",
        lifeSpan: "10 - 12"
    )
}
