# AGENTS.md - RogerVoiceTest

> **Purpose**: This file provides AI coding assistants with essential context about the RogerVoiceTest iOS codebase. It documents the architecture, key patterns, and navigation aids to help agents understand and contribute to the project effectively.

## Project Overview

**RogerVoiceTest** is an iOS demonstration application built for a technical interview at RogerVoice. It showcases a public transportation information system for the Île-de-France region, allowing users to search for places, view transportation lines, and check timetables.

### Key Characteristics
- **Purpose**: Technical demonstration of iOS architecture and development skills
- **Architecture**: Clean Architecture + MVVM + Coordinator pattern
- **UI**: Hybrid UIKit and SwiftUI implementation
- **Principles**: SOLID, protocol-oriented design, dependency injection
- **Language**: Swift 6.0 (language mode 5.9)
- **Platform**: iOS 18.0+

## Quick Navigation

### Primary Entry Points
- **App Launch**: `AppDelegate.swift` → `SceneDelegate.swift`
- **Dependency Injection**: `CleanArchitecture/Common/DependencyInjection/DIContainer.swift`
- **First Screen**: Places search via `PlacesCoordinator`

### Feature Modules
```
RogerVoiceTest/CleanArchitecture/
├── Places/      # Search and favorite places (UIKit)
├── Lines/       # View transportation lines (SwiftUI)
├── Timetable/   # Real-time departures (SwiftUI)
└── Common/      # Shared domain & infrastructure
```

### Swift Packages
```
Package/
├── RogerVoiceFoundation/    # Utilities, extensions, UI components
├── RogerVoiceNetwork/       # HTTP client, API abstractions
└── RogerVoicePersistency/   # UserDefaults persistence layer
```

## Architecture Patterns

### Clean Architecture Layers

**Presentation Layer**:
- **Location**: `View/Controller/`, `View/View/`, `View/ViewModel/`
- **Components**: UIViewControllers, SwiftUI Views, ViewModels, Coordinators
- **Responsibility**: Display data and handle user interaction
- **Dependencies**: Use Cases (via protocols)

**Domain Layer**:
- **Location**: `Domain/Entities/`, `Domain/UseCases/`, `Domain/Repositories/`
- **Components**: Entities (pure models), Use Cases, Repository Protocols
- **Responsibility**: Business logic and rules
- **Dependencies**: None (framework-independent)

**Infrastructure Layer**:
- **Location**: `Infrastructure/Models/`, `Infrastructure/Repositories/`, `Infrastructure/Mappers/`
- **Components**: DTOs, Repositories, Mappers, DataSources
- **Responsibility**: External system integration (API, storage)
- **Dependencies**: Packages (Network, Persistency)

**Dependency Rule**: Outer layers depend on inner layers, never reverse

### MVVM Pattern

```
View (UIKit/SwiftUI) 
  ↓ observes
ViewModel (@Published/@Observable)
  ↓ calls
UseCase (business logic)
  ↓ delegates to
Repository Protocol
  ↓ implemented by
Repository (Infrastructure)
```

**Key Points**:
- ViewModels use `@Published` (UIKit/Combine) or `@Observable` (SwiftUI)
- Views react to ViewModel state changes
- ViewModels delegate business logic to Use Cases
- Use Cases depend on Repository Protocols, not concrete implementations

### Coordinator Pattern

**Navigation Hierarchy**:
```
SceneDelegate 
  → PlacesCoordinator (entry)
    → LinesCoordinator (on place selection)
      → TimetableCoordinator (on line selection)
```

**Key Files**:
- `Navigation/Coordinator/PlacesCoordinator.swift`
- `Navigation/Coordinator/LinesCoordinator.swift`
- `Navigation/Coordinator/TimetableCoordinator.swift`

**Pattern**: Coordinators create view controllers via DIContainer and manage navigation flow

### Dependency Injection

**DIContainer**: `CleanArchitecture/Common/DependencyInjection/DIContainer.swift`

**Factory Methods**:
- `makeXViewModel()`: Creates ViewModels with injected dependencies
- `makeXUseCase()`: Creates Use Cases with repository dependencies
- `makeXRepository()`: Creates Repository implementations
- `makeXCoordinator()`: Creates Coordinators with navigation controllers

