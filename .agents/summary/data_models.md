# Data Models

## Domain Entities

Domain entities are pure Swift models with no framework dependencies. They represent business concepts and are used throughout the application layers.

### PlaceEntity

```swift
struct PlaceEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let stopArea: StopAreaEntity?
    var isFavorite: Bool
    
    func withFavoriteStatus(_ isFavorite: Bool) -> PlaceEntity
}
```

**Purpose**: Represents a transportation place (station, stop, etc.)

**Properties**:
- `id`: Unique identifier (e.g., "stop_area:IDFM:71381")
- `name`: Display name (e.g., "Châtelet - Les Halles")
- `stopArea`: Associated stop area with line information
- `isFavorite`: User favorite status (mutable)

**Methods**:
- `withFavoriteStatus(_:)`: Creates a copy with updated favorite status

**Conformances**:
- `Codable`: Supports JSON encoding/decoding for persistence
- `Hashable`: Enables use in Sets and as Dictionary keys
- `Sendable`: Thread-safe for concurrent contexts

### StopAreaEntity

```swift
struct StopAreaEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let codes: [TransportationCodeEntity]
    let lines: [LineEntity]
}
```

**Purpose**: Represents a physical stop area with all available lines

**Properties**:
- `id`: Unique identifier
- `name`: Stop area name
- `codes`: Transportation codes (UIC, external IDs)
- `lines`: Array of transportation lines serving this stop

### LineEntity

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

**Purpose**: Represents a transportation line (metro, bus, RER, etc.)

**Properties**:
- `id`: Unique identifier (e.g., "line:IDFM:C01374")
- `name`: Line name (e.g., "RER A")
- `code`: Short code (e.g., "A", "14")
- `color`: Hex color code for display (e.g., "E2231A")
- `commercialMode`: Type of transportation (metro, bus, RER)
- `routes`: Available routes/directions for the line

**Display Logic**: Color used for UI elements like badges

### LineCommercialModeEntity

```swift
struct LineCommercialModeEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
}
```

**Purpose**: Categorizes transportation mode

**Common Values**:
- `"Metro"`: Subway/underground
- `"Bus"`: Bus service
- `"RapidTransit"`: RER/commuter rail
- `"Tramway"`: Tram service

### RouteEntity

```swift
struct RouteEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let direction: InfoEntity
    let line: LineEntity?
}
```

**Purpose**: Represents a specific route/direction of a line

**Properties**:
- `id`: Unique identifier
- `name`: Route name
- `direction`: Terminal destination
- `line`: Associated line (optional for departure context)

### InfoEntity

```swift
struct InfoEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
}
```

**Purpose**: Generic information entity for directions, destinations

**Example**: Direction "Cergy" for RER A

### DepartureEntity

```swift
struct DepartureEntity: Codable, Hashable, Sendable {
    let route: RouteEntity
    let stopDateTime: TimeEntity
}
```

**Purpose**: Represents a scheduled departure

**Properties**:
- `route`: Route information including direction
- `stopDateTime`: Departure and arrival times

### TimeEntity

```swift
struct TimeEntity: Codable, Hashable, Sendable {
    let departureDateTime: String
    let arrivalDateTime: String
}
```

**Purpose**: Contains departure/arrival time information

**Format**: ISO 8601 datetime string (e.g., "20240101T143000")

**Usage**: Parsed and formatted for display using date extensions

### TransportationCodeEntity

```swift
struct TransportationCodeEntity: Codable, Hashable, Sendable {
    let type: String
    let value: String
}
```

**Purpose**: External identification codes for stops/stations

**Examples**:
- `type: "UIC"`, `value: "8775810"`: Universal International Code
- `type: "external_code"`, `value: "IDFM:71381"`: Provider-specific ID

## Data Transfer Objects (DTOs)

DTOs mirror the API response structure and are used only in the Infrastructure layer. They are converted to Entities by Mappers.

### PlaceDto

