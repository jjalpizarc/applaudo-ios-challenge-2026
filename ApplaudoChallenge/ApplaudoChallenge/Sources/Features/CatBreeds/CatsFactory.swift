import NetworkLayer
import SwiftUI

enum CatsFactory {
    @MainActor
    static func makeListView(
        service: CatBreedsServiceType = CatBreedsService()
    ) -> some View {
        CatsListView(viewModel: CatsListViewModel(service: service))
    }
}
