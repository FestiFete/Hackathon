# Codebase Information

## Overview

RogerVoiceTest is an iOS application developed in Swift that demonstrates a public transportation information system. The application allows users to search for places, view transportation lines, and check timetables. It was developed as a technical test for RogerVoice.

## Technology Stack

### Primary Language
- **Swift 6.0** (with Swift 5.9 language mode compatibility)

### Platforms & Tools
- **iOS 18.0+** (minimum deployment target)
- **Xcode 16**
- **UIKit & SwiftUI** (Hybrid approach)

### Frameworks & Technologies
- **Combine**: Reactive programming for UIKit controllers
- **Observable**: Reactive programming for SwiftUI views
- **URLSession**: Native networking
- **UserDefaults**: Local persistence
- **Swift Package Manager**: Dependency management

### External API
- **Navitia API**: Public transportation data provider for the Île-de-France region

## Project Structure

```
Hackathon/
├── RogerVoiceTest/                    # Main application target
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── CleanArchitecture/            # Clean architecture implementation
│   │   ├── Common/                   # Shared domain & infrastructure
│   │   ├── Places/                   # Place search feature
│   │   ├── Lines/                    # Transportation lines feature
│   │   └── Timetable/                # Departure times feature
│   ├── Navigation/                   # Coordinator pattern navigation
│   ├── Configuration/                # App configuration
│   ├── Common/                       # Shared UI components & extensions
│   ├── Assets.xcassets/             # Image assets
│   └── Colors.xcassets/             # Color assets
├── Package/                          # Swift Package Modules
│   ├── RogerVoiceFoundation/        # Foundation utilities
│   ├── RogerVoiceNetwork/           # Networking layer
│   └── RogerVoicePersistency/       # Persistence layer
├── RogerVoiceTest.xcodeproj/        # Xcode project configuration
├── RogerVoiceTestTests/             # Unit tests
├── RogerVoiceTestUITests/           # UI tests
├── infrastructure/                   # AWS CDK infrastructure (not iOS-related)
├── build/                           # Build artifacts (not tracked)
├── README.md                        # Project documentation
└── LICENSE                          # Apache License 2.0
```

## Language Support

### Fully Supported Languages
- **Swift**: Complete analysis and documentation coverage
  - 135 Swift source files analyzed
  - All application code, packages, and tests

### Limited/No Support
- **Python**: Limited analysis (AWS Lambda code in build directory)
- **TypeScript/JavaScript**: Limited analysis (AWS CDK infrastructure)
- **Configuration files**: Analyzed for project setup understanding

## Statistics

- **Total Swift Files**: 135 (excluding build artifacts)
- **Custom Swift Packages**: 3 (Foundation, Network, Persistency)
- **Main Features**: 3 (Places, Lines, Timetable)
- **UI Technologies**: 2 (UIKit, SwiftUI)

## Key Configuration

### Build Configuration Variables
- `NAVITIA_API_HOST_NAME`: API endpoint for Navitia service
- `ROGERVOICE_API_ACCESS_KEY`: Authentication token for API access
- `DefaultRegion`: Default region for API queries (defaults to "fr-idf")

### Custom Fonts
- Poppins-Regular.ttf
- Poppins-Medium.ttf
- Poppins-Bold.ttf

## Development Setup

1. Requires Xcode 16 or later
2. iOS 18 SDK
3. API credentials configured in build settings or Info.plist
4. No external dependency managers required (uses Swift Package Manager)
