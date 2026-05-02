import SwiftUI

struct AddCatView: View {
    @StateObject private var viewModel: AddCatViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: @autoclosure @escaping () -> AddCatViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            if viewModel.currentStep != .confirmation {
                StepperIndicator(
                    currentStep: viewModel.currentStep.rawValue,
                    totalSteps: Self.editableStepTitles.count,
                    stepTitles: Self.editableStepTitles
                )
                .padding(.top, AppTheme.Spacing.md)
            }

            stepContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if viewModel.currentStep != .confirmation {
                navigationButtons
            }
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.bottom, AppTheme.Spacing.md)
        .navigationTitle("Add Cat")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.currentStep != .confirmation {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .task { await viewModel.loadBreedsIfNeeded() }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch viewModel.currentStep {
        case .basics:
            BasicsStepView(viewModel: viewModel)
        case .breed:
            BreedStepView(viewModel: viewModel)
        case .description:
            DescriptionStepView(viewModel: viewModel)
        case .confirmation:
            ConfirmationView(
                catName: lastSavedDisplayName,
                onDone: { dismiss() },
                onAddAnother: viewModel.reset
            )
        }
    }

    private var navigationButtons: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            if !viewModel.isAtFirstStep {
                AppButton(title: "Back", style: .secondary, action: viewModel.goBack)
            }

            AppButton(
                title: viewModel.isAtFinalEditStep ? "Save" : "Next",
                style: .primary,
                action: viewModel.attemptAdvance
            )
        }
    }

    private var lastSavedDisplayName: String {
        let trimmed = viewModel.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Your cat" : trimmed
    }

    private static let editableStepTitles = ["Basics", "Breed", "Notes"]
}
