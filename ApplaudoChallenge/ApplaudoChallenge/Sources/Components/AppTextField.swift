import SwiftUI

struct AppTextField: View {

    let label: String
    var placeholder: String = ""
    @Binding var text: String
    var errorMessage: String?
    var keyboardType: UIKeyboardType = .default
    var icon: String?
    var axis: Axis = .horizontal
    var lineLimit: ClosedRange<Int>?

    private var hasError: Bool { errorMessage != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(label)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(AppTheme.Colors.textSecondary)

            HStack(alignment: axis == .vertical ? .top : .center, spacing: AppTheme.Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .foregroundColor(hasError ? AppTheme.Colors.error : AppTheme.Colors.textSecondary)
                        .frame(width: 20)
                }

                inputField
            }
            .padding(AppTheme.Spacing.md)
            .background(AppTheme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                    .stroke(hasError ? AppTheme.Colors.error : AppTheme.Colors.border, lineWidth: 1)
            )

            if let errorMessage {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.caption)
                    Text(errorMessage)
                        .font(AppTheme.Fonts.caption)
                }
                .foregroundColor(AppTheme.Colors.error)
            }
        }
    }

    @ViewBuilder
    private var inputField: some View {
        let field = TextField(placeholder, text: $text, axis: axis)
            .keyboardType(keyboardType)
            .font(AppTheme.Fonts.body)
            .foregroundColor(AppTheme.Colors.textPrimary)

        if let lineLimit {
            field
                .lineLimit(lineLimit)
        } else {
            field
        }
    }
}

// MARK: - Preview

#Preview("App Text Fields") {
    VStack(spacing: AppTheme.Spacing.lg) {
        AppTextField(
            label: "Breed Name",
            placeholder: "Enter breed name",
            text: .constant("Persian"),
            icon: "cat"
        )

        AppTextField(
            label: "Email",
            placeholder: "Enter email",
            text: .constant(""),
            errorMessage: "Please enter a valid email",
            keyboardType: .emailAddress,
            icon: "envelope"
        )
    }
    .padding(AppTheme.Spacing.lg)
}
