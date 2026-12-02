# ZayGamingReborn

A modern iOS video game discovery app built with SwiftUI and Clean Architecture, powered by the [RAWG Video Games Database API](https://rawg.io/apidocs) and local persistence with Realm.

The project is structured as a **modularized multi-package architecture** using Swift Package Manager (SPM), where each feature owns its full vertical slice (Presentation, Domain, and Data) and the main app target acts strictly as a lightweight **Composition Root**.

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
| **Modularization** | Local Swift Package Manager (`XCLocalSwiftPackageReference`) |
| **CI** | GitHub Actions (`pull_request.yml` & `main.yml` on `xcode-27`) |
| **Target Platform** | iOS 27.0+ |

---

## Modularization Architecture

`ZayGamingReborn` implements **Full-Stack Feature Modularization** (vertical slices) rather than splitting only the data layer:

- **Shared Foundation**:
  - `Modules/Core`: Framework-agnostic Clean Architecture protocols (`DataSource`, `LocaleDataSource`, `Repository`, `UseCase`, `Interactor`, `Mapper`), networking (`Endpoint`, `APIConfig`), error types (`APIError`, `DatabaseError`), and Realm/Result extensions.
  - `Modules/CommonUI`: Shared presentation model (`GameModel`, `GameModel+Presentation`) and reusable SwiftUI components (`PosterImage`, `GameRow`, `JustifiedText`, `View+TabBar`).
- **Feature Modules**:
  - `Modules/Home`: Discovery vertical slice (`GamesResponse`, `HomeRemoteDataSource`, `HomeRepository`, `GamesTransformer`, `HomeInteractor`, `HomeViewModel`, `HomeView`).
  - `Modules/Detail`: Detail vertical slice (`GameDetailResponse`, `GameDetailModel`, `GameDetailRemoteDataSource`, `GameDetailRepository`, `GameDetailTransformer`, `DetailInteractor`, `GameDetailViewModel`, `GameDetailView`).
  - `Modules/Favorite`: Persistence vertical slice (`FavoriteGameEntity`, `FavoriteLocaleDataSource`, `FavoriteRepository`, `FavoriteGameTransformer`, `FavoriteInteractor`, `FavoriteGameViewModel`, `FavoriteGameView`).
  - `Modules/About`: Self-contained SwiftUI screen (`AboutView`) with its own `Assets.xcassets` loaded via `Bundle.module`.

### Dependency Graph

```mermaid
graph TD
    App["App Target: ZayGamingReborn<br/>(Composition Root)"]

    subgraph Features ["Feature Modules (Presentation + Domain + Data)"]
        Home["Modules/Home"]
        Detail["Modules/Detail"]
        Favorite["Modules/Favorite"]
        About["Modules/About"]
    end

    subgraph Shared ["Shared Foundation"]
        CommonUI["Modules/CommonUI"]
        Core["Modules/Core"]
    end

    subgraph External ["Third-Party Dependencies"]
        Alamofire["Alamofire"]
        RealmSwift["RealmSwift 20.0.6"]
        CachedAsyncImage["CachedAsyncImage 2.1.1"]
    end

    App --> Home
    App --> Detail
    App --> Favorite
    App --> About
    App --> CommonUI
    App --> Core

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

### 3. Local Package Integration
All 6 local packages under `Modules/` are linked to `ZayGamingReborn.xcodeproj` via `XCLocalSwiftPackageReference`, allowing Xcode and `xcodebuild` to resolve local and remote dependencies through Swift Package Manager uniformly.

---

## Project Structure

```text
ZayGamingReborn/
├── .github/workflows/
│   ├── pull_request.yml                # GitHub Actions PR build check
│   └── main.yml                        # GitHub Actions main branch push check
├── Config/                             # Build configuration (Secrets.xcconfig)
├── Modules/
│   ├── Core/                           # Clean Architecture protocols, errors, Endpoint, APIConfig
│   ├── CommonUI/                       # GameModel, GameRow, PosterImage, JustifiedText, View+TabBar
│   ├── About/                          # AboutView + bundled Assets.xcassets
│   ├── Favorite/                       # Realm persistence + FavoriteGameViewModel + FavoriteGameView
│   ├── Home/                           # Games API + HomeViewModel + HomeView
│   └── Detail/                         # Game detail API + GameDetailViewModel + GameDetailView
└── ZayGamingReborn/
    ├── App/
    │   ├── ZayGamingRebornApp.swift    # App entry point & URLCache configuration
    │   └── ContentView.swift           # TabView & View Factory navigation coordinator
    ├── Core/DI/
    │   └── Injection.swift             # Composition Root & FavoriteRepositoryAdapter
    └── Assets.xcassets/                # AppIcon & AccentColor
```

---

## Getting Started

### 1. Configure API Key
The app reads `RAWGAPIKey` from `Info.plist` (via `Config/Secrets.xcconfig`, which is gitignored). Create `Config/Secrets.xcconfig` with your [RAWG API key](https://rawg.io/apidocs):

```xcconfig
RAWGAPIKey = your_rawg_api_key_here
```

### 2. Build the App
Open `ZayGamingReborn.xcodeproj` in Xcode 27+ and run on an iOS Simulator, or build from the command line:

```bash
xcodebuild build \
  -project ZayGamingReborn.xcodeproj \
  -scheme ZayGamingReborn \
  -configuration Debug \
  -destination "generic/platform=iOS Simulator"
```

### 3. Build Individual Modules
Each iOS module can also be compiled independently using its simulator target triple:

```bash
swift build \
  --package-path Modules/Home \
  --triple arm64-apple-ios27.0-simulator
```
