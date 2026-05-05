# Workflows and Processes

## User Workflows

### 1. Place Search Workflow

**User Goal**: Find a public transportation location

```mermaid
sequenceDiagram
    actor User
    participant PlacesView
    participant PlacesViewModel
    participant FetchPlaceUseCase
    participant PlaceRepository
    participant NavitiaAPI
    
    User->>PlacesView: Enter search text
    PlacesView->>PlacesViewModel: searchPlaces(query: "chatelet")
    PlacesViewModel->>PlacesViewModel: Set isLoading = true
    PlacesViewModel->>FetchPlaceUseCase: fetchPlaces(query)
    FetchPlaceUseCase->>PlaceRepository: fetchPlaces(region: "fr-idf", query)
    PlaceRepository->>NavitiaAPI: GET /places?q=chatelet
    NavitiaAPI-->>PlaceRepository: JSON Response (PlacesDto)
    PlaceRepository->>PlaceRepository: Map DTOs to Entities
    PlaceRepository-->>FetchPlaceUseCase: [PlaceEntity]
    FetchPlaceUseCase-->>PlacesViewModel: [PlaceEntity]
    PlacesViewModel->>PlacesViewModel: Update searchedPlaces
    PlacesViewModel->>PlacesViewModel: Set isLoading = false
    PlacesViewModel-->>PlacesView: Publish state change
    PlacesView->>PlacesView: Reload collection/table view
    PlacesView-->>User: Display search results
```

**Steps**:
1. User enters text in search field
2. ViewModel debounces input and calls use case
3. Use case retrieves default region from config
4. Repository builds API request and fetches data
5. DTOs mapped to entities with default isFavorite = false
6. ViewModel updates published state
7. View automatically reloads (Combine/Observable)

**Error Handling**:
- Network errors: Display error message
- Empty results: Show "No results found"
- Invalid query: Clear previous results

### 2. Favorite Toggle Workflow

**User Goal**: Save or remove a favorite place

```mermaid
sequenceDiagram
    actor User
    participant PlacesView
    participant PlacesViewModel
    participant ToggleFavoriteUseCase
    participant FavoritePlacesRepository
    participant PersistencyManager
    participant UserDefaults
    
    User->>PlacesView: Tap favorite star icon
    PlacesView->>PlacesViewModel: toggleFavorite(place)
    PlacesViewModel->>ToggleFavoriteUseCase: toggle(place)
    ToggleFavoriteUseCase->>FavoritePlacesRepository: toggleFavorite(place)
    FavoritePlacesRepository->>PersistencyManager: objectPersistency(place, action: .write/.delete)
    PersistencyManager->>PersistencyManager: Read current Set<PlaceEntity>
    PersistencyManager->>PersistencyManager: Insert or Remove place
    PersistencyManager->>PersistencyManager: Encode updated Set to JSON
    PersistencyManager->>UserDefaults: Store JSON data
    UserDefaults-->>PersistencyManager: Success
    PersistencyManager-->>FavoritePlacesRepository: Updated Set<PlaceEntity>
    FavoritePlacesRepository-->>ToggleFavoriteUseCase: Success
    ToggleFavoriteUseCase-->>PlacesViewModel: Updated favorites
    PlacesViewModel->>PlacesViewModel: Update favoritePlaces Set
    PlacesViewModel-->>PlacesView: Publish state change
    PlacesView->>PlacesView: Update favorite icon (filled/unfilled star)
    PlacesView-->>User: Visual feedback
```

**Steps**:
1. User taps star icon on place cell
2. ViewModel delegates to ToggleFavoriteUseCase
3. Repository checks current favorite status
4. PersistencyManager performs thread-safe read-modify-write
5. Updated Set encoded and stored in UserDefaults
6. ViewModel receives updated favorites set
7. UI updates icon state

**Persistence Logic**:
- If place exists in favorites → Remove (action: .delete)
- If place doesn't exist → Add (action: .write)
- Set<PlaceEntity> ensures uniqueness

