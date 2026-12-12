# ZayGamingReborn

A modern iOS video game discovery app built with SwiftUI and Clean Architecture, powered by the [RAWG Video Games Database API](https://rawg.io/apidocs) and local persistence with Realm.

The project is structured as a **modularized multi-package architecture** using Swift Package Manager (SPM), combining local feature packages with versioned remote GitHub packages. Each feature owns its full vertical slice (Presentation, Domain, and Data), while the main app target acts strictly as a lightweight **Composition Root**.

---

## Features

- **Games (`Home`)**: Browse video games fetched from the RAWG API with ratings, release dates, and cached poster images.
- **Game Detail (`Detail`)**: View full game descriptions, genres, publishers, and official websites, and toggle favorite status.
- **Favorites (`Favorite`)**: Save and manage favorite games locally using Realm with swipe-to-delete and direct navigation to game details.
- **About (`About`)**: Standalone developer profile screen with self-contained bundled image assets.

---

## Tech Stack

| Category | Technology |
|---|---|
| **Language & Concurrency** | Swift 6 (`ApproachableConcurrency`) |
| **UI & State Management** | SwiftUI, Observation (`@Observable`, `@MainActor`), Combine |
| **Networking** | [Alamofire](https://github.com/Alamofire/Alamofire) (`5.12.2+`) |
| **Local Persistence** | [RealmSwift](https://github.com/realm/realm-swift) (`20.0.6`) |
| **Image Loading & Caching** | [CachedAsyncImage](https://github.com/lorenzofiamingo/swiftui-cached-async-image) (`2.1.1`) + `URLCache` |
| **Modularization** | Local & Remote Swift Package Manager (`XCLocalSwiftPackageReference` & `XCRemoteSwiftPackageReference`) |
| **Testing** | XCTest (`ZayGamingRebornTests` with protocol-based in-memory mocks) |
| **CI** | GitHub Actions ([ci.yml](.github/workflows/ci.yml) on `xcode-27` running `xcodebuild test` with code coverage) |
| **Target Platform** | iOS 27.0+ |

---

## Modularization Architecture

`ZayGamingReborn` implements **Full-Stack Feature Modularization** (vertical slices) across local and remote Swift packages:

- **Remote Shared Foundation (GitHub SPM)**:
  - **`Core`** ([ZayGamingReborn-Core-Module](https://github.com/fauzimaulanaid/ZayGamingReborn-Core-Module) `1.0.0+`): Framework-agnostic Clean Architecture protocols (`DataSource`, `LocaleDataSource`, `Repository`, `UseCase`, `Interactor`, `Mapper`), networking (`Endpoint`, `APIConfig`), error types (`APIError`, `DatabaseError`), and Realm/Result extensions.
  - **`CommonUI`** ([ZayGamingReborn-CommonUI-Module](https://github.com/fauzimaulanaid/ZayGamingReborn-CommonUI-Module) `1.0.0+`): Shared presentation model (`GameModel`, `GameModel+Presentation`) and reusable SwiftUI components (`PosterImage`, `GameRow`, `JustifiedText`, `View+TabBar`).
- **Remote Feature Module (GitHub SPM)**:
  - **`Favorite`** ([ZayGamingReborn-Favorite-Module](https://github.com/fauzimaulanaid/ZayGamingReborn-Favorite-Module) `1.0.2+`): Persistence vertical slice (`FavoriteGameEntity`, `FavoriteLocaleDataSource`, `FavoriteRepository`, `FavoriteGameTransformer`, `FavoriteInteractor`, `FavoriteGameViewModel`, `FavoriteGameView`).
- **Local Feature Modules (`Modules/`)**:
  - **`Modules/Home`**: Discovery vertical slice (`GamesResponse`, `HomeRemoteDataSource`, `HomeRepository`, `GamesTransformer`, `HomeInteractor`, `HomeViewModel`, `HomeView`).
  - **`Modules/Detail`**: Detail vertical slice (`GameDetailResponse`, `GameDetailModel`, `GameDetailRemoteDataSource`, `GameDetailRepository`, `GameDetailTransformer`, `DetailInteractor`, `GameDetailViewModel`, `GameDetailView`).
  - **`Modules/About`**: Self-contained SwiftUI screen (`AboutView`) with its own `Assets.xcassets` loaded via `Bundle.module`.

### Dependency Graph

```mermaid
graph TD
    App["App Target: ZayGamingReborn<br/>(Composition Root)"]
    Tests["Test Target: ZayGamingRebornTests<br/>(XCTest Unit Tests)"]

    subgraph LocalFeatures ["Local Feature Modules (Modules/)"]
        Home["Modules/Home"]
        Detail["Modules/Detail"]
        About["Modules/About"]
    end

    subgraph RemoteFeatures ["Remote Feature Module (GitHub SPM)"]
        Favorite["Favorite<br/>(v1.0.2+)"]
    end

    subgraph RemoteShared ["Remote Shared Foundation (GitHub SPM)"]
        CommonUI["CommonUI<br/>(v1.0.0+)"]
        Core["Core<br/>(v1.0.0+)"]
    end

    subgraph External ["Third-Party Dependencies"]
        Alamofire["Alamofire 5.12.2+"]
        RealmSwift["RealmSwift 20.0.6"]
        CachedAsyncImage["CachedAsyncImage 2.1.1"]
    end

    Tests --> App
    Tests --> Home
    Tests --> Detail
    Tests --> Favorite
    Tests --> CommonUI
    Tests --> Core
    Tests --> Alamofire

    App --> Home
    App --> Detail
    App --> Favorite
    App --> About
    App --> CommonUI
    App --> Core
    App --> RealmSwift
    App --> Alamofire
    App --> CachedAsyncImage

    Home --> CommonUI
    Home --> Core
    Home --> Alamofire

    Detail --> CommonUI
    Detail --> Core
    Detail --> Alamofire

    Favorite --> CommonUI
    Favorite --> Core
    Favorite --> RealmSwift

    CommonUI --> CachedAsyncImage
    Core --> RealmSwift
```

Notice that **no feature module depends on another feature module**—peer features (`Home`, `Detail`, `Favorite`, `About`) are completely isolated from one another.

---

## How Modules Are Wired Together

### 1. Composition Root (`Injection.swift`)
`ZayGamingReborn/Core/DI/Injection.swift` is the single place that knows how to assemble concrete dependencies across modules:
- Constructs `HomeViewModel`, `FavoriteGameViewModel`, and `GameDetailViewModel` with their respective data sources, mappers, repositories, and interactors.
- **Dependency Inversion between `Detail` and `Favorite`**: `Detail` needs to read and toggle favorite status without importing `Favorite` or `RealmSwift`. To achieve this, `Detail` defines its own `GameFavoriteRepository` protocol, and `Injection.swift` bridges `Favorite.FavoriteRepositoryProtocol` to it via a private `FavoriteRepositoryAdapter`.

### 2. Decoupled Navigation via View Factory (`ContentView.swift`)
Instead of importing peer feature views or using heavyweight router singletons, `HomeView` and `FavoriteGameView` accept generic `@ViewBuilder` destination closures:
- `HomeView` takes `makeDetailView: (GameModel) -> DetailContent` and `makeFavoriteView: () -> FavoriteContent`.
- `FavoriteGameView` takes `makeDetailView: (GameModel) -> DetailContent`.
- `ZayGamingReborn/App/ContentView.swift` supplies those closures using `Injection`, keeping navigation decoupled while preserving type safety and standalone SwiftUI Previews inside each module.

### 3. Local & Remote Package Integration
- `Modules/Home`, `Modules/Detail`, and `Modules/About` are linked as local Swift packages (`XCLocalSwiftPackageReference`).
- `Core` (`1.0.0+`), `CommonUI` (`1.0.0+`), and `Favorite` (`1.0.2+`) are linked as versioned remote Swift packages (`XCRemoteSwiftPackageReference`) resolved via `Package.resolved`.

---

## Project Structure

```text
ZayGamingReborn/
├── .github/workflows/
│   └── ci.yml                          # GitHub Actions PR & main push build + test check
├── Config/                             # Build configuration (Secrets.xcconfig)
├── Modules/                            # Local feature modules
│   ├── About/                          # AboutView + bundled Assets.xcassets
│   ├── Home/                           # Games API + HomeViewModel + HomeView
│   └── Detail/                         # Game detail API + GameDetailViewModel + GameDetailView
├── ZayGamingReborn/
│   ├── App/
│   │   ├── ZayGamingRebornApp.swift    # App entry point & URLCache configuration
│   │   └── ContentView.swift           # TabView & View Factory navigation coordinator
│   ├── Core/DI/
│   │   └── Injection.swift             # Composition Root & FavoriteRepositoryAdapter
│   └── Assets.xcassets/                # AppIcon & AccentColor
├── ZayGamingRebornTests/               # Unit tests (Transformers, Repositories, Interactors, ViewModels)
│   ├── HomeBusinessLogicTests.swift
│   ├── DetailBusinessLogicTests.swift
│   └── FavoriteBusinessLogicTests.swift
└── ZayGamingReborn.xcodeproj/
    └── xcshareddata/xcschemes/
        └── ZayGamingReborn.xcscheme    # Shared scheme including ZayGamingRebornTests
```

---

## Getting Started

### 1. Configure API Key
The app reads `RAWGAPIKey` from `Info.plist` (via `Config/Secrets.xcconfig`, which is gitignored). Create `Config/Secrets.xcconfig` with your [RAWG API key](https://rawg.io/apidocs):

```xcconfig
RAWGAPIKey = your_rawg_api_key_here
```

### 2. Build & Run Tests
Open `ZayGamingReborn.xcodeproj` in Xcode 27+ and run or test (`Cmd+U`) on an iOS Simulator, or run from the command line:

```bash
# Build
xcodebuild build \
  -project ZayGamingReborn.xcodeproj \
  -scheme ZayGamingReborn \
  -configuration Debug \
  -destination "generic/platform=iOS Simulator"

# Run Unit Tests
xcodebuild test \
  -project ZayGamingReborn.xcodeproj \
  -scheme ZayGamingReborn \
  -configuration Debug \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro" \
  -enableCodeCoverage YES
```

### 3. Build Individual Local Modules
Each local iOS module can also be compiled independently using its simulator target triple:

```bash
swift build \
  --package-path Modules/Home \
  --triple arm64-apple-ios27.0-simulator
```
