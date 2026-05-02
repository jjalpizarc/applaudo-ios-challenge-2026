import SwiftUI

enum MyCatsFactory {
    @MainActor
    static func makeView() -> some View {
        MyCatsView(viewModel: MyCatsViewModel(store: UserDefaultsSavedCatStore()))
    }
}