### 3. Navigate to Lines Workflow

**User Goal**: View available transportation lines at a place

```mermaid
sequenceDiagram
    actor User
    participant PlacesVC
    participant PlacesCoordinator
    participant DIContainer
    participant LinesCoordinator
    participant LinesHostingController
    participant LinesViewModel
    
    User->>PlacesVC: Tap place cell
    PlacesVC->>PlacesCoordinator: showLines(for: place)
    PlacesCoordinator->>DIContainer: makeLinesCoordinator(nav)
    DIContainer-->>PlacesCoordinator: LinesCoordinator
    PlacesCoordinator->>LinesCoordinator: start(with: place)
    LinesCoordinator->>DIContainer: makeLinesViewController(place)
    DIContainer->>DIContainer: makeLinesViewModel(place)
    DIContainer->>LinesViewModel: init(place: place)
    LinesViewModel->>LinesViewModel: computeLines() from place.stopArea
    DIContainer->>LinesHostingController: init(rootView: LineView(viewModel))
    DIContainer-->>LinesCoordinator: LinesHostingController
    LinesCoordinator->>LinesCoordinator: Push to navigation stack
    LinesHostingController-->>User: Display lines screen
```

**Steps**:
1. User taps place in search results or favorites
2. PlacesCoordinator creates LinesCoordinator via DI
3. LinesViewModel extracts lines from place's stop area
4. SwiftUI view embedded in UIHostingController
5. Controller pushed onto navigation stack
6. Lines displayed with mode icons (metro/bus/RER)

**Data Extraction**:
- Lines already present in PlaceEntity.stopArea.lines
- No additional API call needed
- ViewModel filters and organizes lines

### 4. View Timetable Workflow

**User Goal**: Check departure times for a specific line

```mermaid
sequenceDiagram
    actor User
    participant LinesView
    participant LinesCoordinator
    participant TimetableCoordinator
    participant DIContainer
    participant TimetableViewModel
    participant FetchDeparturesUseCase
    participant PlaceRepository
    participant NavitiaAPI
    
    User->>LinesView: Tap line (e.g., "RER A")
    LinesView->>LinesCoordinator: showTimetable(for: line)
    LinesCoordinator->>DIContainer: makeTimetableCoordinator(nav)
    DIContainer-->>LinesCoordinator: TimetableCoordinator
    LinesCoordinator->>TimetableCoordinator: start(with: line)
    TimetableCoordinator->>DIContainer: makeTimetableViewController(line)
    DIContainer->>TimetableViewModel: init(line, fetchDeparturesUseCase)
    DIContainer->>TimetableCoordinator: UIHostingController<TimeTableView>
    TimetableCoordinator->>TimetableCoordinator: Push to navigation stack
    
    TimetableViewModel->>TimetableViewModel: Set isLoading = true
    TimetableViewModel->>FetchDeparturesUseCase: fetchDepartures(for: line, from: place)
    FetchDeparturesUseCase->>PlaceRepository: fetchDepartures(stopAreaId, lineCode)
    PlaceRepository->>NavitiaAPI: GET /stop_areas/{id}/departures
    NavitiaAPI-->>PlaceRepository: JSON Response (DeparturesDto)
    PlaceRepository->>PlaceRepository: Map DTOs to Entities
    PlaceRepository-->>FetchDeparturesUseCase: [DepartureEntity]
    FetchDeparturesUseCase-->>TimetableViewModel: [DepartureEntity]
    TimetableViewModel->>TimetableViewModel: Update departures
    TimetableViewModel->>TimetableViewModel: Set isLoading = false
    TimetableViewModel-->>LinesView: Publish state change
    LinesView-->>User: Display departure times
```

**Steps**:
1. User selects line from lines list
2. Coordinator navigates to timetable screen
3. ViewModel automatically fetches departures on init
4. API call retrieves real-time departure data
5. Departures displayed with times and destinations
6. SwiftUI view observes ViewModel state

