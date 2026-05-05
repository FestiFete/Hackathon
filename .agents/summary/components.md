# Components Documentation

## Feature Modules

The application is organized into three main feature modules following Clean Architecture principles:

### 1. Places Module

**Purpose**: Search for public transportation locations and manage favorite places

**Structure**:
```
Places/
├── Domain/
│   ├── Repositories/
│   │   └── FavoritePlacesRepositoryProtocol.swift
│   └── UseCases/
│       ├── FetchPlaceUseCase.swift
│       ├── GetFavoritePlacesUseCase.swift
│       ├── IsFavoritePlaceUseCase.swift
│       └── ToggleFavoritePlaceUseCase.swift
├── Infrastructure/
│   └── Repositories/
│       └── FavoritePlacesRepository.swift
└── View/
    ├── Controller/
    │   ├── CompositionnalLayout/
    │   │   └── PlacesCompositionalLayoutViewController.swift
    │   └── TableView/
    │       └── PlacesViewController.swift
    ├── SubViews/
    │   ├── SearchCollectionViewCell.swift
    │   ├── SearchTableViewCell.swift
    │   └── UIKitHeaderView.swift
    └── ViewModel/
        └── PlacesViewModel.swift
```

**Key Components**:

#### PlacesViewModel
- **Responsibility**: Manages search state, favorite places, and user interactions
- **State Properties**:
  - `searchedPlaces`: Array of search results
  - `favoritePlaces`: User's favorited locations
  - `selectedPlace`: Currently selected place
  - `isLoading`: Loading state indicator
- **Methods**:
  - `searchPlaces(query: String)`: Executes place search
  - `toggleFavorite(place: PlaceEntity)`: Adds/removes favorites
  - `isFavorite(place: PlaceEntity) -> Bool`: Checks favorite status

#### FetchPlaceUseCase
- **Input**: Search query string
- **Output**: Array of `PlaceEntity`
- **Process**: Delegates to `PlaceRepository` which calls Navitia API and maps DTOs to entities

#### FavoritePlacesRepository
- **Storage**: UserDefaults via `RogerVoicePersistency`
- **Operations**: Read, Write, Delete favorites
- **Thread Safety**: Concurrent dispatch queue

### 2. Lines Module

**Purpose**: Display transportation lines available at a selected place

**Structure**:
```
Lines/
└── View/
    ├── Controller/
    │   └── LineHostingController.swift
    ├── Subview/
    │   └── LineCell.swift
    ├── View/
    │   └── LineView.swift
    └── ViewModel/
        └── LineViewModel.swift
```

**Key Components**:

#### LineViewModel
- **Responsibility**: Manages line data for a specific place
- **State Properties**:
  - `place`: The selected `PlaceEntity`
  - `lines`: Transportation lines filtered from place's stop area
- **Methods**:
  - `computeLines()`: Extracts and organizes lines from place data

#### LineHostingController
- **Purpose**: Bridges SwiftUI `LineView` into UIKit navigation stack
- **Pattern**: UIHostingController subclass

#### LineView (SwiftUI)
- **UI**: List of transportation lines with icons (bus, metro, train)
- **Navigation**: Taps navigate to Timetable screen
- **Styling**: Custom design system typography

### 3. Timetable Module

**Purpose**: Show departure times for a specific transportation line

**Structure**:
```
Timetable/
├── Domain/
│   └── UseCase/
│       ├── FetchDeparturesUseCase.swift
│       └── FetchDeparturesUseCaseProtocol.swift
└── View/
    ├── Subviews/
    │   └── TimetableCell.swift
    ├── View/
    │   └── TimeTableView.swift
    └── ViewModel/
        └── TimeTableViewModel.swift
```

**Key Components**:

#### TimeTableViewModel
- **Responsibility**: Fetches and manages departure schedule
- **State Properties**:
  - `line`: The selected `LineEntity`
  - `departures`: Array of `DepartureEntity` with times and destinations
  - `isLoading`: Loading state
- **Methods**:
  - `fetchDepartures()`: Retrieves real-time departure data

#### FetchDeparturesUseCase
- **Input**: Line information (stop area ID, line code, direction)
- **Output**: Array of `DepartureEntity`
- **Process**: Calls Navitia API departures endpoint and transforms response

#### TimeTableView (SwiftUI)
- **UI**: ScrollView of departure times with destination info
- **Features**:
  - Line name and color display
  - Departure time countdown
  - Direction information
  - Accessibility support

