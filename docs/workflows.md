# Workflows Documentation

This document describes user workflows and developer workflows in the RogerVoice iOS application.

## User Workflows

### 1. Search for a Place

**Goal**: Find a transportation place (station, stop)

**Steps**:
1. Launch app → Places screen appears
2. Tap search bar at top
3. Type query (e.g., "Paris", "Gare du Nord")
4. Results appear in real-time below search bar
5. Scroll through results
6. Tap a place to view its lines

**Technical Flow**:
```
User types in search bar
    ↓
UISearchBar delegate (textDidChange)
    ↓
ViewModel.fetchPlaces(query) [debounced]
    ↓
FetchPlaceUseCase.fetchPlaces(query)
    ↓
API call to Navitia
    ↓
Response mapped to [PlaceEntity]
    ↓
ViewModel updates @Published places
    ↓
UICollectionView reloads with results
```

### 2. Add/Remove Favorites

**Goal**: Save frequently used places for quick access

**Steps**:
1. Search for a place (or view existing favorites)
2. Tap the star icon next to place name
3. Star fills → Place added to favorites
4. Tap filled star again → Place removed from favorites
5. Return to empty search → See favorites list

**Technical Flow**:
```
User taps favorite button
    ↓
Cell button action
    ↓
ViewController passes place to ViewModel
    ↓
ViewModel.updatePersistency(for: place)
    ↓
ToggleFavoritePlaceUseCase.execute(place)
    ↓
FavoritePlacesRepository.toggleFavorite(place)
    ↓
LocalDataSource persists to UserDefaults
    ↓
ViewModel updates favoritePlaceIds
    ↓
Cell updates star icon (filled/empty)
```

### 3. View Lines for a Place

**Goal**: See available transportation lines at a place

**Steps**:
1. From Places screen, tap a place
2. Lines screen appears (SwiftUI)
3. Scroll through list of lines
4. Each line shows:
   - Line number/code
   - Line name (origin → destination)
   - Line color
5. Tap a line to view timetable

**Technical Flow**:
```
User taps place
    ↓
Coordinator.showLines(for: place)
    ↓
LinesCoordinator creates LinesViewController
    ↓
LineViewModel extracts lines from place.stopArea.routes
    ↓
SwiftUI LineView displays list
    ↓
Observable updates trigger UI refresh
```

### 4. View Timetable

**Goal**: Check departure times for a line

**Steps**:
1. From Lines screen, tap a line
2. Timetable screen appears (SwiftUI)
3. Loading indicator shown while fetching
4. List of departures appears:
   - Destination
   - Departure time
5. Pull down to refresh
6. Navigate back to change line

**Technical Flow**:
```
User taps line
    ↓
Coordinator.showTimetable(for: line)
    ↓
TimetableCoordinator creates TimetableView
    ↓
TimetableViewModel.fetchDepartures() [on appear]
    ↓
FetchDeparturesUseCase.execute(lineId, date)
    ↓
API call to Navitia for departures
    ↓
Response mapped to [DepartureEntity]
    ↓
ViewModel updates departures property
    ↓
SwiftUI view observes change and displays list
```

### 5. Refresh Timetable

**Goal**: Get updated departure times

**Steps**:
1. On Timetable screen
2. Pull down from top of list
3. Loading indicator appears
4. New departures fetched
5. List updates with current times

**Technical Flow**:
```
User pulls to refresh
    ↓
SwiftUI .refreshable modifier triggers
    ↓
TimetableViewModel.fetchDeparturesFromPullDown()
    ↓
[Same as initial fetch]
    ↓
Updated departures displayed
```

## Developer Workflows

### 1. Adding a New Feature

**Goal**: Add a new feature following Clean Architecture

**Steps**:

#### Step 1: Define Domain Layer
1. Create entities in `Domain/Entities/`
2. Define repository protocol in `Domain/Repositories/`
3. Create use case in `Domain/UseCases/`

