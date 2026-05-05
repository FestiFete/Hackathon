# RogerVoice iOS Test Application

A production-ready iOS application demonstrating Clean Architecture principles, MVVM pattern, and the Coordinator pattern. This project showcases a modern iOS development approach with a hybrid UIKit and SwiftUI interface for public transportation search.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Requirements](#requirements)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [Documentation](#documentation)

## Overview

This application allows users to search for public transportation places, view available lines, and check departure timetables. Built with Clean Architecture, MVVM, and the Coordinator pattern.

## Features

- Places search with favorites management
- Line discovery for transportation routes
- Real-time timetable viewing
- Hybrid UIKit and SwiftUI implementation
- Local persistence with UserDefaults
- Custom design system
- French and English localization

## Tech Stack

- **Language**: Swift 5.9+
- **iOS**: 18.0+
- **Xcode**: 16.0+
- **Patterns**: Clean Architecture, MVVM, Coordinator
- **Reactive**: Combine (UIKit), Observable (SwiftUI)
- **Packages**: RogerVoiceNetwork, RogerVoicePersistency, RogerVoiceFoundation

## Requirements

- macOS 14.0+
- Xcode 16.0+
- iOS 18.0+ device or simulator
- Navitia API credentials

## Getting Started

### Clone and Open

```bash
git clone https://github.com/FestiFete/Hackathon.git
cd Hackathon
open RogerVoiceTest.xcodeproj
```

### Configure API Keys

Add these to your Build Settings (User-Defined):
- `NAVITIA_API_HOST_NAME`: API host URL
- `ROGERVOICE_API_ACCESS_KEY`: Your API token

### Build and Run

1. Select iOS 18+ simulator or device
2. Press Cmd + R
3. App launches to Places search screen

See [docs/getting-started.md](docs/getting-started.md) for detailed setup.

## Project Structure

```
RogerVoiceTest/
├── CleanArchitecture/      # Feature modules
│   ├── Common/             # Shared domain & infrastructure
│   ├── Places/             # Places search feature
│   ├── Lines/              # Lines display feature
│   └── Timetable/          # Departures feature
├── Navigation/             # Coordinators
├── Common/                 # Shared UI components
└── Configuration/          # App config

Package/
├── RogerVoiceNetwork/      # Network layer
├── RogerVoicePersistency/  # Local storage
└── RogerVoiceFoundation/   # Utilities
```

## Architecture

Three-layer Clean Architecture:

**Domain**: Entities, Use Cases, Repository protocols
**Infrastructure**: DTOs, Mappers, Repositories, Data Sources
**Presentation**: ViewModels, Views, Coordinators

See [docs/architecture.md](docs/architecture.md) for details.

## Documentation

- [Getting Started](docs/getting-started.md) - Setup guide
- [Architecture](docs/architecture.md) - System design
- [Modules](docs/modules.md) - Components guide
- [Data Model](docs/data-model.md) - Entities and flow
- [API](docs/api.md) - API integration
- [Dependencies](docs/dependencies.md) - Libraries
- [Workflows](docs/workflows.md) - Usage patterns

## License

Apache License 2.0 - see [LICENSE](LICENSE)

## Author

Guillaume Mirambeau - Technical demonstration project
