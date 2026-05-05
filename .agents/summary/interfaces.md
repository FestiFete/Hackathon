# Interfaces and APIs

## External API Integration

### Navitia API

**Overview**: RogerVoiceTest integrates with the Navitia public transportation API to fetch real-time data for the Île-de-France region.

**Base URL**: `https://api.navitia.io`

**Authentication**: API key via HTTP Basic Auth (username = API key, password = empty)

#### Endpoints Used

##### 1. Places Search Endpoint

```
GET /v1/coverage/{region}/places
```

**Purpose**: Search for transportation places (stations, stops, etc.)

**Path Parameters**:
- `region`: Coverage region (e.g., "fr-idf" for Île-de-France)

**Query Parameters**:
- `q`: Search query string

**Request Example**:
```
GET /v1/coverage/fr-idf/places?q=chatelet
Authorization: Basic <base64(api_key:)>
```

**Response Structure**:
```json
{
  "places": [
    {
      "id": "stop_area:IDFM:71381",
      "name": "Châtelet - Les Halles",
      "stop_area": {
        "id": "stop_area:IDFM:71381",
        "name": "Châtelet - Les Halles",
        "codes": [...],
        "lines": [
          {
            "id": "line:IDFM:C01374",
            "name": "RER A",
            "code": "A",
            "color": "E2231A",
            "commercial_mode": {
              "id": "commercial_mode:RapidTransit",
              "name": "RER"
            },
            "routes": [...]
          }
        ]
      }
    }
  ]
}
```

**Response Mapping**:
- `PlaceDto` → `PlaceEntity`
- Nested `StopAreaDto` → `StopAreaEntity`
- Nested `LineDto` → `LineEntity`

##### 2. Departures Endpoint

```
GET /v1/coverage/{region}/stop_areas/{stop_area_id}/departures
```

**Purpose**: Retrieve real-time departure times for a specific stop area

**Path Parameters**:
- `region`: Coverage region
- `stop_area_id`: Unique identifier of the stop area

**Query Parameters** (commonly used):
- `from_datetime`: Start datetime for departures (YYYYMMDDTHHMMSS format)
- `duration`: Time window in seconds

**Request Example**:
```
GET /v1/coverage/fr-idf/stop_areas/stop_area:IDFM:71381/departures
Authorization: Basic <base64(api_key:)>
```

**Response Structure**:
```json
{
  "departures": [
    {
      "route": {
        "id": "route:IDFM:C01374:1",
        "name": "RER A",
        "direction": {
          "id": "stop_area:IDFM:71234",
          "name": "Cergy"
        }
      },
      "stop_date_time": {
        "departure_date_time": "20240101T143000",
        "arrival_date_time": "20240101T143000"
      }
    }
  ]
}
```

**Response Mapping**:
- `DepartureDto` → `DepartureEntity`
- `RouteDto` → `RouteEntity`
- `TimeDto` → `TimeEntity`

### API Integration Architecture

```mermaid
graph TB
    APP[Application Layer] --> REQ_MGR[RequestManager]
    REQ_MGR --> HTTP[HTTPClient]
    HTTP --> URL_SESSION[URLSession]
    URL_SESSION --> API[Navitia API]
    
    subgraph "Request Building"
        REQ_MGR --> DOMAIN[NavitiaDomain]
        REQ_MGR --> ENDPOINT[NavitiaEndpoint]
        REQ_MGR --> PATH_COMP[NavitiaPathComponent]
    end
    
    subgraph "Response Processing"
        API -.-> RESPONSE[HTTP Response]
        RESPONSE --> DECODER[JSONDecoder]
        DECODER --> DTO[DTOs]
        DTO --> MAPPER[Mappers]
        MAPPER --> ENTITY[Entities]
    end
```

## Internal Protocol Interfaces

### Repository Protocols

#### PlaceRepositoryProtocol

```swift
protocol PlaceRepositoryProtocol {
    func fetchPlaces(region: String, query: String) async throws -> [PlaceEntity]
}
```

**Purpose**: Abstract interface for place data access

**Implementation**: `PlaceRepository`

**Usage**: Injected into `FetchPlaceUseCase`

#### FavoritePlacesRepositoryProtocol

