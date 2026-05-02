import SwiftUI

struct ConfirmationView: View {
    let catName: String
    let onDone: () -> Void
    let onAddAnother: () -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(AppTheme.Colors.success)

            VStack(spacing: AppTheme.Spacing.sm) {
                Text("\(catName) saved")
                    .font(AppTheme.Fonts.title)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("They'll be here when you come back.")
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            VStack(spacing: AppTheme.Spacing.md) {
                AppButton(title: "Done", style: .primary, action: onDone)
                AppButton(title: "Add another cat", style: .secondary, action: onAddAnother)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(AppTheme.Spacing.lg)
    }
}
