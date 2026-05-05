# Dependencies

## External Dependencies

### Swift Package Manager (SPM)

The project uses Swift Package Manager for dependency management. All dependencies are internal Swift packages located in the `/Package` directory.

**Advantages**:
- Native to Xcode and Swift
- No external dependency managers (CocoaPods, Carthage)
- Clear dependency graph
- Modular architecture support
- Fast build times

## Internal Package Dependencies

### Dependency Graph

```mermaid
graph TB
    APP[RogerVoiceTest App] --> NET[RogerVoiceNetwork]
    APP --> FOUND[RogerVoiceFoundation]
    APP --> PERSIST[RogerVoicePersistency]
    
    NET --> FOUND
    PERSIST --> FOUND
    
    style APP fill:#e1f5ff
    style FOUND fill:#fff4e1
    style NET fill:#e8f5e9
    style PERSIST fill:#f3e5f5
```

### 1. RogerVoiceFoundation

**Location**: `/Package/RogerVoiceFoundation`

**Version**: Managed by Swift Package Manager

**Purpose**: Foundation utilities and common functionality shared across all modules

**Exports**:
- **Extensions**:
  - `Color+Extension`: SwiftUI color utilities
  - `Date+Extension`: Date formatting and manipulation
  - `String+Extension`: String utilities
  - `View+Extension`: SwiftUI view modifiers
  - `Text+Extension`: SwiftUI text styling
  - `TextField+Extension`: TextField enhancements
  - `UILabel+Extension`: UIKit label utilities
  - `NotificationCenter+Extension`: Notification helpers
  - `NotificationName+Extension`: Custom notification names

- **UI Components**:
  - `SearchTextField`: Customizable search input field
  - `TableViewCustomDataSource`: Generic table view data source
  - `TableViewCustomDelegate`: Generic table view delegate

- **Logging**:
  - `LogManager`: Centralized logging system
  - `ProcessInfoKeys`: Environment configuration keys

- **Typography**:
  - `CustomFont`: Font loading and management
  - `TextStyle`: Predefined text styles
  - `DesignSystemFontModifier`: SwiftUI font modifier

- **Protocols**:
  - `Errorable`: Error handling protocol
  - `Fontable`: Font configuration protocol

- **Helpers**:
  - `BundleHelper`: Bundle resource access
  - `DateFormatter`: Custom date formatters

- **Enums**:
  - `FrameAlignment`: View alignment options

**Platform Support**: iOS 18+

**Swift Version**: 5.9+

**Dependencies**: None (base package)

### 2. RogerVoiceNetwork

**Location**: `/Package/RogerVoiceNetwork`

**Version**: Managed by Swift Package Manager

**Purpose**: Networking layer abstraction and HTTP client

**Exports**:
- **HTTP Layer**:
  - `HTTPClient`: Async/await HTTP client
  - `HTTPClientable`: HTTP client protocol
  - `HTTPMethod`: HTTP method enum (GET, POST, PUT, DELETE)
  - `HTTPHeaderField`: Standard header fields
  - `HTTPContentType`: Content type definitions

- **API Abstractions**:
  - `APIDomainable`: API domain protocol
  - `APIEndpointable`: API endpoint protocol
  - `APIPathComponentable`: Dynamic path component protocol

- **Request Management**:
  - `RequestManager`: URLRequest builder
  - `RequestScheme`: URL scheme enum (https, http)

- **Error Handling**:
  - `NetworkError`: Network-specific errors
  - `APIError`: API response errors

- **Configuration**:
  - `NetworkConfiguration`: Network settings

**Platform Support**: iOS 18+

**Swift Version**: 5.9+

**Dependencies**: 
- `RogerVoiceFoundation` (for logging and utilities)

**Key Features**:
- Generic async/await networking
- Automatic JSON decoding
- HTTP status code validation
- Protocol-based design for testability
- Combine integration for reactive streams

### 3. RogerVoicePersistency

**Location**: `/Package/RogerVoicePersistency`

**Version**: Managed by Swift Package Manager

**Purpose**: Local data persistence abstraction