```swift
// Example: Add Weather Feature
// Domain/Entities/WeatherEntity.swift
public struct WeatherEntity: Codable, Hashable {
    public let temperature: Double
    public let condition: String
}

// Domain/Repositories/WeatherRepositoryProtocol.swift
public protocol WeatherRepositoryProtocol {
    func fetchWeather(city: String) async throws -> WeatherEntity
}

// Domain/UseCases/FetchWeatherUseCase.swift
public struct FetchWeatherUseCase: FetchWeatherUseCaseProtocol {
    let repository: WeatherRepositoryProtocol
    
    public func execute(city: String) async throws -> WeatherEntity {
        try await repository.fetchWeather(city: city)
    }
}
```

#### Step 2: Implement Infrastructure Layer
1. Create DTOs in `Infrastructure/Models/`
2. Create mapper in `Infrastructure/Mappers/`
3. Implement repository in `Infrastructure/Repositories/`

#### Step 3: Build Presentation Layer
1. Create ViewModel in `View/ViewModel/`
2. Create View (UIKit or SwiftUI) in `View/View/`
3. Create Coordinator in `Navigation/Coordinator/`

#### Step 4: Wire Up Dependency Injection
1. Add factory methods to `DIContainer` protocol
2. Implement factories in `DefaultDIContainer`

#### Step 5: Test
1. Write unit tests for Use Cases
2. Write tests for ViewModels
3. Test integration

### 2. Modifying Existing Feature

**Goal**: Change behavior of existing feature safely

**Steps**:
1. Identify the layer where change is needed
2. Modify appropriate component
3. Run existing tests
4. Add new tests if behavior changes
5. Verify UI still works

**Example: Change Default Region**
```swift
// In AppConfiguration.swift
public var defaultRegion: String {
    return "fr-sw"  // Changed from "fr-idf"
}
```

### 3. Adding a New API Endpoint

**Goal**: Integrate a new API endpoint

**Steps**:

#### Step 1: Define Endpoint
```swift
// In NavitiaEndpoint.swift
case traffic(region: String)

public var path: String {
    switch self {
    case .traffic(let region):
        return "coverage/\(region)/traffic_reports"
    }
}
```

#### Step 2: Create DTOs
```swift
// Infrastructure/Models/TrafficDto.swift
public struct TrafficDto: Decodable {
    public let severity: String
    public let message: String
}
```

#### Step 3: Add DataSource Method
```swift
// RemoteDatasource
public func fetchTraffic(region: String) async throws -> [TrafficDto] {
    let response: EmbeddedTrafficResponse = try await RequestManager.requestObject(
        endpoint: NavitiaEndpoint.traffic(region: region),
        for: NavitiaDomain.navitia
    )
    return response.trafficReports
}
```

#### Step 4: Create Mapper and Entity
```swift
// Create TrafficEntity
// Create TrafficMapper
// Map in Repository
```

### 4. Debugging Common Issues

#### Issue: Build Failures

**Problem**: Package resolution errors

**Solution**:
```bash
# In Xcode
File > Packages > Reset Package Caches
Product > Clean Build Folder (Cmd + Shift + K)
Product > Build (Cmd + B)
```

#### Issue: Runtime Crashes

**Problem**: API returns unexpected data

**Steps**:
1. Check Xcode console for errors
2. Look for decoding errors in logs
3. Verify DTO matches API response
4. Add optional properties if needed
5. Update mapper to handle nil values

**Debug Logging**:
```swift
#if DEBUG
    LogManager.log("API Response: \(data)", type: .debug, category: .network)
#endif
```

#### Issue: UI Not Updating

**Problem**: ViewModel changes don't reflect in UI

**Steps**:
1. Verify @Published property is updated
2. Check Combine subscriptions are active
3. Ensure updates happen on main thread
4. Verify view observes correct publisher

```swift
// Ensure main thread
Task { @MainActor in
    viewModel.places = newPlaces
}
```

### 5. Running Tests

**Goal**: Verify code correctness

**Unit Tests**:
```bash
# In Xcode
Cmd + U  # Run all tests

# Specific package
Product > Test (select scheme: RogerVoicePersistency)
```

**Command Line**:
```bash
# All tests
xcodebuild test -project RogerVoiceTest.xcodeproj -scheme RogerVoiceTest

# Specific test
xcodebuild test -project RogerVoiceTest.xcodeproj -scheme RogerVoicePersistency
```

### 6. Code Review Checklist

