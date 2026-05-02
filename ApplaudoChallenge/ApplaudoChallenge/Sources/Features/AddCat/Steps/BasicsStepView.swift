import SwiftUI

struct BasicsStepView: View {
    @ObservedObject var viewModel: AddCatViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            SectionHeader(
                title: "Tell us about your cat",
                subtitle: "Basic facts come first.",
                systemImage: "info.circle"
            )

            AppTextField(
                label: "Name",
                placeholder: "e.g. Whiskers",
                text: $viewModel.name,
                errorMessage: viewModel.showErrors ? viewModel.nameError : nil,
                icon: "cat"
            )

            AppTextField(
                label: "Age (years)",
                placeholder: "e.g. 3",
                text: $viewModel.ageText,
                errorMessage: viewModel.showErrors ? viewModel.ageError : nil,
                keyboardType: .numberPad,
                icon: "calendar"
            )

            Spacer()
        }
    }
}
