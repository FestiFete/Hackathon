# System Architecture

## Architectural Overview

RogerVoiceTest implements a **Clean Architecture** combined with **MVVM** (Model-View-ViewModel) pattern and the **Coordinator** pattern for navigation. The architecture strictly adheres to **SOLID principles** and uses a **microservices-inspired** modular approach through Swift Package Manager.

## Architecture Diagram

```mermaid
graph TB
    subgraph "Presentation Layer"
        UI[Views - UIKit & SwiftUI]
        VM[ViewModels]
        COORD[Coordinators]
    end
    
    subgraph "Domain Layer"
        UC[Use Cases]
        ENT[Entities]
        REPO_PROTO[Repository Protocols]
    end
    
    subgraph "Infrastructure Layer"
        REPO[Repositories]
        MAPPER[Mappers]
        DTO[DTOs]
        DS_LOCAL[Local DataSource]
        DS_REMOTE[Remote DataSource]
    end
    
    subgraph "External Dependencies"
        PKG_NET[RogerVoiceNetwork]
        PKG_FOUND[RogerVoiceFoundation]
        PKG_PERSIST[RogerVoicePersistency]
        API[Navitia API]
        STORAGE[UserDefaults]
    end
    
    UI --> VM
    UI --> COORD
    VM --> UC
    UC --> REPO_PROTO
    UC --> ENT
    REPO --> REPO_PROTO
    REPO --> DS_LOCAL
    REPO --> DS_REMOTE
    REPO --> MAPPER
    MAPPER --> DTO
    MAPPER --> ENT
    DS_REMOTE --> PKG_NET
    DS_LOCAL --> PKG_PERSIST
    PKG_NET --> API
    PKG_PERSIST --> STORAGE
    COORD --> VM
```

## Core Architectural Patterns

### 1. Clean Architecture Layers

#### Presentation Layer
- **Views**: UIKit ViewControllers and SwiftUI Views
- **ViewModels**: State management and presentation logic
- **Coordinators**: Navigation flow management

**Responsibilities**:
- Display data to users
- Handle user interactions
- Manage UI state
- Delegate business logic to Use Cases

#### Domain Layer
- **Entities**: Pure domain models (e.g., `PlaceEntity`, `LineEntity`, `DepartureEntity`)
- **Use Cases**: Business logic orchestration (e.g., `FetchPlaceUseCase`, `ToggleFavoritePlaceUseCase`)
- **Repository Protocols**: Abstract interfaces for data access

**Responsibilities**:
- Define business rules
- Contain no framework-specific code
- Remain testable and independent

#### Infrastructure Layer
- **Repositories**: Concrete implementations of domain protocols
- **Mappers**: Convert DTOs ↔ Entities
- **DTOs**: Data Transfer Objects for API responses
- **DataSources**: Remote (API) and Local (UserDefaults) data access

**Responsibilities**:
- Communicate with external systems
- Handle data transformation
- Manage persistence
- Isolate framework-specific code

### 2. MVVM Pattern

```mermaid
sequenceDiagram
    participant View
    participant ViewModel
    participant UseCase
    participant Repository
    
    View->>ViewModel: User action
    ViewModel->>UseCase: Execute business logic
    UseCase->>Repository: Fetch data
    Repository-->>UseCase: Return entities
    UseCase-->>ViewModel: Return result
    ViewModel->>ViewModel: Update @Published state
    ViewModel-->>View: State change notification
    View->>View: Re-render UI
```

**Key Components**:
- **Views**: Observe ViewModel state changes via Combine (UIKit) or Observable (SwiftUI)
- **ViewModels**: Expose `@Published` properties (Combine) or `@Observable` properties (SwiftUI)
- **Data Binding**: Reactive updates ensure UI consistency

### 3. Coordinator Pattern

```mermaid
graph LR
    SCENE[SceneDelegate] --> NAV_CTRL[NavigationController]
    NAV_CTRL --> PLACES_COORD[PlacesCoordinator]
    PLACES_COORD --> LINES_COORD[LinesCoordinator]
    LINES_COORD --> TIMETABLE_COORD[TimetableCoordinator]
    
    PLACES_COORD -.creates.-> PLACES_VC[PlacesViewController]
    LINES_COORD -.creates.-> LINES_VC[LineHostingController]
    TIMETABLE_COORD -.creates.-> TIMETABLE_VIEW[TimeTableView]
```

**Responsibilities**:
- Decouple navigation logic from ViewControllers/Views
- Manage view controller creation through DI Container
- Control application flow
- Handle deep linking and complex navigation scenarios

### 4. Dependency Injection

The application uses a centralized **DIContainer** (`DefaultDIContainer`) that:
- Creates all dependencies with proper injection
- Maintains singleton instances for stateless services
- Ensures Dependency Inversion Principle compliance
- Facilitates testing with protocol-based design