**Usage**: All dependencies created through DIContainer, never directly instantiated

## Data Flow

### API Request Flow
```
User Action
  → ViewModel.method()
  → UseCase.execute()
  → Repository.fetch()
  → RemoteDatasource (HTTP)
  → Navitia API
  → JSON Response
  → DTO parsing
  → Mapper (DTO → Entity)
  → Entity returned to UseCase
  → ViewModel updates @Published state
  → View re-renders
```

### Persistence Flow
```
User toggles favorite
  → ViewModel.toggleFavorite()
  → ToggleFavoritePlaceUseCase
  → FavoritePlacesRepository
  → LocalDataSource
  → PersistencyManager
  → UserDefaults (JSON-encoded Set<PlaceEntity>)
```

## Key Concepts

### Entities vs DTOs

**Entities** (Domain Layer):
- Pure Swift models (`PlaceEntity`, `LineEntity`, `DepartureEntity`)
- Used throughout application
- Conform to `Codable`, `Hashable`, `Sendable`
- Location: `CleanArchitecture/Common/Domain/Entities/`

**DTOs** (Infrastructure Layer):
- Mirror API response structure (`PlaceDto`, `LineDto`, `DepartureDto`)
- Used only in Infrastructure layer
- Mapped to Entities via Mappers
- Location: `CleanArchitecture/Common/Infrastructure/Models/`

**Mappers**:
- Convert DTOs ↔ Entities
- Location: `CleanArchitecture/Common/Infrastructure/Mappers/`
- Examples: `PlaceMapper`, `DepartureMapper`

### Protocol-Based Design

**Key Protocols**:
- `XUseCaseProtocol`: Defines use case contracts
- `XRepositoryProtocol`: Abstracts data access
- `XCoordinatorProtocol`: Defines navigation contracts
- `HTTPClientable`: Abstracts HTTP operations
- `Persistable`: Abstracts storage operations

**Benefit**: Easy mocking for tests, dependency inversion principle

### Async/Await Usage

**Network Calls**:
```swift
func fetchPlaces(query: String) async throws -> [PlaceEntity]
```

**ViewModel Usage**:
```swift
Task {
    await viewModel.searchPlaces(query: "chatelet")
}
```

**Error Handling**:
```swift
do {
    let places = try await useCase.fetchPlaces(query: query)
} catch {
    // Handle NetworkError or other errors
}
```

## Package Modules

### RogerVoiceFoundation

**Purpose**: Shared utilities and UI components

**Key Exports**:
- Extensions: `Color+`, `Date+`, `String+`, `View+`, `UILabel+`, etc.
- UI Components: `SearchTextField`, `TableViewCustomDataSource/Delegate`
- Logging: `LogManager` with categories
- Typography: `CustomFont`, `TextStyle`, `DesignSystemFontModifier`

**Location**: `/Package/RogerVoiceFoundation/Sources/RogerVoiceFoundation/`

### RogerVoiceNetwork

**Purpose**: HTTP networking abstraction

**Key Exports**:
- `HTTPClient`: Generic async HTTP client with JSON decoding
- `HTTPClientable`: Protocol for HTTP operations
- API protocols: `APIDomainable`, `APIEndpointable`, `APIPathComponentable`
- `RequestManager`: Builds URLRequests from API components
- Error handling: `NetworkError`, `APIError`

**Location**: `/Package/RogerVoiceNetwork/Sources/RogerVoiceNetwork/`

**Usage Example**:
```swift
let client = HTTPClient()
let request = RequestManager.buildRequest(
    domain: NavitiaDomain.navigatia,
    endpoint: NavitiaEndpoint.places,
    pathComponents: [.region("fr-idf")]
)
let response: EmbeddedPlacesResponse = try await client.requestObject(request: request)
```

### RogerVoicePersistency

**Purpose**: Generic persistence layer (UserDefaults wrapper)

**Key Exports**:
- `PersistencyManager`: Generic CRUD for `Codable & Hashable` types
- `PersistencyType`: Defines storage keys
- `PersistencyAction`: Read, Write, Delete operations
- Thread-safe operations via concurrent dispatch queue

**Location**: `/Package/RogerVoicePersistency/Sources/RogerVoicePersistency/`