```swift
protocol FavoritePlacesRepositoryProtocol {
    func getFavorites() throws -> Set<PlaceEntity>
    func toggleFavorite(_ place: PlaceEntity) throws -> Set<PlaceEntity>
    func isFavorite(_ place: PlaceEntity) throws -> Bool
}
```

**Purpose**: Abstract interface for favorite places persistence

**Implementation**: `FavoritePlacesRepository`

**Usage**: Injected into favorite-related use cases

### Use Case Protocols

#### FetchPlaceUseCaseProtocol

```swift
protocol FetchPlaceUseCaseProtocol {
    func fetchPlaces(query: String) async throws -> [PlaceEntity]
}
```

#### GetFavoritePlacesUseCaseProtocol

```swift
protocol GetFavoritePlacesUseCaseProtocol {
    func execute() throws -> Set<PlaceEntity>
}
```

#### ToggleFavoritePlaceUseCaseProtocol

```swift
protocol ToggleFavoritePlaceUseCaseProtocol {
    func toggle(_ place: PlaceEntity) throws -> Set<PlaceEntity>
}
```

#### IsFavoritePlaceUseCaseProtocol

```swift
protocol IsFavoritePlaceUseCaseProtocol {
    func isFavorite(_ place: PlaceEntity) throws -> Bool
}
```

#### FetchDeparturesUseCaseProtocol

```swift
protocol FetchDeparturesUseCaseProtocol {
    func fetchDepartures(for line: LineEntity, from place: PlaceEntity) async throws -> [DepartureEntity]
}
```

### ViewModel Protocols

#### PlacesViewModelProtocol

```swift
protocol PlacesViewModelProtocol: ObservableObject {
    var searchedPlaces: [PlaceEntity] { get }
    var favoritePlaces: Set<PlaceEntity> { get }
    var isLoading: Bool { get }
    
    func searchPlaces(query: String) async
    func toggleFavorite(place: PlaceEntity)
    func isFavorite(place: PlaceEntity) -> Bool
}
```

**Adopters**: `PlacesViewModel`

**Usage**: Protocol allows for easy mocking in tests

### DataSource Protocols

#### RemoteDatasourceProtocol

```swift
protocol RemoteDatasourceProtocol {
    func fetchPlaces(domain: NavitiaDomain, 
                    endpoint: NavitiaEndpoint, 
                    pathComponents: [NavitiaPathComponent]) async throws -> EmbeddedPlacesResponse
    
    func fetchDepartures(domain: NavitiaDomain, 
                        endpoint: NavitiaEndpoint, 
                        pathComponents: [NavitiaPathComponent]) async throws -> EmbeddedDeparturesResponse
}
```

**Implementation**: `RemoteDatasource`

**Dependencies**: `HTTPClient`, `RequestManager`

#### LocalDataSourceProtocol

```swift
protocol LocalDataSourceProtocol {
    func read<T: Codable & Hashable>() throws -> Set<T>
    func write<T: Codable & Hashable>(_ object: T) throws -> Set<T>
    func delete<T: Codable & Hashable>(_ object: T) throws -> Set<T>
}
```

**Implementation**: `LocalDataSource`

**Dependencies**: `PersistencyManager`

### Coordinator Protocols

#### PlacesCoordinatorProtocol

```swift
protocol PlacesCoordinatorProtocol {
    func start()
    func showLines(for place: PlaceEntity)
}
```

#### LinesCoordinatorProtocol

```swift
protocol LinesCoordinatorProtocol {
    func start(with place: PlaceEntity)
    func showTimetable(for line: LineEntity)
}
```

#### TimetableCoordinatorProtocol

```swift
protocol TimetableCoordinatorProtocol {
    func start(with line: LineEntity)
}
```

## Networking Layer Interfaces

### HTTPClientable Protocol

```swift
protocol HTTPClientable {
    func requestObject<T: Decodable>(request: URLRequest, 
                                    decoder: JSONDecoder) async throws -> T
}
```

**Purpose**: Abstract HTTP client operations

**Implementation**: `HTTPClient` in `RogerVoiceNetwork`

**Features**:
- Generic async/await support
- Automatic JSON decoding
- HTTP status code validation
- Error handling

### API Protocol Composition

#### APIDomainable

