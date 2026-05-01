import NetworkLayer
import SwiftUI

struct CatDetailView: View {

    let breed: CatBreed

    var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Text(breed.name)
                .font(AppTheme.Fonts.title)
                .foregroundColor(AppTheme.Colors.textPrimary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(AppTheme.Spacing.lg)
        .navigationTitle(breed.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
