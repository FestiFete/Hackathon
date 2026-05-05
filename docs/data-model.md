# Data Model Documentation

This document describes the data entities and their relationships in the RogerVoice iOS application.

## Entity Overview

The application uses Clean Architecture, separating DTOs (Data Transfer Objects) from Domain Entities.

```
API Response (JSON)
        ↓
     DTO Layer (Infrastructure)
        ↓
    Mapper (converts)
        ↓
  Entity Layer (Domain)
        ↓
   ViewModels (Presentation)
        ↓
      Views (UI)
```

## Domain Entities

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Domain/Entites/`

All domain entities are:
- Pure Swift structs
- `Codable` for JSON/persistence
- `Hashable` for Set operations and uniqueness

### PlaceEntity

Represents a transportation place (station, stop).

```swift
public struct PlaceEntity: Codable, Hashable {
    public let id: String              // Unique identifier
    public let name: String            // Display name
    public let stopArea: StopAreaEntity?  // Associated stop area
}
```

**Example**:
```json
{
  "id": "stop_area:RATP:SA:3942",
  "name": "Gare du Nord (Paris)",
  "stopArea": { ... }
}
```

### StopAreaEntity

Contains routing information for a place.

```swift
public struct StopAreaEntity: Codable, Hashable {
    public let id: String
    public let name: String
    public let routes: [RouteEntity]   // Available routes at this stop
}
```

### RouteEntity

Represents a specific route at a stop.

```swift
public struct RouteEntity: Codable, Hashable {
    public let id: String
    public let name: String
    public let line: LineEntity         // Associated line
}
```

### LineEntity

Transportation line (bus, metro, train).

```swift
public struct LineEntity: Codable, Hashable {
    public let id: String
    public let name: String
    public let commercialMode: LineCommercialModeEntity  // Type of transport
    public let color: String            // Hex color code (e.g., "FF6B35")
    public let textColor: String        // Hex text color
    public let code: String             // Line code/number
}
```

**Example**:
```json
{
  "id": "line:RATP:M1",
  "name": "La Défense - Château de Vincennes",
  "code": "1",
  "color": "FFCD00",
  "textColor": "000000",
  "commercialMode": { "name": "Metro" }
}
```

### LineCommercialModeEntity

Type of transportation.

```swift
public struct LineCommercialModeEntity: Codable, Hashable {
    public let id: String
    public let name: String             // "Metro", "Bus", "RER", etc.
}
```

### DepartureEntity

Represents a scheduled departure.

```swift
public struct DepartureEntity: Codable, Hashable {
    public let id: String
    public let route: RouteEntity       // Route information
    public let stopDateTime: TimeEntity // Departure time details
}
```

### TimeEntity

Detailed timing information.

```swift
public struct TimeEntity: Codable, Hashable {
    public let departureDateTime: String    // ISO 8601 format
    public let baseDepartureDateTime: String
    public let info: InfoEntity?            // Additional info
}
```

**Example**:
```json
{
  "departureDateTime": "20241105T143000",
  "baseDepartureDateTime": "20241105T143000",
  "info": { ... }
}
```

### InfoEntity

Additional departure information.

```swift
public struct InfoEntity: Codable, Hashable {
    public let code: TransportationCodeEntity
}
```

### TransportationCodeEntity

Codes and labels for departures.

```swift
public struct TransportationCodeEntity: Codable, Hashable {
    public let label: String            // Display label
}
```

## Data Transfer Objects (DTOs)

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Infrastructure/Models/`

DTOs mirror the API response structure but exist only in the Infrastructure layer.

### PlaceDto

```swift
public struct PlaceDto: Decodable {
    public let id: String
    public let name: String
    public let stopArea: StopAreaDto?
}
```

### EmbeddedPlacesResponse

Wrapper for API array responses.

```swift
public struct EmbeddedPlacesResponse: Decodable {
    public let places: [PlaceDto]
}
```

## Mappers

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Infrastructure/Mappers/`

Mappers convert DTOs to Entities, bridging Infrastructure and Domain layers.

### PlaceMapper

```swift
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

### DepartureMapper

```swift
struct DepartureMapper {
    static func toEntity(from dto: DepartureDto) -> DepartureEntity {
        DepartureEntity(
            id: dto.id,
            route: RouteMapper.toEntity(from: dto.route),
            stopDateTime: TimeMapper.toEntity(from: dto.stopDateTime)
        )
    }
}
```

## Data Flow Diagrams

### Fetch Places Flow