**Exports**:
- **Persistence**:
  - `PersistencyManager`: Generic CRUD operations
  - `PersistencyType`: Storage key definitions
  - `PersistencyAction`: CRUD action enum (read, write, delete)
  - `PersistencyError`: Persistence-specific errors

- **UserDefaults Integration**:
  - `UserDefault+Extension`: Type-safe UserDefaults access
  - `UserDefaultsItemable`: UserDefaults key protocol

**Platform Support**: iOS 18+

**Swift Version**: 5.9+

**Dependencies**: 
- `RogerVoiceFoundation` (for logging)

**Key Features**:
- Generic support for any `Codable & Hashable` type
- Thread-safe operations (concurrent dispatch queue)
- Automatic JSON encoding/decoding
- Set-based storage for uniqueness
- Debug logging for troubleshooting

**Storage Backend**: UserDefaults (suitable for lightweight data like favorites)

## Apple Framework Dependencies

### Foundation
**Usage**: Core types, networking, data encoding

**Key APIs**:
- `URLSession`: HTTP networking
- `JSONDecoder/JSONEncoder`: JSON serialization
- `UserDefaults`: Local storage
- `Bundle`: Resource access
- `NotificationCenter`: Event broadcasting

### UIKit
**Usage**: Traditional iOS UI framework

**Key APIs**:
- `UIViewController`: View controller base
- `UITableView`: List displays
- `UICollectionView`: Grid layouts
- `UINavigationController`: Navigation stack
- `UIHostingController`: SwiftUI embedding
- `UILabel`, `UITextField`: UI components

**Screens Using UIKit**:
- Places screen (with compositional layout and table view alternatives)

### SwiftUI
**Usage**: Modern declarative UI framework

**Key APIs**:
- `View`: Base view protocol
- `List`: Scrollable lists
- `NavigationView`: Navigation
- `@Observable`: State management
- `@Published`: Reactive properties (via Combine)

**Screens Using SwiftUI**:
- Lines screen (embedded in UIHostingController)
- Timetable screen (pure SwiftUI)

### Combine
**Usage**: Reactive programming for UIKit

**Key APIs**:
- `@Published`: Property wrappers for reactive state
- `AnyPublisher`: Type-erased publisher
- `Cancellable`: Subscription management
- `.sink()`: Subscribe to value changes
- `.assign(to:)`: Bind to properties

**Use Cases**:
- ViewModel state management
- Search text debouncing (potential)
- API response handling

### Observation (Swift)
**Usage**: State management for SwiftUI

**Key APIs**:
- `@Observable` macro: Mark classes as observable
- Automatic view updates on property changes
- Replaces `ObservableObject` and `@StateObject`

**Use Cases**:
- SwiftUI ViewModels (LinesViewModel, TimeTableViewModel)

### Concurrency (Swift)
**Usage**: Modern async/await concurrency

**Key APIs**:
- `async/await`: Asynchronous code
- `Task`: Concurrent work units
- `@MainActor`: Main thread execution
- `Sendable`: Thread-safe types

**Use Cases**:
- API calls
- Background data processing
- Thread-safe entity passing

## External API Dependencies

### Navitia API

**Provider**: Navitia (Hove)

**Documentation**: https://doc.navitia.io

**Purpose**: Public transportation data for France

**Authentication**: API key via HTTP Basic Auth

**Endpoints Used**:
1. `/v1/coverage/{region}/places` - Place search
2. `/v1/coverage/{region}/stop_areas/{id}/departures` - Departure times

**Data Provided**:
- Transportation places (stations, stops)
- Line information (metro, bus, RER, tram)
- Real-time departure schedules
- Route and direction data
- Stop area details

**Rate Limiting**: Subject to Navitia API limits (check documentation)

**Failover**: No fallback API configured

**Configuration**:
- Host: Configured via `NAVITIA_API_HOST_NAME` in Info.plist
- API Key: Configured via `ROGERVOICE_API_ACCESS_KEY` in Info.plist

## Build Dependencies

### Xcode
**Version**: 16+

**Required For**:
- Swift 6.0 compilation
- iOS 18 SDK
- SwiftUI features
- Observation framework

