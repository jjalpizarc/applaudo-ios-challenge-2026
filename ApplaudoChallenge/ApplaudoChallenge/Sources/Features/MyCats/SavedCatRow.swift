import SwiftUI

struct SavedCatRow: View {
    let cat: SavedCat

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            header

            if !cat.description.isEmpty {
                Text(cat.description)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    private var header: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "cat.fill")
                .font(.title2)
                .foregroundColor(AppTheme.Colors.primary)
                .frame(width: 50, height: 50)
                .background(AppTheme.Colors.primary.opacity(0.1))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(cat.name)
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text(subtitleText)
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Spacer()
        }
    }

    private var subtitleText: String {
        let yearsLabel = cat.age == 1 ? "1 year" : "\(cat.age) years"
        return "\(cat.breedName) · \(yearsLabel)"
    }
}

#Preview {
    VStack(spacing: AppTheme.Spacing.md) {
        SavedCatRow(cat: .preview)
        SavedCatRow(cat: .previewMinimal)
    }
    .padding(AppTheme.Spacing.md)
}

private extension SavedCat {
    static let preview = SavedCat(
        id: UUID(),
        name: "Whiskers",
        breedId: "abys",
        breedName: "Abyssinian",
        age: 3,
        description: "Loves naps in the sun and chasing the laser pointer around the apartment.",
        createdAt: Date()
    )

    static let previewMinimal = SavedCat(
        id: UUID(),
        name: "Mittens",
        breedId: "aege",
        breedName: "Aegean",
        age: 1,
        description: "",
        createdAt: Date()
    )
}