Before submitting changes:

- [ ] Follows Clean Architecture boundaries
- [ ] Uses dependency injection (no hardcoded dependencies)
- [ ] Includes unit tests for business logic
- [ ] Uses appropriate error handling
- [ ] Logs errors in DEBUG mode
- [ ] UI updates on main thread
- [ ] No force unwrapping (!)
- [ ] Documentation comments for public APIs
- [ ] Follows Swift naming conventions
- [ ] No compiler warnings

### 7. Release Workflow

**Goal**: Prepare app for release

**Steps**:
1. Update version number in project settings
2. Run all tests (Cmd + U)
3. Build for release (Archive)
4. Test on physical device
5. Verify API keys are configured
6. Check crashlytics/analytics setup
7. Submit to TestFlight
8. Beta test
9. Submit to App Store

## Common Tasks

### Add a New Color

```swift
// 1. Add to Colors.xcassets
// 2. Use in code
.background(Color.appNewColor)  // SwiftUI
view.backgroundColor = .appNewColor  // UIKit
```

### Add a New Localized String

```swift
// 1. Add to Localizable.xcstrings
{
  "NewKey": {
    "extractionState": "manual",
    "localizations": {
      "en": { "stringUnit": { "value": "English Text" } },
      "fr": { "stringUnit": { "value": "Texte Français" } }
    }
  }
}

// 2. Use in code
String(localized: "NewKey")  // Swift
```

### Add a New Font Style

```swift
// In UIKitTypography
public static let newStyle = TextStyle(
    font: .poppinsMedium(size: 16),
    color: .label
)

// In SwiftUITypography
public static let newStyle = TextStyle(
    font: .poppinsMedium(size: 16),
    color: .primary
)
```

## Best Practices

### Code Organization

1. **Use MARK comments**:
```swift
// MARK: - Properties
// MARK: - Initialization
// MARK: - Public Methods
// MARK: - Private Methods
```

2. **Group related functionality**:
```swift
extension PlacesViewModel {
    // MARK: Persistency
    private func persistedPlaces() -> [PlaceEntity] { }
}
```

3. **Keep files small**: < 300 lines preferred

### Naming Conventions

- **Protocols**: End with `Protocol` (e.g., `PlaceRepositoryProtocol`)
- **Use Cases**: Action + `UseCase` (e.g., `FetchPlaceUseCase`)
- **ViewModels**: Feature + `ViewModel` (e.g., `PlacesViewModel`)
- **Entities**: Noun + `Entity` (e.g., `PlaceEntity`)
- **DTOs**: Noun + `Dto` (e.g., `PlaceDto`)

### Error Handling

```swift
// Always use do-catch for async throws
do {
    try await viewModel.fetchPlaces(query: query)
} catch {
    #if DEBUG
        LogManager.log("Error: \(error)", type: .error, category: .ui)
    #endif
    // Show user-friendly error
}
```

### Async/Await

```swift
// Mark functions async when they await
func fetchData() async throws {
    let data = try await repository.fetch()
}

// Call async functions in Task
Task {
    await fetchData()
}
```

## Troubleshooting Workflows

### Simulator Issues

**Problem**: Simulator not appearing

```bash
# Reset simulators
xcrun simctl erase all

# Restart Xcode
killall Xcode
open -a Xcode
```

### Git Workflows

**Create Feature Branch**:
```bash
git checkout develop
git pull origin develop
git checkout -b feature/my-feature
# ... make changes ...
git add .
git commit -m "Add my feature"
git push origin feature/my-feature
```

**Update from Develop**:
```bash
git checkout develop
git pull origin develop
git checkout feature/my-feature
git rebase develop
```

## Summary

This documentation covers:

✅ **User Workflows**: How end users interact with the app
✅ **Developer Workflows**: How to develop new features
✅ **Common Tasks**: Quick reference for frequent operations
✅ **Best Practices**: Code standards and conventions
✅ **Troubleshooting**: Solutions to common problems

For technical details:
- [Architecture](architecture.md) - System design
- [Modules](modules.md) - Component details
- [API](api.md) - API integration
- [Data Model](data-model.md) - Entity relationships

---

**Happy Coding!** 🚀