### Swift
**Version**: 6.0 (with 5.9 language mode)

**Language Features Used**:
- Async/await
- Actors (implicit via @MainActor)
- Sendable protocol
- @Observable macro
- Result builders (SwiftUI)
- Property wrappers

### iOS SDK
**Minimum Version**: iOS 18.0

**Reason for Requirement**:
- Latest SwiftUI APIs
- Observation framework
- Modern Combine features
- UIHostingController improvements

**Deployment Target**: iOS 18.0+

## Development Tool Dependencies

### No External Tools Required

**Build Process**:
1. Open `RogerVoiceTest.xcodeproj` in Xcode
2. Select target device/simulator
3. Build and run (⌘R)

**No Need For**:
- CocoaPods installation
- Carthage setup
- npm/yarn (except for infrastructure/CDK)
- Ruby gems
- Shell scripts for dependency management

## Testing Dependencies

### XCTest Framework
**Built into Xcode**

**Test Targets**:
- `RogerVoiceTestTests`: Unit tests for app
- `RogerVoiceTestUITests`: UI tests for app
- `RogerVoiceNetworkTests`: Unit tests for network package
- `RogerVoicePersistencyTests`: Unit tests for persistency package (implemented)
- `RogerVoiceFoundationTests`: Unit tests for foundation package

**Current Test Coverage**:
- Comprehensive: `RogerVoicePersistency` package
- Minimal: Other areas (opportunity for expansion)

## Configuration Dependencies

### Info.plist Configuration

**Required Keys**:
- `NAVITIA_API_HOST_NAME`: API endpoint
- `ROGERVOICE_API_ACCESS_KEY`: Authentication token
- `UIAppFonts`: Custom font registration
- `UIApplicationSceneManifest`: Scene configuration
- `NSAppTransportSecurity`: Allow non-HTTPS (if needed)

**Font Files**:
- Poppins-Regular.ttf
- Poppins-Medium.ttf
- Poppins-Bold.ttf

**Asset Catalogs**:
- `Assets.xcassets`: Images and app icon
- `Colors.xcassets`: Semantic color palette

## Infrastructure Dependencies (Non-iOS)

### AWS CDK (Cloud Development Kit)

**Location**: `/infrastructure/cdk`

**Purpose**: Cloud infrastructure as code (not part of iOS app)

**Dependencies** (via npm):
- AWS CDK libraries
- TypeScript
- Node.js

**Note**: Infrastructure code is separate from iOS application and not required for app development

### Python (Lambda Functions)

**Location**: `/build/webhook_handler`

**Purpose**: Serverless functions (not part of iOS app)

**Dependencies**:
- boto3 (AWS SDK)
- botocore

**Note**: Build artifacts, not source code

## Dependency Management Best Practices

### Version Pinning
- **SPM Packages**: Use path-based dependencies (local packages)
- **Platform SDKs**: Minimum deployment target iOS 18

### Dependency Updates
- **Internal Packages**: Updated manually as part of monorepo
- **Apple Frameworks**: Updated with Xcode/iOS SDK updates
- **Navitia API**: Monitor API changes and version updates

### Security Considerations
- **API Keys**: Never commit to version control
- **Environment Variables**: Use Xcode build configurations
- **Sensitive Data**: Store in Keychain (if needed beyond UserDefaults)

### Modularity Benefits
- **Compilation**: Incremental builds with SPM
- **Testing**: Test packages independently
- **Reusability**: Packages can be extracted to separate repos
- **Clarity**: Clear dependency boundaries

## Potential Future Dependencies

### Considerations for Production

**Networking**:
- Alamofire (if more advanced networking needed)
- Moya (for API abstraction layer)

**Persistence**:
- Core Data (for complex data models)
- Realm (for mobile database)
- SQLite (for relational data)

**UI/UX**:
- Lottie (for animations)
- SkeletonView (for loading states)

**Analytics**:
- Firebase Analytics
- Mixpanel

**Crash Reporting**:
- Crashlytics
- Sentry

**Testing**:
- Quick/Nimble (BDD testing)
- OHHTTPStubs (network mocking)

**Currently**: Project intentionally kept lean with native dependencies only
