# Dependencies Documentation

This document lists and explains all dependencies used in the RogerVoice iOS application.

## Overview

The project uses a minimal dependency approach with mostly **local Swift Packages** and **Apple frameworks**.

## Dependency Philosophy

- **Prefer Apple Frameworks**: Use built-in frameworks when possible
- **Local Packages**: Custom packages for reusable components
- **No Third-Party Dependencies**: Zero external package dependencies
- **Full Control**: Own all code for maintainability and security

## Apple Frameworks

### Foundation
**Purpose**: Core utilities and data types

**Usage**:
- URLSession for networking
- JSON encoding/decoding
- Date formatting
- UserDefaults for persistence

**Location**: System framework

### UIKit
**Purpose**: UI framework for iOS applications

**Usage**:
- UIViewController for screens
- UICollectionView with Compositional Layout
- UINavigationController for navigation
- Programmatic UI (no Storyboards)

**Location**: System framework

### SwiftUI
**Purpose**: Declarative UI framework

**Usage**:
- LineView (Lines screen)
- TimetableView (Timetable screen)
- UIHostingController for bridging to UIKit

**Location**: System framework

### Combine
**Purpose**: Reactive programming framework

**Usage**:
- @Published properties in ViewModels
- Publishers for data binding
- Sink subscribers in UIKit ViewControllers
- Reactive UI updates

**Example**:
```swift
viewModel.placesPublisher
    .receive(on: DispatchQueue.main)
    .sink { [weak self] places in
        self?.updateUI(with: places)
    }
    .store(in: &cancellables)
```

**Location**: System framework

### Observation
**Purpose**: SwiftUI state management (iOS 17+)

**Usage**:
- @Observable macro for ViewModels
- Automatic view updates in SwiftUI

**Example**:
```swift
@Observable
public class LinesViewModel {
    public var lines: [LineEntity] = []
}
```

**Location**: System framework (Swift standard library)

## Local Swift Packages

These packages are located in the `Package/` directory and are part of the repository.

### RogerVoiceNetwork

**Location**: `Package/RogerVoiceNetwork/`

**Purpose**: Generic networking layer for API communication

**Version**: Local package (no version)

**Components**:
- HTTPClient: URLSession wrapper with async/await
- RequestManager: Request building and execution
- API Protocols: Generic endpoint/domain abstractions
- Error Types: NetworkError, APIError

**Why Created**:
- Reusable across projects
- Type-safe API definitions
- Testable networking layer
- Separation of concerns

**Dependencies**: Foundation, RogerVoiceFoundation (for logging)

### RogerVoicePersistency

**Location**: `Package/RogerVoicePersistency/`

**Purpose**: Generic persistence layer for UserDefaults

**Version**: Local package (no version)

**Components**:
- PersistencyManager: Generic CRUD for Codable objects
- PersistencyType: Enumeration of storage keys
- PersistencyAction: Read/Write/Delete operations
- Error Types: PersistencyError

**Why Created**:
- Type-safe UserDefaults operations
- Generic approach for any Codable type
- Maintains uniqueness with Set
- Well-tested (unit tests included)

**Dependencies**: Foundation, RogerVoiceFoundation (for logging)

**Testing**: Comprehensive unit tests in `Tests/`

### RogerVoiceFoundation

**Location**: `Package/RogerVoiceFoundation/`

**Purpose**: Common utilities, extensions, and UI components

**Version**: Local package (no version)

**Components**:
- LogManager: Centralized logging system
- Typography: Design system for text styles
- SearchTextField: Custom UI component
- Extensions: Font, color utilities
- Type Aliases: Common type definitions

**Why Created**:
- Shared utilities across app and packages
- Design system centralization
- Logging infrastructure
- Reusable UI components

**Dependencies**: Foundation, UIKit, SwiftUI

## Package Dependency Graph

```
RogerVoiceTest (Main App)
    ├── RogerVoiceNetwork
    │   └── RogerVoiceFoundation
    ├── RogerVoicePersistency
    │   └── RogerVoiceFoundation
    └── RogerVoiceFoundation
```

## Why No External Dependencies?

### Advantages

1. **Full Control**: Own all code, no surprises from updates
2. **Security**: No third-party vulnerabilities
3. **Build Speed**: No dependency resolution overhead
4. **Learning**: Demonstrates ability to build from scratch
5. **Maintenance**: No deprecation issues from external libraries

### Trade-offs

- **Development Time**: More initial implementation work
- **Feature Set**: Fewer pre-built features
- **Community Support**: No community-maintained libraries

For this project, the trade-offs are acceptable given:
- Simple networking needs (URLSession is sufficient)
- Basic persistence (UserDefaults is sufficient)
- Educational purpose (demonstrates skills)

## Font Dependencies

### Poppins Font Family

**Files**:
- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-Bold.ttf`

**Location**: `RogerVoiceTest/Fonts/`

**Purpose**: Custom typography for brand consistency

**Registration**: Listed in Info.plist `UIAppFonts`

**Usage**:
```swift
// UIKit
label.font = UIKitTypography.primaryTitle.font  // Uses Poppins-Bold