**Display Format**:
- Line name and color badge
- Departure time (formatted)
- Direction/destination
- Route information

## Application Lifecycle Workflows

### App Launch Flow

```mermaid
graph TB
    APP_DELEGATE[AppDelegate] --> SCENE_DELEGATE[SceneDelegate]
    SCENE_DELEGATE --> WINDOW[UIWindow]
    SCENE_DELEGATE --> DI_CONTAINER[DIContainer]
    DI_CONTAINER --> NAV_CONTROLLER[NavigationController]
    DI_CONTAINER --> PLACES_COORD[PlacesCoordinator]
    PLACES_COORD --> PLACES_VC[PlacesViewController]
    PLACES_VC --> PLACES_VM[PlacesViewModel]
    PLACES_VM --> LOAD_FAV[Load Favorites]
    NAV_CONTROLLER --> WINDOW
    PLACES_VC --> NAV_CONTROLLER
```

**Initialization Sequence**:
1. `AppDelegate`: Configure appearance, log
 settings
2. `SceneDelegate.willConnectTo`: Create window and scene
3. Create `DefaultDIContainer` instance
4. Create `NavigationController` (custom with appearance)
5. Create `PlacesCoordinator` via DI container
6. Coordinator creates `PlacesViewController`
7. ViewModel loads favorites from UserDefaults
8. Set navigation controller as window's root
9. Make window key and visible

### Configuration Loading Flow

```mermaid
sequenceDiagram
    participant App
    participant AppConfiguration
    participant InfoPlist
    participant Defaults
    
    App->>AppConfiguration: Initialize
    AppConfiguration->>InfoPlist: Read "DefaultRegion"
    alt Region found
        InfoPlist-->>AppConfiguration: "fr-idf"
    else Region not found
        AppConfiguration->>Defaults: Use fallback
        Defaults-->>AppConfiguration: "fr-idf"
    end
    AppConfiguration-->>App: Configuration ready
```

**Configuration Sources**:
1. Info.plist (build-time configuration)
2. Environment variables (for CI/CD)
3. Hardcoded defaults (fallback)

**Configurable Values**:
- `NAVITIA_API_HOST_NAME`: API base URL
- `ROGERVOICE_API_ACCESS_KEY`: API authentication
- `DefaultRegion`: Default API region

## Development Workflows

### Adding a New Feature Module

**Process**:
1. **Create Domain Layer**:
   - Define entities in `Domain/Entities/`
   - Create repository protocols in `Domain/Repositories/`
   - Implement use cases in `Domain/UseCases/`

2. **Create Infrastructure Layer**:
   - Define DTOs in `Infrastructure/Models/`
   - Create mappers in `Infrastructure/Mappers/`
   - Implement repositories in `Infrastructure/Repositories/`
   - Add data sources if needed

3. **Create Presentation Layer**:
   - Build ViewModels in `View/ViewModel/`
   - Create Views/ViewControllers in `View/Controller/` or `View/View/`
   - Add subviews in `View/SubViews/`

4. **Create Coordinator**:
   - Implement coordinator protocol in `Navigation/Coordinator/`
   - Define navigation methods

5. **Update DI Container**:
   - Add factory methods for new components
   - Wire up dependencies

6. **Add Tests**:
   - Unit test use cases
   - Test repository implementations
   - Test ViewModel logic

### API Integration Workflow

**Adding a New API Endpoint**:

```mermaid
graph LR
    A[Define Endpoint] --> B[Create DTOs]
    B --> C[Add Mapper]
    C --> D[Update Repository]
    D --> E[Create Use Case]
    E --> F[Update ViewModel]
```

**Steps**:
1. Add case to `NavitiaEndpoint` enum
2. Define response DTOs matching API structure
3. Create mapper functions (DTO → Entity)
4. Add repository method using `RemoteDatasource`
5. Create use case that calls repository
6. Inject use case into ViewModel
7. Call from presentation layer

