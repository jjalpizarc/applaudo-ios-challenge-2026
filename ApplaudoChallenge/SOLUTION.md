# Solution

## Architecture

### MVVM with a feature-folder layout
```
Sources/
├── Models/SavedCat.swift           # locally-persisted entity
├── Storage/                        # SavedCatStoreType + UserDefaults impl
├── Extensions/Publisher+FirstValue # Combine → async bridge, shared by both VMs
└── Features/
    ├── CatBreeds/                  # Stories 1 + 2 (list + detail)
    ├── AddCat/                     # Stories 3 + 5 (multi-step form + validation)
    └── MyCats/                     # locally saved cats list
```
Each feature has its own factory

### Combine at the boundary, async/await inside the ViewModels
### JSON decoding off the main thread
### Implemented pagination for the cat breeds from the beginning
### Added Cat with validations
### Updated the tabs a little bit to make more sense

## Trade-offs and assumptions

- **API key is hardcoded** in `NetworkingTargetType.swift` from the instructions. The live key currently in the file should be rotated and moved to an xcconfig before sharing publicly.
- **Persistence is UserDefaults + JSON** for something small like this is fine
- **Two breed fetches** — `CatsListVM`(with pagination) and `AddCatVM`(without pagination) each load the catalog independently. Each VM has its own copy. A shared Breeds Manager/Repository would do one fetch and feed both.
- **Two `UserDefaultsSavedCatStore` instances** — `AddCatFactory` (for writes) and `MyCatsFactory` (for reads). They wrap the same `UserDefaults.standard` so they see the same data, but constructing two of them is wasteful. A single shared store injected into both factories would be cleaner, I implemented `AddCatFactory` first, and then I saw that I needed a way to show them, so I created `MyCatsFactory` later.
- **No pull-to-refresh** — `.refreshable { viewModel.load() }` would conflict with `load()` flipping state to `.loading`, which unmounts the `ScrollView` mid-pull. Needs a separate `refresh() async`.

## What I would improve given more time

1. **Shared `BreedsManager/Repository`** — injected into both `CatsListVM` and `AddCatVM`. One fetch, in-memory cache, both screens read the same catalog.
2. **Single shared `SavedCatStoreType` instance** injected by both AddCat and MyCats factories — eliminates the duplicate `UserDefaultsSavedCatStore` construction.
3. **API key via xcconfig** — read from `Bundle.main` per-config, never commit the live key, rotate the one currently in tree.
4. **Pull-to-refresh** — separate `refresh() async` on `CatsListViewModel` (no `.loading` flip) wired to `.refreshable`.
5. **UI tests** — one XCUITest covering the full add-a-cat flow (open sheet → fill form → save → see card on My Cats). Best smoke check for the persistence wiring.
6. **Richer error mapping** — split `NetworkError.unknown(underlying:)` into transport-specific cases (no connection, timed out) with user-friendly copy in error states.
