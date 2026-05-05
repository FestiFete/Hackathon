# Modules Documentation

This document provides a detailed walkthrough of each component in the RogerVoice iOS application.

## Table of Contents

- [Swift Packages](#swift-packages)
- [Feature Modules](#feature-modules)
- [Common Components](#common-components)
- [Navigation](#navigation)

## Swift Packages

The application uses three custom Swift packages located in the `Package/` directory.

### RogerVoiceNetwork

**Location**: `Package/RogerVoiceNetwork/`

**Purpose**: Provides a flexible networking layer for API communication.

**Key Components**:

#### HTTPClient (`Sources/RogerVoiceNetwork/HTTP/HTTPClient.swift`)
Generic HTTP client using URLSession with async/await support.

```swift
public protocol HTTPClientable {
    func requestObject<T: Decodable>(request: URLRequest, decoder: JSONDecoder) async throws -> T
}
```

#### RequestManager (`Sources/RogerVoiceNetwork/Request/RequestManager.swift`)
Manages API requests, builds URLRequests from endpoints.

```swift
public static func requestObject<T: Decodable>(
    endpoint: APIEndpointable,
    for domain: APIDomainable
) async throws -> T
```

#### API Protocols
- `APIDomainable`: Defines API domain (base URL, headers)
- `APIEndpointable`: Defines specific endpoints (path, method, parameters)
- `APIPathComponentable`: Defines path components

#### Error Handling
- `NetworkError`: Network-specific errors
- `APIError`: API response errors

**Usage Example**:
```swift
let places = try await RequestManager.requestObject<EmbeddedPlacesResponse>(
    endpoint: NavitiaEndpoint.places(region: "fr-idf", query: "Paris"),
    for: NavitiaDomain.navitia
)
```

### RogerVoicePersistency

**Location**: `Package/RogerVoicePersistency/`

**Purpose**: Generic persistence layer for UserDefaults with type-safe operations.

**Key Components**:

#### PersistencyManager (`Sources/RogerVoicePersistency/Persistency/PersistencyManager.swift`)
Generic manager for CRUD operations on Codable objects.

```swift
public protocol Persistable {
    static func persist<T: Codable & Hashable>(
        object: T,
        type: PersistencyType,
        action: PersistencyAction
    ) throws -> Set<T>
    
    static func persistedObjects<T: Codable & Hashable>(
        from persistencyType: PersistencyType
    ) throws -> Set<T>
}
```

**Actions**:
- `.read`: Retrieve persisted objects
- `.write`: Add new object (maintains uniqueness with Set)
- `.delete`: Remove object

**Types**:
```swift
public enum PersistencyType {
    case places
    // ... extensible for other types
}
```

**Usage Example**:
```swift
// Save a favorite place
let favorites = try PersistencyManager.objectPersistency(
    place,
    type: .places,
    action: .write
)

// Retrieve favorites
let saved: Set<PlaceEntity> = try PersistencyManager.objectPersistency(
    type: .places,
    action: .read
)
```

#### Testing
Comprehensive unit tests in `Tests/RogerVoicePersistencyTests/PersistencyManagerTests.swift`:
- Persist and retrieve objects
- Maintain uniqueness
- Handle multiple objects
- Flush operations

### RogerVoiceFoundation

**Location**: `Package/RogerVoiceFoundation/`

**Purpose**: Common utilities, extensions, and UI components.

**Key Components**:

#### LogManager (`Sources/RogerVoiceFoundation/Helper/LogManager.swift`)
Centralized logging with categories and levels.

```swift
public static func log(
    _ message: String,
    type: LogType,
    category: LogCategory
)
```

Categories: `.network`, `.persistency`, `.ui`, `.business`
Types: `.debug`, `.info`, `.warning`, `.error`

#### Typography
Design system for text styles:
- `UIKitTypography`: For UIKit views
- `SwiftUITypography`: For SwiftUI views

```swift
// UIKit
label.font = UIKitTypography.primaryTitle.font
label.textColor = UIKitTypography.primaryTitle.color

// SwiftUI
Text("Title").textStyle(SwiftUITypography.primaryTitle)
```

#### UI Components
- `SearchTextField`: Custom search field
- Font extensions for Poppins fonts

## Feature Modules

### Places Module

**Location**: `RogerVoiceTest/CleanArchitecture/Places/`

**Purpose**: Search for transportation places and manage favorites.

#### Domain Layer

**Use Cases**:

1. **FetchPlaceUseCase** (`Domain/UseCases/FetchPlaceUseCase.swift`)
   - Searches for places via API
   - Uses region configuration
   - Returns domain entities

2. **GetFavoritePlacesUseCase** (`Domain/UseCases/GetFavoritePlacesUseCase.swift`)
   - Retrieves saved favorite places
   - Returns from local persistence

3. **ToggleFavoritePlaceUseCase** (`Domain/UseCases/ToggleFavoritePlaceUseCase.swift`)
   - Adds or removes place from favorites
   - Returns updated favorites list

4. **IsFavoritePlaceUseCase** (`Domain/UseCases/IsFavoritePlaceUseCase.swift`)
   - Checks if a place is favorited
   - Returns boolean

**Repository Protocol**:
```swift
public protocol FavoritePlacesRepositoryProtocol {
    func getFavorites() throws -> [PlaceEntity]
    func toggleFavorite(place: PlaceEntity) throws -> (favorites: [PlaceEntity], isRemoved: Bool)
}
```

#### Infrastructure Layer

**FavoritePlacesRepository** (`Infrastructure/Repositories/FavoritePlacesRepository.swift`)
- Implements `FavoritePlacesRepositoryProtocol`
- Uses `LocalDataSource` for persistence
- Converts between Set and Array

#### Presentation Layer

**PlacesViewModel** (`View/ViewModel/PlacesViewModel.swift`)
```swift
@MainActor
public class PlacesViewModel: PlacesViewModelProtocol {
    @Published internal var places: [PlaceEntity] = []
    @Published internal var error: Error?
    @Published internal var isActivityIndicatorOn: Bool = false
    @Published internal var favoritePlaceIds: Set<String> = []
    
    // Publishers for reactive updates
    public var placesPublisher: Published<[PlaceEntity]>.Publisher { $places }
    
    // Methods
    func fetchPlaces(query: String) async throws
    func updatePersistency(for place: PlaceEntity)
    func isPlaceFavorite(placeId: String) -> Bool
}
```

**PlacesCompositionalLayoutViewController** (`View/Controller/CompositionnalLayout/PlacesCompositionalLayoutViewController.swift`)
- UIKit view controller with UICollectionView
- Uses UICollectionViewCompositionalLayout
- Three sections: Featured, On Sale, All (demo purposes)
- Binds to ViewModel using Combine

**Cells**:
- `SearchCollectionViewCell`: Collection view cell for places
- `SearchTableViewCell`: Table view cell (alternate implementation)

### Lines Module

**Location**: `RogerVoiceTest/CleanArchitecture/Lines/`

**Purpose**: Display available transportation lines for a selected place.

#### Presentation Layer Only

This module only has presentation logic (no domain/infrastructure) because it displays data already fetched.

**LinesViewModel** (`View/ViewModel/LineViewModel.swift`)
```swift
@Observable
public class LinesViewModel {
    public let place: PlaceEntity
    public var lines: [LineEntity]
    
    init(place: PlaceEntity) {
        self.place = place
        self.lines = place.stopArea?.routes.map { $0.line } ?? []
    }
}
```

**LineView** (`View/View/LineView.swift`)
- SwiftUI view
- Displays list of lines
- Uses `@Observable` for state management

**LineHostingController** (`View/Controller/LineHostingController.swift`)
- UIHostingController wrapping SwiftUI LineView
- Bridges UIKit navigation to SwiftUI content

**LineCell** (`View/Subview/LineCell.swift`)
- SwiftUI cell component
- Displays line color, code, and name

### Timetable Module

**Location**: `RogerVoiceTest/CleanArchitecture/Timetable/`

**Purpose**: Display departure times for a selected line.

#### Domain Layer

**FetchDeparturesUseCase** (`Domain/UseCase/FetchDeparturesUseCase.swift`)
- Fetches departure times from API
- Uses line ID and current date/time
- Returns departure entities

#### Presentation Layer

**TimetableViewModel** (`View/ViewModel/TimeTableViewModel.swift`)
```swift
@Observable
public class TimetableViewModel: TimetableViewModelProtocol {
    public var line: LineEntity
    @ObservationIgnored let fetchDeparturesUseCase: FetchDeparturesUseCaseProtocol
    
    public var departures: [DepartureEntity] = []
    public var isLoading: Bool = false
    
    func fetchDepartures() async throws
    func fetchDeparturesFromPullDown() async throws
}
```

**TimetableView** (`View/View/TimeTableView.swift`)
- SwiftUI view
- Displays scrollable list of departures
- Pull-to-refresh support
- Loading indicator

**TimetableCell** (`View/Subviews/TimetableCell.swift`)
- SwiftUI cell for departure information
- Shows destination and time

## Common Components

### Domain Entities

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Domain/Entites/`

All entities are `Codable` and `Hashable` for persistence and uniqueness.

**PlaceEntity**
```swift
public struct PlaceEntity: Codable, Hashable {
    public let id: String
    public let name: String
    public let stopArea: StopAreaEntity?
}
```

**LineEntity**
```swift
public struct LineEntity: Codable, Hashable {
    public let id: String
    public let name: String
    public let commercialMode: LineCommercialModeEntity
    public let color: String
    public let textColor: String
    public let code: String
}
```

**DepartureEntity**
```swift
public struct DepartureEntity: Codable, Hashable {
    public let id: String
    public let route: RouteEntity
    public let stopDateTime: TimeEntity
}
```

### Infrastructure Components

**API Configuration** (`Common/Infrastructure/API/`)

**NavitiaDomain**: Configures Navitia API
- Base URL
- API key authentication
- Headers

**NavitiaEndpoint**: Defines endpoints
- `.places(region:query:)`: Search places
- `.departures(region:lineId:date:)`: Get departures

**Data Sources** (`Common/Infrastructure/DataSource/`)

**RemoteDatasource**: API calls
```swift
public protocol RemoteDatasourceProtocol {
    func fetchPlaces(region: String, query: String) async throws -> [PlaceDto]
    func fetchPlaceDepartures(region: String, lineId: String, date: String) async throws -> [DepartureDto]
}
```

**LocalDataSource**: UserDefaults persistence
```swift
public protocol LocalDataSourceProtocol {
    func read<T: Codable & Hashable>() throws -> Set<T>
    func write<T: Codable & Hashable>(object: T) throws -> Set<T>
    func delete<T: Codable & Hashable>(object: T) throws -> Set<T>
}
```

**Mappers** (`Common/Infrastructure/Mappers/`)

Convert DTOs to Entities:
- `PlaceMapper`: Maps place data
- `DepartureMapper`: Maps departure data

## Navigation

### Coordinator Pattern

**Location**: `RogerVoiceTest/Navigation/Coordinator/`

Each coordinator manages navigation for its feature.

**PlacesCoordinator**
```swift
@MainActor
public protocol PlacesCoordinatorProtocol {
    func start()
    func showLines(for place: PlaceEntity)
}
```

**LinesCoordinator**
```swift
@MainActor
public protocol LinesCoordinatorProtocol {
    func showLines(for place: PlaceEntity)
    func showTimetable(for line: LineEntity)
}
```

**TimetableCoordinator**
```swift
@MainActor
public protocol TimetableCoordinatorProtocol {
    func showTimetable(for line: LineEntity)
}
```

### Navigation Flow

1. App launches → SceneDelegate creates PlacesCoordinator
2. PlacesCoordinator.start() → Shows Places screen
3. User taps place → Coordinator creates LinesCoordinator → Shows Lines screen
4. User taps line → Coordinator creates TimetableCoordinator → Shows Timetable screen

## Configuration

**AppConfiguration** (`Configuration/AppConfiguration.swift`)

Provides app-wide configuration:
```swift
public protocol AppConfigurationProtocol {
    var defaultRegion: String { get }
}
```

Currently provides default region ("fr-idf") for API calls.

## UI Components

**Design System** (`Common/`)

**Colors**: Defined in `Colors.xcassets`
- App primary colors
- Background colors
- Text colors

**Typography**: Custom fonts
- Poppins Regular, Medium, Bold
- Defined in `UIKitTypography` and `SwiftUITypography`

**Appearance**: Global UI setup
- Navigation bar styling
- Search bar styling
- Tab bar styling (if needed)

## Summary

The modular architecture ensures:

✅ **Reusability**: Packages can be used across projects
✅ **Testability**: Each module is independently testable
✅ **Maintainability**: Clear boundaries and responsibilities
✅ **Scalability**: Easy to add new features following existing patterns

For data flow details, see [data-model.md](data-model.md).
For API specifics, see [api.md](api.md).
