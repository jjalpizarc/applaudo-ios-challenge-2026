import NetworkLayer
import SwiftUI

enum AddCatFactory {
    @MainActor
    static func makeView(
        service: CatBreedsServiceType = CatBreedsService()
    ) -> some View {
        AddCatView(
            viewModel: AddCatViewModel(
                store: UserDefaultsSavedCatStore(),
                breedsService: service
            )
        )
    }
}