```swift
protocol APIDomainable {
    var rawValue: String { get }
}
```

**Purpose**: Define API domain names

**Example**: `NavitiaDomain.navigatia.rawValue == "navitia.io"`

#### APIEndpointable

```swift
protocol APIEndpointable {
    var rawValue: String { get }
}
```

**Purpose**: Define API endpoint paths

**Example**: `NavitiaEndpoint.places.rawValue == "/v1/coverage/{region}/places"`

#### APIPathComponentable

```swift
protocol APIPathComponentable {
    var key: String { get }
    var value: String { get }
}
```

**Purpose**: Define dynamic path substitutions

**Example**: `NavitiaPathComponent.region("fr-idf")` → replaces `{region}` in path

## Persistence Layer Interfaces

### Persistable Protocol

```swift
protocol Persistable {
    static func persist<T: Codable & Hashable>(object: T, 
                                               type: PersistencyType, 
                                               action: PersistencyAction) throws -> Set<T>
    
    static func persistedObjects<T: Codable & Hashable>(from persistencyType: PersistencyType) throws -> Set<T>
    
    static func objectPersistency<T: Codable & Hashable>(_ object: T?, 
                                                         type: PersistencyType, 
                                                         action: PersistencyAction) throws -> Set<T>
}
```

**Implementation**: `PersistencyManager` in `RogerVoicePersistency`

**Features**:
- Generic type support
- Thread-safe operations
- CRUD operations (Create, Read, Update, Delete)

### UserDefaultsItemable Protocol

```swift
protocol UserDefaultsItemable {
    var key: String { get }
    func value<T>() -> T?
    func update<T>(with value: T)
    func remove()
}
```

**Purpose**: Type-safe UserDefaults access

**Implementation**: `UserDefaultsItem` struct

## UI Component Interfaces

### TableViewCustomDataSource

```swift
class TableViewDataSource<Item: Hashable>: NSObject, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
}
```

**Purpose**: Generic, reusable table view data source

**Generic Constraint**: `Item` must conform to `Hashable`

### TableViewCustomDelegate

```swift
class TableViewDelegate<Item: Hashable>: NSObject, UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
}
```

**Purpose**: Generic, reusable table view delegate

**Features**: Closure-based cell selection

## Configuration Interfaces

### AppConfigurationProtocol

```swift
protocol AppConfigurationProtocol {
    var defaultRegion: String { get }
}
```

**Purpose**: Centralize app-wide configuration

**Implementation**: `AppConfiguration`

**Source**: Info.plist with defaults

## Error Interfaces

### NetworkError

```swift
enum NetworkError: Error {
    case emptyURL
    case badResponse
    case api(statusCode: Int, errors: [String])
}
```

### PersistencyError

```swift
enum PersistencyError: Error {
    case encode
    case decode
    case alreadyPersisted
    case notPersisted
    case notManaged
}
```

### APIError

```swift
struct APIError: Codable {
    let message: String
    let id: String?
}
```

## Reactive Interfaces

### Combine (UIKit)

**Publishers**:
- `@Published` properties in ViewModels
- `NotificationCenter` publishers for system events

**Subscribers**:
- `.sink { }` for handling value changes
- `.assign(to:on:)` for binding to properties
- `.store(in:)` for managing subscriptions

### Observable (SwiftUI)

**Macro**:
```swift
@Observable
class LinesViewModel {
    var lines: [LineEntity] = []
}
```

**Usage**: Automatic view updates when properties change

## Inter-Module Communication

```mermaid
graph LR
    PLACES[Places Module] -->|PlaceEntity| LINES[Lines Module]
    LINES -->|LineEntity| TIMETABLE[Timetable Module]
    
    PLACES -.->|Coordinator Protocol| NAV[Navigation System]
    LINES -.->|Coordinator Protocol| NAV
    TIMETABLE -.->|Coordinator Protocol| NAV
    
    ALL[All Modules] -->|Repository Protocol| DATA[Data Layer]
    DATA -->|Entity| ALL
```

**Data Flow**:
1. User selects place → `PlaceEntity` passed to Lines module
2. User selects line → `LineEntity` passed to Timetable module
3. All modules communicate with data layer via repository protocols
4. Navigation controlled by coordinator protocols