## Shared/Common Components

### Dependency Injection

#### DIContainer Protocol & DefaultDIContainer
```swift
protocol DIContainer {
    func makePlacesViewModel() -> PlacesViewModelProtocol
    func makePlaceRepository() -> PlaceRepositoryProtocol
    func makeFetchPlaceUseCase() -> FetchPlaceUseCaseProtocol
    // ... other factory methods
}
```

**Responsibilities**:
- Centralized dependency creation
- Lifetime management (singletons vs. transient)
- Protocol-based abstractions
- Testing support

### Domain Entities

#### PlaceEntity
```swift
struct PlaceEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let stopArea: StopAreaEntity?
    var isFavorite: Bool
}
```

#### LineEntity
```swift
struct LineEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let code: String
    let color: String
    let commercialMode: LineCommercialModeEntity
    let routes: [RouteEntity]
}
```

#### DepartureEntity
```swift
struct DepartureEntity: Codable, Hashable, Sendable {
    let route: RouteEntity
    let stopDateTime: TimeEntity
}
```

### Navigation Coordinators

#### PlacesCoordinator
- **Entry Point**: App launch coordinator
- **Responsibilities**:
  - Creates `PlacesViewController` via DI Container
  - Navigates to `LinesCoordinator` when place selected

#### LinesCoordinator
- **Trigger**: Place selection
- **Responsibilities**:
  - Creates `LineHostingController` with selected place
  - Navigates to `TimetableCoordinator` when line selected

#### TimetableCoordinator
- **Trigger**: Line selection
- **Responsibilities**:
  - Creates `TimeTableView` embedded in hosting controller
  - Final navigation destination

### Data Sources

#### RemoteDatasource
- **Protocol**: `RemoteDatasourceProtocol`
- **Purpose**: Abstraction over network calls
- **Dependencies**: `HTTPClient` from `RogerVoiceNetwork`

#### LocalDataSource
- **Protocol**: `LocalDataSourceProtocol`
- **Purpose**: Abstraction over local storage
- **Dependencies**: `PersistencyManager` from `RogerVoicePersistency`

### Infrastructure - API Integration

#### NavitiaDomain
```swift
enum NavitiaDomain: String, APIDomainable {
    case navigatia = "navitia.io"
}
```

#### NavitiaEndpoint
```swift
enum NavitiaEndpoint: String, APIEndpointable {
    case places = "/v1/coverage/{region}/places"
    case departures = "/v1/coverage/{region}/stop_areas/{stop_area_id}/departures"
}
```

#### NavitiaPathComponent
- Dynamic path components for API requests
- Region and ID substitution

### Mappers

#### PlaceMapper
- **Function**: Converts `PlaceDto` ↔ `PlaceEntity`
- **Logic**: Handles nested stop area data and favorite status

#### DepartureMapper
- **Function**: Converts `DepartureDto` ↔ `DepartureEntity`
- **Logic**: Processes route and time information

## Package Modules (External)

### RogerVoiceFoundation

**Extensions**:
- `Color+Extension`: Custom color definitions
- `Date+Extension`: Date formatting helpers
- `String+Extension`: String utilities
- `View+Extension`: SwiftUI view modifiers
- `UILabel+Extension`: UIKit label styling
- `TextField+Extension`: Custom text field behaviors

**UI Components**:
- `SearchTextField`: Reusable search input
- `TableViewCustomDataSource`: Generic table data source
- `TableViewCustomDelegate`: Generic table delegate

**Logging**:
- `LogManager`: Centralized logging with categories
- `ProcessInfoKeys`: Environment configuration keys

**Typography**:
- `CustomFont`: Font management
- `TextStyle`: Predefined text styles
- `DesignSystemFontModifier`: SwiftUI font modifier

### RogerVoiceNetwork

**HTTP Layer**:
- `HTTPClient`: Generic async/await networking
- `HTTPClientable`: Protocol for HTTP operations
- `HTTPMethod`: Enum for REST methods
- `HTTPHeaderField`: Standard header fields
- `HTTPContentType`: Content type definitions

**Request Management**:
- `RequestManager`: Builds URLRequests from API components
- `RequestScheme`: URL scheme definitions

**Error Handling**:
- `NetworkError`: Network-specific errors
- `APIError`: API response errors

### RogerVoicePersistency

**Persistence**:
- `PersistencyManager`: Generic CRUD operations for `Codable & Hashable` types
- `PersistencyType`: Enum defining storage keys
- `PersistencyAction`: Read, Write, Delete operations
- `PersistencyError`: Storage-specific errors