**Usage Example**:
```swift
// Write
try PersistencyManager.persist(
    object: place,
    type: .favoritePlaces,
    action: .write
)

// Read
let favorites: Set<PlaceEntity> = try PersistencyManager.persistedObjects(
    from: .favoritePlaces
)
```

## Navitia API Integration

**Base URL**: `https://api.navitia.io`

**Authentication**: HTTP Basic Auth (API key as username, empty password)

**Endpoints Used**:
1. **Places Search**: `GET /v1/coverage/{region}/places?q={query}`
2. **Departures**: `GET /v1/coverage/{region}/stop_areas/{id}/departures`

**Configuration**:
- API host: `NAVITIA_API_HOST_NAME` in Info.plist
- API key: `ROGERVOICE_API_ACCESS_KEY` in Info.plist
- Default region: "fr-idf" (Île-de-France)

**Integration Location**:
- `Infrastructure/API/NavitiaDomain.swift`
- `Infrastructure/API/NavitiaEndpoint.swift`
- `Infrastructure/API/NavitiaPathComponent.swift`

## UIKit vs SwiftUI

### UIKit Screens
**Places Screen** (`PlacesViewController`, `PlacesCompositionalLayoutViewController`):
- Uses Combine for reactive state management
- Compositional CollectionViewLayout for modern UI
- Alternative TableView implementation available
- Programmatic UI (no Storyboards)

**Pattern**:
```swift
@Published var searchedPlaces: [PlaceEntity] = []

// In ViewController
viewModel.$searchedPlaces
    .sink { [weak self] places in
        self?.updateUI(with: places)
    }
    .store(in: &cancellables)
```

### SwiftUI Screens
**Lines Screen** (`LineView`, `LineHostingController`):
- SwiftUI view embedded in `UIHostingController`
- @Observable macro for state management
- Pushed onto UIKit navigation stack

**Timetable Screen** (`TimeTableView`):
- Pure SwiftUI implementation
- @Observable ViewModel
- Embedded in `UIHostingController` for navigation

**Pattern**:
```swift
@Observable
class LinesViewModel {
    var lines: [LineEntity] = []
}

// View automatically updates when properties change
```

## Common Development Tasks

### Adding a New Feature Module

1. **Create Domain Layer**:
   ```
   Domain/Entities/NewEntity.swift
   Domain/UseCases/NewUseCase.swift
   Domain/Repositories/NewRepositoryProtocol.swift
   ```

2. **Create Infrastructure Layer**:
   ```
   Infrastructure/Models/NewDto.swift
   Infrastructure/Mappers/NewMapper.swift
   Infrastructure/Repositories/NewRepository.swift
   ```

3. **Create Presentation Layer**:
   ```
   View/ViewModel/NewViewModel.swift
   View/Controller/NewViewController.swift  (or View/View/NewView.swift for SwiftUI)
   ```

4. **Create Coordinator**:
   ```
   Navigation/Coordinator/NewCoordinator.swift
   ```

5. **Update DIContainer**:
   - Add factory methods for all new components
   - Wire dependencies

### Adding a New API Endpoint

1. Add case to `NavitiaEndpoint` enum
2. Define response DTOs matching API structure
3. Create mapper: `DTO → Entity`
4. Add repository method using `RemoteDatasource`
5. Create use case calling repository
6. Inject use case into ViewModel
7. Call from View

### Adding Persistent Data

1. Add case to `PersistencyType` enum with UserDefaults key
2. Ensure entity conforms to `Codable & Hashable`
3. Create repository with `LocalDataSource`
4. Use `PersistencyManager` (already generic, no changes needed)

### Testing Strategy

**Current Coverage**:
- Comprehensive: `RogerVoicePersistency` package
- Minimal: Other areas (opportunity for expansion)

**Testing Pattern**:
```swift
class FetchPlaceUseCaseTests: XCTestCase {
    var sut: FetchPlaceUseCase!
    var mockRepository: MockPlaceRepository!
    
    override func setUp() {
        mockRepository = MockPlaceRepository()
        sut = FetchPlaceUseCase(repository: mockRepository, config: mockConfig)
    }
    
    func testFetchPlaces_ReturnsEntities() async throws {
        // Arrange
        mockRepository.mockPlaces = [...]
        
        // Act
        let result = try await sut.fetchPlaces(query: "test")
        
        // Assert
        XCTAssertEqual(result.count, 1)
    }
}
```