```
User enters query
        ↓
PlacesViewModel.fetchPlaces(query)
        ↓
FetchPlaceUseCase.fetchPlaces(query)
        ↓
PlaceRepository.fetchPlaces(region, query)
        ↓
RemoteDataSource.fetchPlaces(region, query)
        ↓
HTTPClient → API Request
        ↓
API Response: EmbeddedPlacesResponse (DTOs)
        ↓
PlaceMapper.toEntity(dto) → [PlaceEntity]
        ↓
Repository returns [PlaceEntity]
        ↓
UseCase returns [PlaceEntity]
        ↓
ViewModel updates @Published places
        ↓
View updates UI
```

### Toggle Favorite Flow

```
User taps favorite button
        ↓
PlacesViewModel.updatePersistency(place)
        ↓
ToggleFavoritePlaceUseCase.execute(place)
        ↓
FavoritePlacesRepository.toggleFavorite(place)
        ↓
LocalDataSource.write/delete(place)
        ↓
PersistencyManager.objectPersistency(place, action)
        ↓
Encode PlaceEntity to Data
        ↓
Store in UserDefaults
        ↓
Return Set<PlaceEntity>
        ↓
Convert to [PlaceEntity]
        ↓
Repository returns (favorites, isRemoved)
        ↓
ViewModel updates favoritePlaceIds
        ↓
View refreshes favorite icon
```

## Entity Relationships

```
PlaceEntity
    ↓ has (optional)
StopAreaEntity
    ↓ has (array)
RouteEntity
    ↓ has
LineEntity
    ↓ has
LineCommercialModeEntity
```

```
DepartureEntity
    ↓ has
RouteEntity
    ↓ has
LineEntity

DepartureEntity
    ↓ has
TimeEntity
    ↓ has (optional)
InfoEntity
    ↓ has
TransportationCodeEntity
```

## Persistence

### Favorites Storage

Favorites are stored in UserDefaults as JSON-encoded `Set<PlaceEntity>`.

**Key**: `.places` (defined in `PersistencyType` enum)

**Storage Process**:
1. Entity is Codable
2. JSONEncoder encodes to Data
3. Data stored in UserDefaults
4. Retrieved and decoded back to Set<PlaceEntity>

**Uniqueness**: Set ensures no duplicate favorites based on `Hashable` implementation.

## API Response Examples

### Places API Response

```json
{
  "places": [
    {
      "id": "stop_area:RATP:SA:3942",
      "name": "Gare du Nord (Paris)",
      "stop_area": {
        "id": "stop_area:RATP:SA:3942",
        "name": "Gare du Nord",
        "routes": [
          {
            "id": "route:RATP:M4_R",
            "name": "Porte de Clignancourt - Mairie de Montrouge",
            "line": {
              "id": "line:RATP:M4",
              "code": "4",
              "name": "Porte de Clignancourt - Mairie de Montrouge",
              "color": "A0006E",
              "text_color": "FFFFFF",
              "commercial_mode": {
                "id": "commercial_mode:Metro",
                "name": "Metro"
              }
            }
          }
        ]
      }
    }
  ]
}
```

### Departures API Response

```json
{
  "departures": [
    {
      "id": "departure_123",
      "route": {
        "id": "route:RATP:M4_R",
        "name": "Direction Mairie de Montrouge",
        "line": { ... }
      },
      "stop_date_time": {
        "departure_date_time": "20241105T143000",
        "base_departure_date_time": "20241105T143000",
        "info": {
          "code": {
            "label": "Voie 2"
          }
        }
      }
    }
  ]
}
```

## Data Validation

### Entity Constraints

- **IDs**: Non-empty strings
- **Names**: Non-empty strings
- **Colors**: 6-character hex strings (e.g., "FF6B35")
- **DateTimes**: ISO 8601 format strings

### Error Handling

- **Decode Errors**: Caught in mappers, logged in debug mode
- **Missing Data**: Optional fields handle nil gracefully
- **Invalid Formats**: JSONDecoder throws, caught by repository/use case

## Best Practices

1. **Use Entities in Domain/Presentation**: Never expose DTOs to View or ViewModel
2. **Map at Repository Boundary**: Convert DTO → Entity in repository implementation
3. **Immutable Entities**: All properties are `let` constants
4. **Codable Conformance**: Enables JSON parsing and persistence
5. **Hashable Conformance**: Enables Set operations and uniqueness checks

## Summary

The data model provides:

✅ **Clear Separation**: DTOs for API, Entities for business logic
✅ **Type Safety**: Strongly typed models prevent errors
✅ **Testability**: Pure structs easy to create in tests
✅ **Persistence**: Codable enables UserDefaults storage
✅ **Uniqueness**: Hashable enables Set-based operations

For API details, see [api.md](api.md).
For architecture overview, see [architecture.md](architecture.md).