// SwiftUI
Text("Title").textStyle(SwiftUITypography.primaryTitle)  // Uses Poppins-Bold
```

## API Dependencies

### Navitia API

**Provider**: Navitia (public transportation data)

**Authentication**: API key

**Endpoint**: `https://api.navitia.io/v1/`

**Purpose**: 
- Search transportation places
- Get line information
- Fetch departure times

**Documentation**: [https://doc.navitia.io/](https://doc.navitia.io/)

**Configuration**:
- API host: `NAVITIA_API_HOST_NAME` in Info.plist
- API key: `ROGERVOICE_API_ACCESS_KEY` in Info.plist

**Rate Limits**: Depends on account tier

## Development Tools

### Xcode 16

**Required**: Yes

**Version**: 16.0+

**Purpose**: IDE and build toolchain

### Swift 5.9+

**Required**: Yes

**Language Version**: Swift 5.9 or later

**Purpose**: Programming language

### iOS SDK 18.0+

**Required**: Yes

**Target**: iOS 18.0

**Purpose**: iOS frameworks and APIs

## Testing Dependencies

### XCTest

**Framework**: Apple's testing framework

**Purpose**: Unit and UI tests

**Location**: Built into Xcode

**Usage**:
- Unit tests for PersistencyManager
- Potential UI tests (infrastructure exists)

## Build Dependencies

### Swift Package Manager

**Purpose**: Local package management

**Configuration**: Automatic in Xcode

**Packages**: All local (no remote dependencies)

## Optional Dependencies (Not Used)

The project intentionally avoids these common iOS dependencies:

### Alamofire
**Why Not**: URLSession is sufficient, adds complexity

### Realm/CoreData
**Why Not**: UserDefaults sufficient for simple favorites

### Kingfisher
**Why Not**: No image loading needed

### RxSwift
**Why Not**: Combine provides reactive features

### SnapKit
**Why Not**: Programmatic layout without DSL is sufficient

### SwiftLint
**Why Not**: Manual code review, could be added for style enforcement

## Dependency Management

### Adding New Dependencies

If you need to add a dependency:

1. **Evaluate Necessity**: Can it be implemented simply?
2. **Consider Alternatives**: Are there built-in options?
3. **Assess Maintenance**: Is it actively maintained?
4. **Check License**: Compatible with project license?
5. **Add via SPM**: Use Swift Package Manager

### Example: Adding a Remote Package

```swift
// In Package.swift or Xcode
dependencies: [
    .package(url: "https://github.com/example/package.git", from: "1.0.0")
]
```

## Version Control

### Package Lock Files

The project uses Swift Package Manager's built-in resolution:
- `Package.resolved` files track package versions
- Committed to repository for consistent builds

### Local Packages

Local packages don't have version numbers:
- Changes are tracked by Git
- No separate versioning needed

## Security Considerations

### API Keys

**Storage**: Info.plist (injected from build settings)

**Protection**:
- Never commit to version control
- Use environment variables in CI/CD
- Rotate keys if exposed

### Dependencies

**Audit**: No external dependencies to audit

**Updates**: Local packages controlled by team

**Vulnerabilities**: Monitor Apple framework security updates

## Performance Considerations

### Minimal Dependencies

- **Fast Builds**: No external dependency resolution
- **Small Binary**: Only necessary code included
- **Quick Startup**: No external library initialization

### Local Packages

- **Compile Time**: Packages compiled with app
- **Link Time**: Local linking, no dynamic frameworks
- **Runtime**: No overhead from unused features

## Future Dependency Considerations

### Potential Additions

1. **Analytics**: Firebase Analytics or similar
2. **Crash Reporting**: Crashlytics or Sentry
3. **Networking**: Consider Alamofire for complex APIs
4. **UI Testing**: Add Fastlane for automated screenshots
5. **Linting**: SwiftLint for code style enforcement

### Migration Paths

If scaling the app:

1. **Database**: Migrate UserDefaults → CoreData/Realm
2. **Networking**: Enhance RogerVoiceNetwork or adopt Alamofire
3. **State Management**: Consider TCA (The Composable Architecture)
4. **Dependency Injection**: Consider Swinject or Needle

## Conclusion

The project demonstrates:

✅ **Self-Sufficiency**: Builds complex features without external dependencies
✅ **Modern Practices**: Uses latest Apple frameworks (Combine, Observation, async/await)
✅ **Modularity**: Local packages for code organization
✅ **Maintainability**: Full control over all code
✅ **Performance**: Minimal overhead, fast builds

This approach is suitable for:
- Technical assessments (demonstrates skills)
- Small to medium projects
- Projects with strict dependency policies
- Educational purposes

For production apps at scale, consider adding:
- Analytics and crash reporting
- Advanced networking libraries
- Comprehensive UI testing tools
- Code quality automation

---

For module details, see [modules.md](modules.md).
For architecture overview, see [architecture.md](architecture.md).