```swift
struct PlaceDto: Codable {
    let id: String
    let name: String
    let stopArea: StopAreaDto?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case stopArea = "stop_area"
    }
}
```

**Source**: Navitia API `/places` endpoint

**Mapping**: `PlaceDto` → `PlaceEntity` via `PlaceMapper`

### EmbeddedPlacesResponse

```swift
struct EmbeddedPlacesResponse: Codable {
    let places: [PlaceDto]
}
```

**Purpose**: Top-level wrapper for places API response

### StopAreaDto

```swift
struct StopAreaDto: Codable {
    let id: String
    let name: String
    let codes: [TransportationCodeDto]
    let lines: [LineDto]
}
```

**Nested In**: `PlaceDto`

**Contains**: All lines serving the stop area

### LineDto

```swift
struct LineDto: Codable {
    let id: String
    let name: String
    let code: String
    let color: String
    let commercialMode: LineCommercialModeDto
    let routes: [RouteDto]
    
    enum CodingKeys: String, CodingKey {
        case id, name, code, color, routes
        case commercialMode = "commercial_mode"
    }
}
```

**CodingKeys**: Maps `commercial_mode` from API to `commercialMode` in Swift

### DepartureDto

```swift
struct DepartureDto: Codable {
    let route: RouteDto
    let stopDateTime: TimeDto
    
    enum CodingKeys: String, CodingKey {
        case route
        case stopDateTime = "stop_date_time"
    }
}
```

**Source**: Navitia API `/departures` endpoint

### EmbeddedDeparturesResponse

```swift
struct EmbeddedDeparturesResponse: Codable {
    let departures: [DepartureDto]
}
```

**Purpose**: Top-level wrapper for departures API response

### RouteDto

```swift
struct RouteDto: Codable {
    let id: String
    let name: String
    let direction: InfoDto
    let line: LineDto?
}
```

### TimeDto

```swift
struct TimeDto: Codable {
    let departureDateTime: String
    let arrivalDateTime: String
    
    enum CodingKeys: String, CodingKey {
        case departureDateTime = "departure_date_time"
        case arrivalDateTime = "arrival_date_time"
    }
}
```

### InfoDto

```swift
struct InfoDto: Codable {
    let id: String
    let name: String
}
```

### LineCommercialModeDto

```swift
struct LineCommercialModeDto: Codable {
    let id: String
    let name: String
}
```

### TransportationCodeDto

```swift
struct TransportationCodeDto: Codable {
    let type: String
    let value: String
}
```

## Entity ↔ DTO Mapping

### PlaceMapper

```swift
struct PlaceMapper {
    static func toEntity(from dto: PlaceDto, isFavorite: Bool = false) -> PlaceEntity {
        PlaceEntity(
            id: dto.id,
            name: dto.name,
            stopArea: dto.stopArea.map { toEntity(from: $0) },
            isFavorite: isFavorite
        )
    }
}
```

**Purpose**: Converts API DTOs to domain entities

**Logic**:
- Maps nested `StopAreaDto` to `StopAreaEntity`
- Applies favorite status from local persistence
- Recursively maps nested structures (lines, routes, etc.)

### DepartureMapper

```swift
struct DepartureMapper {
    static func toEntity(from dto: DepartureDto) -> DepartureEntity {
        DepartureEntity(
            route: toEntity(from: dto.route),
            stopDateTime: toEntity(from: dto.stopDateTime)
        )
    }
}
```

**Purpose**: Converts departure DTOs to entities

**Logic**: Recursively maps nested route and time information

## Data Flow Diagram

```mermaid
graph TB
    API[Navitia API] -->|JSON Response| DTO[DTOs]
    DTO -->|PlaceMapper| ENTITY[Entities]
    ENTITY -->|Use Case| VM[ViewModel]
    VM -->|@Published| VIEW[View/ViewController]
    
    ENTITY_FAV[Favorite PlaceEntity] -->|PersistencyManager| UD[UserDefaults]
    UD -->|JSON Data| ENTITY_FAV
    
    subgraph "Infrastructure Layer"
        DTO
    end
    
    subgraph "Domain Layer"
        ENTITY
    end
    
    subgraph "Presentation Layer"
        VM
        VIEW
    end
```

