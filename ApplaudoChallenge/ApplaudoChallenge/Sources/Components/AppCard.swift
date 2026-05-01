import SwiftUI

struct AppCard: View {

    let title: String
    var subtitle: String = ""
    var imageURL: URL?
    var imageSystemName: String = "photo"
    var showChevron: Bool = true

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            iconView
                .frame(width: 50, height: 50)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(title)
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(2)

                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(AppTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium))
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    @ViewBuilder
    private var iconView: some View {
        if let imageURL {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty, .failure:
                    fallbackIcon
                @unknown default:
                    fallbackIcon
                }
            }
        } else {
            fallbackIcon
        }
    }

    private var fallbackIcon: some View {
        Image(systemName: imageSystemName)
            .font(.title2)
            .foregroundColor(AppTheme.Colors.primary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.Colors.primary.opacity(0.1))
    }
}

// MARK: - Preview

#Preview("App Card") {
    VStack(spacing: AppTheme.Spacing.md) {
        AppCard(
            title: "Persian",
            subtitle: "Calm and affectionate breed",
            imageSystemName: "cat"
        )

        AppCard(
            title: "Siamese",
            subtitle: "Vocal and social breed",
            imageSystemName: "cat.fill"
        )

        AppCard(
            title: "No Arrow",
            subtitle: "Card without chevron",
            imageSystemName: "pawprint.fill",
            showChevron: false
        )

        AppCard(
            title: "Remote Image",
            subtitle: "Loads from URL",
            imageURL: URL(string: "https://cdn2.thecatapi.com/images/0XYvRd7oD.jpg"),
            imageSystemName: "cat"
        )

        AppCard(
            title: "Broken URL",
            subtitle: "Falls back to system image",
            imageURL: URL(string: "https://invalid.example.invalid/missing.jpg"),
            imageSystemName: "cat"
        )
    }
    .padding(AppTheme.Spacing.lg)
}
