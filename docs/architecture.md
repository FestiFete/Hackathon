# Architecture Overview

This document provides a comprehensive overview of the RogerVoice iOS application architecture.

## Table of Contents

- [Architecture Principles](#architecture-principles)
- [Clean Architecture Layers](#clean-architecture-layers)
- [Design Patterns](#design-patterns)
- [Dependency Injection](#dependency-injection)
- [Data Flow](#data-flow)
- [Module Organization](#module-organization)
- [Architecture Diagrams](#architecture-diagrams)

## Architecture Principles

The application is built on these core principles:

### 1. Clean Architecture

Based on Robert C. Martin's Clean Architecture, the app separates concerns into three main layers:

- **Domain Layer**: Business logic and rules (independent of frameworks)
- **Infrastructure Layer**: External dependencies and implementations
- **Presentation Layer**: UI and user interaction

### 2. SOLID Principles

- **Single Responsibility**: Each class has one reason to change
- **Open/Closed**: Open for extension, closed for modification
- **Liskov Substitution**: Interfaces can be replaced by implementations
- **Interface Segregation**: Small, focused protocols
- **Dependency Inversion**: Depend on abstractions, not concretions

### 3. Separation of Concerns

Each layer has distinct responsibilities and doesn't know about implementation details of other layers.

### 4. Testability

Business logic is isolated and testable without UI or external dependencies.

## Clean Architecture Layers

```
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ ViewControllers│  │  SwiftUI Views│  │  ViewModels   │  │
│  │   (UIKit)     │  │               │  │    (MVVM)     │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│            ▲                ▲                ▲           │
│            └────────────────┴────────────────┘           │
│                   Coordinators (Navigation)              │
└─────────────────────────────────────────────────────────┘
                            ▲
                            │ Uses
                            ▼
┌─────────────────────────────────────────────────────────┐
│                     Domain Layer                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Entities    │  │  Use Cases   │  │  Repository  │  │
│  │ (Pure Models) │  │ (Business    │  │  Protocols   │  │
│  │               │  │  Logic)      │  │              │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                            ▲
                            │ Implements
                            ▼
┌─────────────────────────────────────────────────────────┐
│                  Infrastructure Layer                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │     DTOs      │  │   Mappers    │  │ Repositories │  │
│  │ (API Models)  │  │ (DTO→Entity) │  │(Implementations)│
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│  ┌──────────────┐  ┌──────────────┐                    │
│  │  Data Sources │  │  API Clients │                    │
│  │ (Remote/Local)│  │  (Network)   │                    │
│  └──────────────┘  └──────────────┘                    │
└─────────────────────────────────────────────────────────┘
```

### Domain Layer

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Domain/`

**Responsibilities**:
- Define business entities (pure Swift models)
- Define business rules (Use Cases)
- Define interfaces for data access (Repository Protocols)

**Components**:

#### Entities (`Domain/Entities/`)
Pure Swift structs representing business concepts:
- `PlaceEntity`: Transportation place/station
- `LineEntity`: Transportation line
- `DepartureEntity`: Departure information
- `RouteEntity`: Route information

```swift
// Example: PlaceEntity.swift
public struct PlaceEntity: Codable, Hashable {
    public let id: String
    public let name: String
    public let stopArea: StopAreaEntity?
}
```

#### Use Cases (`Domain/UseCases/`)
Encapsulate business logic for specific operations:
- `FetchPlaceUseCase`: Search for places
- `FetchDeparturesUseCase`: Get departure times
- `ToggleFavoritePlaceUseCase`: Add/remove favorites
- `GetFavoritePlacesUseCase`: Retrieve saved favorites

```swift
// Example: FetchPlaceUseCase.swift
public struct FetchPlaceUseCase: FetchPlaceUseCaseProtocol {
    let repository: PlaceRepositoryProtocol
    var configuration: AppConfigurationProtocol
    
    public func fetchPlaces(query: String) async throws -> [PlaceEntity] {
        try await repository.fetchPlaces(
            region: configuration.defaultRegion,
            query: query
        )
    }
}
```

#### Repository Protocols (`Domain/Repositories/`)
Define interfaces for data access:
- `PlaceRepositoryProtocol`
- `FavoritePlacesRepositoryProtocol`

### Infrastructure Layer

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Infrastructure/`

**Responsibilities**:
- Implement repository protocols
- Handle API communication
- Convert DTOs to Entities (Mappers)
- Manage data sources (remote/local)

**Components**:

#### DTOs (`Infrastructure/Models/`)
Data Transfer Objects matching API responses:
- `PlaceDto`: API place response
- `DepartureDto`: API departure response
- `EmbeddedPlacesResponse`: Wrapper for API arrays

#### Mappers (`Infrastructure/Mappers/`)
Convert DTOs to Domain Entities:
- `PlaceMapper`: DTO → PlaceEntity
- `DepartureMapper`: DTO → DepartureEntity

```swift
// Example: PlaceMapper.swift
struct PlaceMapper {
    static func toEntity(from dto: PlaceDto) -> PlaceEntity {
        PlaceEntity(
            id: dto.id,
            name: dto.name,
            stopArea: dto.stopArea.map { StopAreaMapper.toEntity(from: $0) }
        )
    }
}
```

#### Repositories (`Infrastructure/Repositories/`)
Implement domain repository protocols:
- `PlaceRepository`
- `FavoritePlacesRepository`

#### Data Sources (`Infrastructure/DataSource/`)
Abstract data access:
- `RemoteDatasource`: API calls
- `LocalDataSource`: UserDefaults persistence

### Presentation Layer

**Location**: `RogerVoiceTest/CleanArchitecture/{Places,Lines,Timetable}/View/`

**Responsibilities**:
- Display UI
- Handle user interaction
- Manage navigation
- React to view model changes

**Components**:

#### ViewModels
MVVM pattern for presentation logic:
- `PlacesViewModel`: Places screen logic
- `LinesViewModel`: Lines screen logic
- `TimetableViewModel`: Timetable screen logic

#### View Controllers (UIKit)
- `PlacesCompositionalLayoutViewController`: Places screen with compositional layout
- `PlacesViewController`: Alternate table view implementation

#### SwiftUI Views
- `LineView`: Lines display
- `TimetableView`: Timetable display

#### Coordinators
Manage navigation flow:
- `PlacesCoordinator`: Places navigation
- `LinesCoordinator`: Lines navigation
- `TimetableCoordinator`: Timetable navigation

## Design Patterns

### 1. MVVM (Model-View-ViewModel)

**Purpose**: Separate presentation logic from UI

**Implementation**:
- **Model**: Domain Entities
- **View**: UIKit ViewControllers or SwiftUI Views
- **ViewModel**: Presentation logic, exposes Publishers/Observable

```swift
// ViewModel exposes data through Publishers (Combine)
@MainActor
public class PlacesViewModel: PlacesViewModelProtocol {
    @Published internal var places: [PlaceEntity] = []
    @Published internal var error: Error?
    @Published internal var isActivityIndicatorOn: Bool = false
    
    public var placesPublisher: Published<[PlaceEntity]>.Publisher { $places }
    // ...
}

// View binds to ViewModel
extension PlacesCompositionalLayoutViewController {
    private func bindPlacesSubject() {
        viewModel.placesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] places in
                self?.updateUI(with: places)
            }
            .store(in: &cancellables)
    }
}
```

### 2. Coordinator Pattern

**Purpose**: Decouple navigation logic from view controllers

**Implementation**:
Each feature has a coordinator managing its navigation flow.

```swift
@MainActor
public class PlacesCoordinator: PlacesCoordinatorProtocol {
    var navigationController: UINavigationController?
    private let container: DIContainer
    
    public func start() {
        let vc = container.makePlacesViewController(coordinator: self)
        navigationController?.pushViewController(vc, animated: true)
    }
    
    public func showLines(for place: PlaceEntity) {
        let coordinator = container.makeLinesCoordinator(
            navigationController: navigationController
        )
        coordinator.showLines(for: place)
    }
}
```

### 3. Repository Pattern

**Purpose**: Abstract data access layer

**Implementation**:
- Domain defines protocol (interface)
- Infrastructure implements concrete repository
- Use Cases depend on protocol, not implementation

```swift
// Domain Protocol
public protocol PlaceRepositoryProtocol {
    func fetchPlaces(region: String, query: String) async throws -> [PlaceEntity]
}

// Infrastructure Implementation
public struct PlaceRepository: PlaceRepositoryProtocol {
    let remoteDatasource: RemoteDatasourceProtocol
    
    public func fetchPlaces(region: String, query: String) async throws -> [PlaceEntity] {
        let dtos = try await remoteDatasource.fetchPlaces(region: region, query: query)
        return dtos.map { PlaceMapper.toEntity(from: $0) }
    }
}
```

### 4. Dependency Injection

**Purpose**: Invert dependencies, improve testability

**Implementation**: Custom DI Container

```swift
public protocol DIContainer {
    func makePlacesViewModel() -> PlacesViewModelProtocol
    func makePlaceRepository() -> PlaceRepositoryProtocol
    // ...
}

public class DefaultDIContainer: DIContainer {
    public func makePlacesViewModel() -> PlacesViewModelProtocol {
        PlacesViewModel(
            fetchPlaceUseCase: makeFetchPlaceUseCase(),
            // ... inject all dependencies
        )
    }
}
```

## Dependency Injection

### DI Container

**Location**: `RogerVoiceTest/CleanArchitecture/Common/DependencyInjection/DIContainer.swift`

The `DIContainer` protocol defines factory methods for all dependencies. The `DefaultDIContainer` class provides concrete implementations.

**Benefits**:
- Centralized dependency creation
- Easy to swap implementations for testing
- Clear dependency graph
- No global singletons

**Usage**:
```swift
// In SceneDelegate
private let container: DIContainer = DefaultDIContainer()

func scene(_ scene: UIScene, willConnectTo session: UISceneSession, 
           options connectionOptions: UIScene.ConnectionOptions) {
    let navigationController = UINavigationController()
    let coordinator = container.makePlacesCoordinator(
        navigationController: navigationController
    )
    coordinator.start()
    // ...
}
```

## Data Flow

### Read Flow (API → UI)

```
User Action (Search)
        ↓
ViewController/SwiftUI View
        ↓
ViewModel (async call)
        ↓
UseCase (business logic)
        ↓
Repository Protocol
        ↓
Repository Implementation
        ↓
Data Source (Remote)
        ↓
HTTP Client (Network)
        ↓
API Response (DTO)
        ↓
Mapper (DTO → Entity)
        ↓
Repository returns [Entity]
        ↓
UseCase returns [Entity]
        ↓
ViewModel updates @Published property
        ↓
View observes change (Combine/Observable)
        ↓
UI Updates
```

### Write Flow (Local Persistence)

```
User Action (Toggle Favorite)
        ↓
ViewController
        ↓
ViewModel
        ↓
UseCase (Toggle Favorite)
        ↓
Repository (Favorite Places)
        ↓
Local Data Source
        ↓
PersistencyManager (UserDefaults)
        ↓
Encode Entity to Data
        ↓
Store in UserDefaults
        ↓
Return updated Set<Entity>
        ↓
ViewModel updates @Published
        ↓
UI refreshes
```

## Module Organization

### Feature Modules

Each feature is organized in a vertical slice:

```
Places/
├── Domain/
│   ├── Repositories/
│   │   └── FavoritePlacesRepositoryProtocol.swift
│   └── UseCases/
│       ├── FetchPlaceUseCase.swift
│       ├── GetFavoritePlacesUseCase.swift
│       └── ToggleFavoritePlaceUseCase.swift
├── Infrastructure/
│   └── Repositories/
│       └── FavoritePlacesRepository.swift
└── View/
    ├── Controller/
    │   └── PlacesCompositionalLayoutViewController.swift
    ├── ViewModel/
    │   └── PlacesViewModel.swift
    └── SubViews/
        └── SearchCollectionViewCell.swift
```

### Shared Modules

Common code is shared across features:

```
Common/
├── Domain/
│   ├── Entities/          # Shared entities
│   └── Repositories/      # Common repository protocols
├── Infrastructure/
│   ├── API/               # API configuration
│   ├── DataSource/        # Data source abstractions
│   ├── Models/            # DTOs
│   └── Mappers/           # DTO → Entity mappers
└── DependencyInjection/   # DI Container
```

### Swift Packages

Reusable functionality is extracted into local packages:

**RogerVoiceNetwork**: Network layer
- HTTP client
- Request management
- Network configuration
- Error handling

**RogerVoicePersistency**: Persistence layer
- Generic UserDefaults manager
- Persistency protocols
- Error definitions

**RogerVoiceFoundation**: Foundation utilities
- Logging
- Type aliases
- UI components (SearchTextField)
- Design system (Typography)

## Architecture Diagrams

### Component Interaction

```mermaid
graph TD
    A[SceneDelegate] -->|creates| B[DIContainer]
    B -->|creates| C[PlacesCoordinator]
    C -->|creates| D[PlacesViewController]
    D -->|owns| E[PlacesViewModel]
    E -->|uses| F[FetchPlaceUseCase]
    F -->|uses| G[PlaceRepository]
    G -->|uses| H[RemoteDataSource]
    H -->|uses| I[HTTPClient]
```

### Navigation Flow

```mermaid
graph LR
    A[Places Screen] -->|Select Place| B[Lines Screen]
    B -->|Select Line| C[Timetable Screen]
    A -->|Managed by| D[PlacesCoordinator]
    B -->|Managed by| E[LinesCoordinator]
    C -->|Managed by| F[TimetableCoordinator]
```

## Best Practices

### 1. Layer Independence

- Domain layer has no dependencies on other layers
- Infrastructure depends on Domain protocols
- Presentation depends on Domain entities and Use Cases

### 2. Unidirectional Data Flow

- Data flows from outer layers (UI) to inner layers (Domain)
- Inner layers return data through callbacks/async

### 3. Protocol-Oriented Design

- Use protocols for abstractions
- Implement concrete types in appropriate layers
- Inject dependencies through protocols

### 4. Async/Await

- Use Swift's modern concurrency
- Avoid completion handlers
- Mark appropriate functions with `async`

### 5. Reactive Updates

- Use `@Published` (Combine) for UIKit
- Use `@Observable` for SwiftUI
- Avoid manual UI updates

## Testing Strategy

### Unit Tests

- **Domain Layer**: Test Use Cases with mock repositories
- **Infrastructure Layer**: Test Mappers, Repositories with mock data sources
- **Presentation Layer**: Test ViewModels with mock Use Cases

### Integration Tests

- Test data flow from API to UI
- Test persistence operations
- Test navigation flow

## Conclusion

This architecture provides:

✅ **Maintainability**: Clear separation of concerns
✅ **Testability**: Easily mock dependencies
✅ **Scalability**: Add new features without affecting existing code
✅ **Flexibility**: Swap implementations easily
✅ **Readability**: Consistent structure across features

For more details on specific components, see:
- [Modules Documentation](modules.md)
- [Data Model](data-model.md)
- [API Documentation](api.md)