### Persistence Workflow

**Adding New Persistent Data Type**:

1. Add case to `PersistencyType` enum:
```swift
enum PersistencyType {
    case favoritePlaces
    case recentSearches  // New type
    
    var userDefaultsItem: UserDefaultsItem {
        switch self {
        case .recentSearches:
            return UserDefaultsItem(key: "recent_searches")
        // ...
        }
    }
}
```

2. Ensure entity conforms to `Codable & Hashable`

3. Create repository with LocalDataSource:
```swift
class RecentSearchesRepository {
    let localDataSource: LocalDataSourceProtocol
    
    func save(search: SearchEntity) throws {
        try localDataSource.write(search)
    }
}
```

4. No changes needed to `PersistencyManager` (generic)

## Error Handling Workflows

### Network Error Flow

```mermaid
graph TB
    REQUEST[Make API Request] --> RESPONSE{Response?}
    RESPONSE -->|Success 200| DECODE[Decode JSON]
    RESPONSE -->|Error 4xx/5xx| API_ERROR[Throw NetworkError.api]
    RESPONSE -->|Network Failure| NET_ERROR[Throw NetworkError.badResponse]
    DECODE -->|Success| ENTITY[Return Entities]
    DECODE -->|Failure| DECODE_ERROR[Throw DecodingError]
    
    API_ERROR --> VM[ViewModel]
    NET_ERROR --> VM
    DECODE_ERROR --> VM
    VM --> VIEW[Present Error to User]
```

**Error Categories**:
- **Network Errors**: Connection issues, timeouts
- **API Errors**: 4xx/5xx status codes with error messages
- **Decoding Errors**: Invalid JSON structure
- **Persistence Errors**: Storage failures

**User-Facing Error Presentation**:
- Alert dialogs for critical errors
- Inline messages for validation errors
- Retry buttons for transient failures
- Offline mode indicators

### Logging Workflow

**Debug Logging**:

```swift
#if DEBUG
LogManager.log("Fetching places for query: \(query)", 
               type: .debug, 
               category: .network)
#endif
```

**Log Categories**:
- `.network`: API requests/responses
- `.persistency`: Storage operations
- `.ui`: User interface events
- `.error`: Error conditions

**Production Logging**:
- Only error-level logs
- No sensitive data (API keys, user info)
- Crash reporting integration ready

## Testing Workflows

### Unit Test Workflow

**Test Structure**:
```swift
class PersistencyManagerTests: XCTestCase {
    var sut: PersistencyManager!
    
    override func setUp() {
        super.setUp()
        sut = PersistencyManager()
    }
    
    func testPersistObject_WhenNewObject_AddsToStorage() {
        // Arrange
        let place = PlaceEntity(...)
        
        // Act
        let result = try sut.persist(object: place, type: .favoritePlaces, action: .write)
        
        // Assert
        XCTAssertTrue(result.contains(place))
    }
}
```

**Test Coverage Focus**:
- Critical business logic (Use Cases)
- Data persistence operations
- DTO to Entity mapping
- Error handling scenarios

### UI Testing Approach

**Potential UI Tests** (not currently implemented):
- Search flow end-to-end
- Favorite toggle interaction
- Navigation between screens
- Error state display

## Performance Optimization Workflows

### Network Request Optimization

**Strategies**:
- Debounce search input (prevent excessive API calls)
- Cache recent API responses (if implemented)
- Cancel in-flight requests on new search
- Use background threads for JSON decoding

### UI Performance

**Optimizations**:
- Programmatic UI (no Storyboard loading)
- Lazy loading of cells
- Reusable cell identifiers
- Efficient collection view layouts (compositional layout)
- Minimal view hierarchy depth

### Persistence Performance

**Optimizations**:
- Thread-safe concurrent queue for UserDefaults
- Batch operations for multiple updates
- Set-based storage for O(1) lookups
- JSON encoding/decoding on background threads