**UserDefaults Integration**:
- `UserDefault+Extension`: Type-safe UserDefaults access
- `UserDefaultsItemable`: Protocol for UserDefaults keys

## Configuration

### AppConfiguration
- **Protocol**: `AppConfigurationProtocol`
- **Properties**:
  - `defaultRegion`: Default API region (e.g., "fr-idf")
- **Source**: Info.plist with fallback defaults

### BundleKeys
- Constants for accessing Info.plist values
- API credentials and configuration

### Appearance
- Global UI appearance settings
- Theme configuration
- Design system initialization

## Common UI Components

### Typography System

**UIKit**:
- `UIKitTypography`: Font definitions for labels, buttons, etc.
- `UIFont+Extension`: Font loading and caching

**SwiftUI**:
- `SwiftUITypography`: Font definitions for Text views
- `Font+Extension`: SwiftUI font utilities

### Design System
- **Fonts**: Poppins family (Regular, Medium, Bold)
- **Colors**: Semantic color palette in `Colors.xcassets`
  - AppBackground, AppBlack, AppGreen, AppGrey, AppWhite
- **Images**: Transportation mode icons (bus, metro, train)
- **Styling**: Consistent spacing, corner radius, shadows

## Component Interaction Patterns

### Search Flow
```mermaid
sequenceDiagram
    participant User
    participant PlacesView
    participant PlacesViewModel
    participant FetchPlaceUseCase
    participant PlaceRepository
    participant NavitiaAPI
    
    User->>PlacesView: Enter search query
    PlacesView->>PlacesViewModel: searchPlaces(query)
    PlacesViewModel->>FetchPlaceUseCase: fetchPlaces(query)
    FetchPlaceUseCase->>PlaceRepository: fetchPlaces(region, query)
    PlaceRepository->>NavitiaAPI: GET /places?q=query
    NavitiaAPI-->>PlaceRepository: PlacesDto
    PlaceRepository->>PlaceRepository: Map to PlaceEntity
    PlaceRepository-->>FetchPlaceUseCase: [PlaceEntity]
    FetchPlaceUseCase-->>PlacesViewModel: [PlaceEntity]
    PlacesViewModel->>PlacesViewModel: Update @Published searchedPlaces
    PlacesViewModel-->>PlacesView: State change
    PlacesView->>PlacesView: Reload UI
```

### Favorite Toggle Flow
```mermaid
sequenceDiagram
    participant User
    participant PlacesView
    participant PlacesViewModel
    participant ToggleFavoriteUseCase
    participant FavoritePlacesRepository
    participant PersistencyManager
    
    User->>PlacesView: Tap favorite button
    PlacesView->>PlacesViewModel: toggleFavorite(place)
    PlacesViewModel->>ToggleFavoriteUseCase: toggle(place)
    ToggleFavoriteUseCase->>FavoritePlacesRepository: toggleFavorite(place)
    FavoritePlacesRepository->>PersistencyManager: persist(place, .write/.delete)
    PersistencyManager->>PersistencyManager: Update UserDefaults
    PersistencyManager-->>FavoritePlacesRepository: Updated Set<PlaceEntity>
    FavoritePlacesRepository-->>ToggleFavoriteUseCase: Success
    ToggleFavoriteUseCase-->>PlacesViewModel: Updated status
    PlacesViewModel->>PlacesViewModel: Update favoritePlaces
    PlacesViewModel-->>PlacesView: State change
    PlacesView->>PlacesView: Update favorite icon
```

### Navigation Flow
```mermaid
sequenceDiagram
    participant User
    participant PlacesVC
    participant PlacesCoordinator
    participant LinesCoordinator
    participant DIContainer
    participant LinesHostingController
    
    User->>PlacesVC: Tap place cell
    PlacesVC->>PlacesCoordinator: showLines(for: place)
    PlacesCoordinator->>DIContainer: makeLinesCoordinator(nav)
    DIContainer-->>PlacesCoordinator: LinesCoordinator
    PlacesCoordinator->>LinesCoordinator: start(with: place)
    LinesCoordinator->>DIContainer: makeLinesViewController(place)
    DIContainer->>DIContainer: makeLinesViewModel(place)
    DIContainer-->>LinesCoordinator: LinesHostingController
    LinesCoordinator->>LinesHostingController: Push to navigation stack
```