## Design System

### Typography
**Fonts**: Poppins family (Regular, Medium, Bold)

**UIKit**: `UIKitTypography` class
**SwiftUI**: `SwiftUITypography` class with `DesignSystemFontModifier`

**Location**: `RogerVoiceTest/Common/Text/`

### Colors
**Semantic Colors** (in `Colors.xcassets`):
- `AppBackground`, `AppBlack`, `AppGreen`, `AppGrey`, `AppWhite`

**Access**:
- UIKit: `UIColor(named: "AppGreen")`
- SwiftUI: `Color("AppGreen")`

### Icons
**Transportation Icons** (in `Assets.xcassets`):
- `bus`, `metro`, `train`

**Usage**: Display based on `LineCommercialModeEntity.name`

## Configuration & Environment

### Build Settings
- Xcode 16+
- Swift 6.0 (language mode 5.9)
- iOS 18.0+ deployment target

### Required Configuration
**Info.plist Keys**:
- `NAVITIA_API_HOST_NAME`: API endpoint
- `ROGERVOICE_API_ACCESS_KEY`: Auth token
- `UIAppFonts`: Poppins font files
- `UIApplicationSceneManifest`: Scene configuration

**Environment**: Currently single configuration (Debug/Release distinction not documented)

## Debugging & Logging

### LogManager Usage
```swift
#if DEBUG
LogManager.log("Message", type: .debug, category: .network)
#endif
```

**Log Categories**:
- `.network`: API requests/responses
- `.persistency`: Storage operations
- `.ui`: UI events
- `.error`: Error conditions

**Production**: Only error-level logs, no sensitive data

## Error Handling

### Network Errors
```swift
enum NetworkError: Error {
    case emptyURL
    case badResponse
    case api(statusCode: Int, errors: [String])
}
```

### Persistence Errors
```swift
enum PersistencyError: Error {
    case encode, decode
    case alreadyPersisted, notPersisted
    case notManaged
}
```

### Pattern
- Use Cases throw errors
- ViewModels catch and update error state
- Views display error messages to users

## Project-Specific Conventions

### Naming Conventions
- **Entities**: `XEntity` (e.g., `PlaceEntity`)
- **DTOs**: `XDto` (e.g., `PlaceDto`)
- **Use Cases**: `VerbNounUseCase` (e.g., `FetchPlaceUseCase`)
- **ViewModels**: `XViewModel` (e.g., `PlacesViewModel`)
- **Coordinators**: `XCoordinator` (e.g., `PlacesCoordinator`)
- **Protocols**: `XProtocol` or `Xable` (e.g., `HTTPClientable`)

### File Organization
- Group by feature module, then by layer
- Separate files for protocols and implementations
- Extensions in dedicated files with `+Extension` suffix

### Code Style
- Protocol-oriented over inheritance
- Immutable by default (`let` over `var`)
- Async/await over callbacks
- Guard statements for early returns
- No force unwrapping (use optional binding or guards)

## Known Limitations

1. **Test Coverage**: Limited to persistency package
2. **Error UI**: Basic error handling, no comprehensive error messaging
3. **Localization**: English only
4. **Accessibility**: Not comprehensively documented
5. **Caching**: No API response caching
6. **Offline Support**: No offline mode

## Additional Resources

### Detailed Documentation
Located in `.agents/summary/`:
- `index.md`: Knowledge base index and navigation guide
- `architecture.md`: Detailed architectural documentation
- `components.md`: Component catalog
- `interfaces.md`: API and protocol documentation
- `data_models.md`: Entity and DTO details
- `workflows.md`: User and development workflows
- `dependencies.md`: Dependency information
- `review_notes.md`: Documentation review and gaps

### Repository README
`README.md` in root provides project overview and setup instructions

## Custom Instructions

<!-- This section is maintained by developers and agents during day-to-day work.
     It is NOT auto-generated by codebase-summary and MUST be preserved during refreshes.
     Add project-specific conventions, gotchas, and workflow requirements here. -->