## Persistence Models

### Favorite Places Storage

**Storage Format**: JSON-encoded `Set<PlaceEntity>` in UserDefaults

**Key**: Defined in `PersistencyType.favoritePlaces`

**Structure**:
```json
[
  {
    "id": "stop_area:IDFM:71381",
    "name": "Châtelet - Les Halles",
    "isFavorite": true,
    "stopArea": { ... }
  }
]
```

**Access Pattern**:
1. Read: Decode JSON data from UserDefaults
2. Write: Encode entity to JSON, store in UserDefaults
3. Delete: Remove from Set, re-encode and store

## ViewModel State Models

### PlacesViewModel State

```swift
@Observable
class PlacesViewModel {
    var searchedPlaces: [PlaceEntity] = []
    var favoritePlaces: Set<PlaceEntity> = []
    var isLoading: Bool = false
    var selectedPlace: PlaceEntity?
}
```

**State Properties**:
- `searchedPlaces`: Current search results from API
- `favoritePlaces`: User's favorited places from local storage
- `isLoading`: Loading state for UI indicators
- `selectedPlace`: Currently selected place for navigation

### TimeTableViewModel State

```swift
@Observable
class TimeTableViewModel {
    var line: LineEntity
    var departures: [DepartureEntity] = []
    var isLoading: Bool = false
}
```

**State Properties**:
- `line`: The line to display departures for
- `departures`: Real-time departure information
- `isLoading`: Loading state indicator

## Type Aliases

```swift
typealias VoidClosure = () -> Void
typealias EntityClosure<T> = (T) -> Void
```

**Purpose**: Simplify closure type declarations

**Usage**: Callback handlers in delegates and coordinators

## Enumerations

### PersistencyType

```swift
enum PersistencyType {
    case favoritePlaces
    
    var userDefaultsItem: UserDefaultsItem {
        switch self {
        case .favoritePlaces:
            return UserDefaultsItem(key: "favorite_places")
        }
    }
}
```

**Purpose**: Define types of data that can be persisted

**Extensible**: New cases can be added for other persistent data

### PersistencyAction

```swift
enum PersistencyAction {
    case read
    case write
    case delete
}
```

**Purpose**: Define CRUD operations for persistence

### HTTPMethod

```swift
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}
```

**Purpose**: HTTP request methods

**Usage**: Building URLRequests in RequestManager

### HTTPContentType

```swift
enum HTTPContentType: String {
    case json = "application/json"
}
```

**Purpose**: HTTP content type headers

### HTTPHeaderField

```swift
enum HTTPHeaderField: String {
    case contentType = "Content-Type"
    case authorization = "Authorization"
}
```

**Purpose**: Standard HTTP header field names

## Model Validation & Constraints

### Codable Conformance
All entities and DTOs conform to `Codable` for:
- JSON serialization/deserialization
- Persistence in UserDefaults
- Network response parsing

### Hashable Conformance
Domain entities conform to `Hashable` for:
- Use in Sets (e.g., `Set<PlaceEntity>` for favorites)
- Dictionary key usage
- Efficient equality checking

### Sendable Conformance
Entities conform to `Sendable` for:
- Thread-safe passing between actors
- Async/await context compatibility
- Concurrency safety

## Data Immutability

### Immutable by Default
- Most entity properties are `let` (constants)
- Ensures thread safety and predictability
- Exceptions: `isFavorite` in `PlaceEntity` (mutable for UI updates)

### Copy-on-Write Pattern
```swift
func withFavoriteStatus(_ isFavorite: Bool) -> PlaceEntity {
    PlaceEntity(id: id, name: name, stopArea: stopArea, isFavorite: isFavorite)
}
```

**Purpose**: Create modified copies without mutating originals

**Benefit**: Maintains immutability while allowing state changes