**Example Dependency Graph**:
```mermaid
graph TD
    DIC[DIContainer] --> VM[ViewModel]
    VM --> UC[UseCase]
    UC --> REPO[Repository]
    REPO --> DS[DataSource]
    DS --> PKG[Package Module]
```

## Modular Package Architecture

### Package Structure

```mermaid
graph TB
    APP[RogerVoiceTest App] --> PKG_NET[RogerVoiceNetwork]
    APP --> PKG_FOUND[RogerVoiceFoundation]
    APP --> PKG_PERSIST[RogerVoicePersistency]
    
    PKG_NET --> PKG_FOUND
    PKG_PERSIST --> PKG_FOUND
    
    subgraph "RogerVoiceFoundation"
        FOUND_EXT[Extensions]
        FOUND_HELPER[Helpers]
        FOUND_LOGGER[Logger]
        FOUND_UI[UI Components]
    end
    
    subgraph "RogerVoiceNetwork"
        NET_HTTP[HTTP Client]
        NET_API[API Protocol]
        NET_ERROR[Network Error]
    end
    
    subgraph "RogerVoicePersistency"
        PERSIST_MGR[Persistency Manager]
        PERSIST_UD[UserDefaults Extension]
    end
```

### Package Responsibilities

#### RogerVoiceFoundation
- Common extensions (Color, Date, String, View, Text, etc.)
- Logging infrastructure (`LogManager`)
- Reusable UI components (`SearchTextField`, `TableView` helpers)
- Custom font management
- Type aliases and protocols

#### RogerVoiceNetwork
- Generic HTTP client (`HTTPClient`)
- API protocol definitions (`APIDomainable`, `APIEndpointable`)
- Request management
- HTTP method/content-type/header abstractions
- Network error handling

#### RogerVoicePersistency
- Generic persistence manager supporting any `Codable & Hashable` type
- UserDefaults abstraction
- Thread-safe read/write/delete operations
- Persistence error handling

## SOLID Principles Implementation

### Single Responsibility Principle (SRP)
- Each class has one reason to change
- Use Cases focus solely on business logic
- Repositories handle only data access
- ViewModels manage only presentation state

### Open/Closed Principle (OCP)
- Protocol-based design allows extension without modification
- Generic implementations (e.g., `PersistencyManager`, `HTTPClient`)

### Liskov Substitution Principle (LSP)
- All protocols can be substituted with alternative implementations
- Repository protocols used throughout domain layer

### Interface Segregation Principle (ISP)
- Small, focused protocols (e.g., `FetchPlaceUseCaseProtocol`, `HTTPClientable`)
- Clients depend only on methods they use

### Dependency Inversion Principle (DIP)
- High-level modules (Use Cases) depend on abstractions (Repository Protocols)
- Low-level modules (Repositories) implement abstractions
- DIContainer enforces dependency injection

## Technology-Specific Patterns

### UIKit Implementation
- **Combine Framework**: Reactive data binding
- **Compositional Layout**: Modern collection view layouts
- **Programmatic UI**: No Storyboards or XIBs for performance
- **Delegate Pattern**: TableView and CollectionView management

### SwiftUI Implementation
- **Observable Macro**: State management (@Observable)
- **Hosting Controllers**: Bridge SwiftUI views into UIKit navigation
- **View Modifiers**: Reusable styling with `DesignSystemFontModifier`

## Design Decisions

### Hybrid UI Approach
- **Places Screen**: UIKit (demonstrates proficiency with traditional iOS development)
- **Lines Screen**: SwiftUI embedded in `UIHostingController`
- **Timetable Screen**: Pure SwiftUI
- **Rationale**: Shows ability to work with both paradigms and migrate incrementally

### Programmatic UI
- **Reason**: Better performance and version control
- **Benefit**: Clearer code reviews and merge conflict resolution
- **Trade-off**: More verbose setup code

### No Storyboards/XIBs
- **Performance**: Faster build times
- **Collaboration**: Easier team collaboration
- **Flexibility**: Dynamic UI construction

## Testing Strategy

### Unit Testing Focus
- **RogerVoicePersistency**: Comprehensive tests for critical persistence logic
- **Generic Approach**: Tests validate behavior for any `Codable & Hashable` type

### Testability Features
- Protocol-based design enables easy mocking
- Pure domain entities with no dependencies
- Dependency injection throughout

## Error Handling

### Network Errors
- Custom `NetworkError` enum with associated values
- API-specific error parsing (`APIError`)
- Proper HTTP status code handling

### Persistence Errors
- Custom `PersistencyError` enum
- Encode/decode error handling
- Debug logging for troubleshooting

### Error Propagation
- Swift's `throws` for synchronous errors
- Async/await error handling for asynchronous operations
- ViewModel error state management
