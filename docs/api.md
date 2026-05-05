# API Documentation

This document describes the Navitia API integration in the RogerVoice iOS application.

## Overview

The application integrates with the **Navitia API**, a comprehensive public transportation data provider covering multiple regions worldwide.

**Base URL**: `https://api.navitia.io/v1/`

**Authentication**: API key via HTTP header

**Documentation**: [https://doc.navitia.io/](https://doc.navitia.io/)

## Configuration

### Network Setup

**Location**: `Package/RogerVoiceNetwork/`

The `RogerVoiceNetwork` package provides a generic, reusable networking layer.

### API Configuration

**Location**: `RogerVoiceTest/CleanArchitecture/Common/Infrastructure/API/`

#### NavitiaDomain

Defines the Navitia API domain configuration.

**File**: `NavitiaDomain.swift`

```swift
public enum NavitiaDomain: APIDomainable {
    case navitia
    
    public var baseURL: String {
        guard let host = Bundle.main.infoDictionary?["NAVITIA_API_HOST_NAME"] as? String else {
            fatalError("Missing NAVITIA_API_HOST_NAME in Info.plist")
        }
        return "https://\(host)/v1/"
    }
    
    public var headers: [String: String] {
        guard let apiKey = Bundle.main.infoDictionary?["ROGERVOICE_API_ACCESS_KEY"] as? String else {
            fatalError("Missing ROGERVOICE_API_ACCESS_KEY in Info.plist")
        }
        return ["Authorization": apiKey]
    }
}
```

#### NavitiaEndpoint

Defines specific API endpoints.

**File**: `NavitiaEndpoint.swift`

```swift
public enum NavitiaEndpoint: APIEndpointable {
    case places(region: String, query: String)
    case departures(region: String, lineId: String, date: String)
    
    public var path: String {
        switch self {
        case .places(let region, _):
            return "coverage/\(region)/places"
        case .departures(let region, let lineId, _):
            return "coverage/\(region)/lines/\(lineId)/departures"
        }
    }
    
    public var method: HTTPMethod {
        .get
    }
    
    public var queryParameters: [String: Any] {
        switch self {
        case .places(_, let query):
            return ["q": query]
        case .departures(_, _, let date):
            return ["from_datetime": date]
        }
    }
}
```

## Endpoints

### 1. Places Search

**Endpoint**: `GET /coverage/{region}/places`

**Purpose**: Search for transportation places (stations, stops, addresses).

**Parameters**:
- `region` (path): Geographic region (e.g., "fr-idf" for Île-de-France)
- `q` (query): Search query string

**Request Example**:
```
GET https://api.navitia.io/v1/coverage/fr-idf/places?q=Paris
Authorization: <your-api-key>
```

**Response**: `EmbeddedPlacesResponse`

```json
{
  "places": [
    {
      "id": "stop_area:RATP:SA:3942",
      "name": "Gare du Nord (Paris)",
      "stop_area": {
        "id": "stop_area:RATP:SA:3942",
        "name": "Gare du Nord",
        "routes": [...]
      }
    }
  ]
}
```

**DTO**: `EmbeddedPlacesResponse` → `[PlaceDto]`

**Entity**: Maps to `[PlaceEntity]`

**Use Case**: `FetchPlaceUseCase`

### 2. Departures

**Endpoint**: `GET /coverage/{region}/lines/{line_id}/departures`

**Purpose**: Get real-time departure times for a specific line.

**Parameters**:
- `region` (path): Geographic region
- `line_id` (path): Line identifier
- `from_datetime` (query): ISO 8601 datetime (e.g., "20241105T143000")

**Request Example**:
```
GET https://api.navitia.io/v1/coverage/fr-idf/lines/line:RATP:M1/departures?from_datetime=20241105T143000
Authorization: <your-api-key>
```

**Response**: `EmbeddedDeparturesResponse`

```json
{
  "departures": [
    {
      "id": "departure_123",
      "route": {
        "id": "route:RATP:M1_R",
        "name": "Direction Château de Vincennes",
        "line": {...}
      },
      "stop_date_time": {
        "departure_date_time": "20241105T143500",
        "base_departure_date_time": "20241105T143000"
      }
    }
  ]
}
```

**DTO**: `EmbeddedDeparturesResponse` → `[DepartureDto]`

**Entity**: Maps to `[DepartureEntity]`

**Use Case**: `FetchDeparturesUseCase`

## Request Flow

### High-Level Flow

```
ViewController/View
        ↓
    ViewModel
        ↓
     UseCase
        ↓
   Repository
        ↓
  DataSource
        ↓
 RequestManager.requestObject()
        ↓
  HTTPClient.requestObject()
        ↓
   URLSession
        ↓
   Navitia API
```

### Detailed Request Process

1. **Build Request** (`RequestManager.request()`)
   - Combines domain + endpoint
   - Builds URLRequest with headers
   - Adds query parameters

2. **Execute Request** (`HTTPClient.requestObject()`)
   - Performs async URLSession.data()
   - Validates HTTP status code
   - Decodes JSON to DTO type

3. **Handle Response**
   - Success: Return decoded DTO
   - Failure: Throw NetworkError or APIError

4. **Map to Entity** (in Repository)
   - Convert DTO → Entity using Mapper
   - Return Domain Entity to Use Case

## Error Handling

### Network Errors

**Location**: `Package/RogerVoiceNetwork/Sources/RogerVoiceNetwork/Error/NetworkError.swift`

```swift
public enum NetworkError: Error {
    case invalidURL
    case missingClient
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case unknownError(Error)
}
```

### API Errors

**Location**: `Package/RogerVoiceNetwork/Sources/RogerVoiceNetwork/API/APIError.swift`

```swift
public enum APIError: Error {
    case invalidEndpoint
    case invalidDomain
    case requestBuildFailure
}
```

### Error Propagation

```
HTTPClient throws NetworkError
        ↓
RequestManager throws NetworkError
        ↓
DataSource throws NetworkError
        ↓
Repository throws NetworkError
        ↓
UseCase throws NetworkError
        ↓
ViewModel catches error
        ↓
ViewModel updates @Published error
        ↓
View displays error message
```

## Usage Examples

### Fetching Places

```swift
// In RemoteDatasource
public func fetchPlaces(region: String, query: String) async throws -> [PlaceDto] {
    let response: EmbeddedPlacesResponse = try await RequestManager.requestObject(
        endpoint: NavitiaEndpoint.places(region: region, query: query),
        for: NavitiaDomain.navitia
    )
    return response.places
}

// In PlaceRepository
public func fetchPlaces(region: String, query: String) async throws -> [PlaceEntity] {
    let dtos = try await remoteDatasource.fetchPlaces(region: region, query: query)
    return dtos.map { PlaceMapper.toEntity(from: $0) }
}

// In FetchPlaceUseCase
public func fetchPlaces(query: String) async throws -> [PlaceEntity] {
    try await repository.fetchPlaces(
        region: configuration.defaultRegion,
        query: query
    )
}

// In ViewModel
func fetchPlaces(query: String) async throws {
    self.places = try await fetchPlaceUseCase.fetchPlaces(query: query)
}
```

### Fetching Departures

```swift
// In RemoteDatasource
public func fetchPlaceDepartures(
    region: String,
    lineId: String,
    date: String
) async throws -> [DepartureDto] {
    let response: EmbeddedDeparturesResponse = try await RequestManager.requestObject(
        endpoint: NavitiaEndpoint.departures(region: region, lineId: lineId, date: date),
        for: NavitiaDomain.navitia
    )
    return response.departures
}

// In TimetableViewModel
func fetchDepartures() async throws {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "yyyyMMdd'T'HHmmss"
    let dateString = dateFormatter.string(from: Date())
    
    self.departures = try await fetchDeparturesUseCase.execute(
        lineId: line.id,
        date: dateString
    )
}
```

## API Rate Limits

Navitia API has rate limits (check your account tier):

- **Free Tier**: Limited requests per day
- **Premium**: Higher limits

**Recommendations**:
- Cache responses when possible
- Debounce search queries
- Handle 429 (Too Many Requests) errors gracefully

## Testing

### Mock Data Sources

For unit tests, create mock implementations:

```swift
class MockRemoteDataSource: RemoteDatasourceProtocol {
    var mockPlaces: [PlaceDto] = []
    var shouldThrowError = false
    
    func fetchPlaces(region: String, query: String) async throws -> [PlaceDto] {
        if shouldThrowError {
            throw NetworkError.invalidResponse
        }
        return mockPlaces
    }
}
```

### Integration Tests

Test real API calls in integration tests:

```swift
func testFetchPlacesIntegration() async throws {
    let datasource = RemoteDatasource()
    let places = try await datasource.fetchPlaces(region: "fr-idf", query: "Paris")
    XCTAssertFalse(places.isEmpty)
}
```

## Best Practices

1. **Never expose API keys in code**: Use Info.plist and build settings
2. **Handle errors gracefully**: Show user-friendly messages
3. **Log requests in DEBUG**: Use LogManager for debugging
4. **Use async/await**: Avoid callback hell
5. **Type-safe endpoints**: Enum-based endpoint definitions
6. **DTO separation**: Keep DTOs in Infrastructure layer only

## Security

### API Key Protection

- Store in Info.plist (injected from build settings)
- Never commit keys to version control
- Use `.gitignore` for secrets files
- Rotate keys if exposed

### HTTPS

All API calls use HTTPS. `NSAppTransportSecurity` in Info.plist allows arbitrary loads but should be restricted in production.

## Debugging

### Logging Network Requests

Enable logging in DEBUG builds:

```swift
#if DEBUG
    LogManager.log("Request: \(request)", type: .debug, category: .network)
    LogManager.log("Response: \(response)", type: .debug, category: .network)
#endif
```

### Common Issues

**Problem**: "Invalid API key"
**Solution**: Verify `ROGERVOICE_API_ACCESS_KEY` in build settings

**Problem**: "Region not found"
**Solution**: Check region string format (e.g., "fr-idf" not "france")

**Problem**: Decoding errors
**Solution**: Verify DTO matches API response structure

## Additional Resources

- [Navitia API Documentation](https://doc.navitia.io/)
- [Navitia Coverage](https://www.navitia.io/coverage)
- [API Explorer](https://canaltp.github.io/navitia-playground/)

---

For data model details, see [data-model.md](data-model.md).
For architecture overview, see [architecture.md](architecture.md).
