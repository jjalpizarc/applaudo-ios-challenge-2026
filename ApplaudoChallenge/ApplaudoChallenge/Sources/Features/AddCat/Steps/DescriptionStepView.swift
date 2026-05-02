import SwiftUI

struct DescriptionStepView: View {
    @ObservedObject var viewModel: AddCatViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            SectionHeader(
                title: "Add a short description",
                subtitle: "What makes them unique?",
                systemImage: "doc.text"
            )

            AppTextField(
                label: "Description",
                placeholder: "Loves naps",
                text: $viewModel.notes,
                errorMessage: viewModel.showErrors ? viewModel.descriptionError : nil,
                axis: .vertical,
                lineLimit: 3...6
            )

            if let saveError = viewModel.saveError {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.caption)
                    Text(saveError)
                        .font(AppTheme.Fonts.caption)
                }
                .foregroundColor(AppTheme.Colors.error)
            }

            Spacer()
        }
    }
}
