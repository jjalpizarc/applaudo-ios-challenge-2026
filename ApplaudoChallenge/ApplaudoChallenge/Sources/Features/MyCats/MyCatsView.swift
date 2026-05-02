import SwiftUI

struct MyCatsView: View {
    @StateObject private var viewModel: MyCatsViewModel
    @State private var isAddingCat = false

    init(viewModel: @autoclosure @escaping () -> MyCatsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        content
            .navigationTitle("My Cats")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAddingCat = true
                    } label: {
                        Image(systemName: "plus")
                            .accessibilityLabel("Add cat")
                    }
                }
            }
            .sheet(isPresented: $isAddingCat, onDismiss: viewModel.reload) {
                NavigationStack {
                    AddCatFactory.makeView()
                }
            }
            .alert(
                "Delete \(viewModel.pendingDeletion?.name ?? "cat")?",
                isPresented: deleteAlertBinding,
                presenting: viewModel.pendingDeletion,
                actions: { _ in
                    Button("Delete", role: .destructive, action: viewModel.confirmDelete)
                    Button("Cancel", role: .cancel, action: viewModel.cancelDelete)
                },
                message: { cat in
                    Text("\(cat.name) will be permanently removed from your saved cats.")
                }
            )
            .alert(
                "Couldn't delete",
                isPresented: deleteErrorAlertBinding,
                presenting: viewModel.deleteError
            ) { _ in
                Button("OK", role: .cancel) {}
            } message: { message in
                Text(message)
            }
            .onAppear { viewModel.reload() }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.cats.isEmpty {
            EmptyStateView(
                systemImage: "cat",
                title: "No cats yet",
                message: "Tap + to add your first cat.",
                buttonTitle: "Add a cat",
                action: { isAddingCat = true }
            )
        } else {
            catList
        }
    }

    private var catList: some View {
        List {
            ForEach(viewModel.cats) { cat in
                SavedCatRow(cat: cat)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(
                        EdgeInsets(
                            top: AppTheme.Spacing.xs,
                            leading: AppTheme.Spacing.md,
                            bottom: AppTheme.Spacing.xs,
                            trailing: AppTheme.Spacing.md
                        )
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            viewModel.requestDelete(cat)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(AppTheme.Colors.error)
                    }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.pendingDeletion != nil },
            set: { presented in if !presented { viewModel.cancelDelete() } }
        )
    }

    private var deleteErrorAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.deleteError != nil },
            set: { presented in if !presented { viewModel.dismissDeleteError() } }
        )
    }
}
