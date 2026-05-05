# RogerVoiceTest Knowledge Base Index

> **For AI Assistants**: This file serves as your entry point to the codebase documentation. It provides rich metadata about each document to help you quickly find relevant information without reading every file. Use this index to determine which detailed documentation files to consult based on the question or task at hand.

## How to Use This Documentation

### For General Codebase Questions
1. **Start here (index.md)** - Review the quick reference section below
2. **Consult codebase_info.md** - For project overview and setup
3. **Check architecture.md** - For architectural patterns and principles

### For Specific Technical Questions

**"How do I add a new feature?"**
→ Read: `workflows.md` (Development Workflows section) + `architecture.md`

**"How does the networking layer work?"**
→ Read: `interfaces.md` (Networking Layer section) + `dependencies.md` (RogerVoiceNetwork package)

**"How is data persisted?"**
→ Read: `data_models.md` (Persistence Models section) + `dependencies.md` (RogerVoicePersistency)

**"What are the main components?"**
→ Read: `components.md` (all sections)

**"How does user interaction flow through the app?"**
→ Read: `workflows.md` (User Workflows section)

**"What external services does the app use?"**
→ Read: `dependencies.md` (External Dependencies section) + `interfaces.md` (External API Integration)

**"How do I test the code?"**
→ Read: `workflows.md` (Testing Workflows section) + `review_notes.md` (Testing Coverage section)

### Understanding Context

**This is a demonstration project** for a technical interview at RogerVoice. Key characteristics:
- Focus on architecture and code quality over features
- Demonstrates Clean Architecture + MVVM + Coordinator patterns
- Shows proficiency with both UIKit and SwiftUI
- Emphasizes SOLID principles and testability
- Production-ready architecture, demo-level feature set

## Quick Reference

### Project Identity
- **Name**: RogerVoiceTest
- **Type**: iOS application (demonstration/technical test)
- **Purpose**: Public transportation search and timetable viewer
- **Region**: Île-de-France, France
- **Primary Language**: Swift 6.0
- **Minimum iOS**: 18.0+
- **UI Frameworks**: UIKit + SwiftUI (hybrid)

### Architecture Summary
- **Pattern**: Clean Architecture + MVVM + Coordinator
- **Principles**: SOLID, Dependency Injection, Protocol-Oriented
- **Modularity**: 3 Swift Package modules (Foundation, Network, Persistency)
- **Features**: 3 main modules (Places, Lines, Timetable)

### Key Entry Points
- **App Launch**: `AppDelegate.swift` → `SceneDelegate.swift` → `PlacesCoordinator`
- **First Screen**: Places search (UIKit with compositional layout)
- **Navigation**: Coordinator pattern with DIContainer
- **State Management**: Combine (UIKit) + @Observable (SwiftUI)

## Documentation Files

### 1. codebase_info.md
**Purpose**: High-level project overview, structure, and setup information

**Contains**:
- Project overview and purpose
- Technology stack details
- Directory structure
- Language support summary
- Development setup requirements

**When to consult**:
- Getting started with the project
- Understanding the overall structure
- Setting up the development environment
- Checking technology requirements

**Key Sections**:
- Overview
- Technology Stack
- Project Structure
- Language Support
- Statistics
- Development Setup

---

### 2. architecture.md
**Purpose**: Detailed architectural patterns, principles, and design decisions

**Contains**:
- Clean Architecture layer descriptions
- MVVM pattern implementation
- Coordinator pattern usage
- Dependency Injection strategy
- SOLID principles application
- Technology-specific patterns (UIKit vs SwiftUI)
- Design decisions and rationales

**When to consult**:
- Understanding architectural choices
- Adding new features while maintaining consistency
- Refactoring code
- Learning the system design
- Understanding layer boundaries

**Key Sections**:
- Architectural Overview
- Core Architectural Patterns
- Modular Package Architecture
- SOLID Principles Implementation
- Technology-Specific Patterns
- Design Decisions
- Testing Strategy
- Error Handling

---

### 3. components.md
**Purpose**: Comprehensive catalog of all system components and their responsibilities

**Contains**:
- Feature module breakdowns (Places, Lines, Timetable)
- Component hierarchies
- ViewModels, Use Cases, Repositories
- Shared/Common components
- Package module details
- Component interaction patterns

**When to consult**:
- Finding specific components or files
- Understanding component responsibilities
- Learning component relationships
- Planning refactoring efforts
- Adding new components

**Key Sections**:
- Feature Modules (Places, Lines, Timetable)
- Shared/Common Components
- Package Modules (Foundation, Network, Persistency)
- Configuration
- Common UI Components
- Component Interaction Patterns

---

### 4. interfaces.md
**Purpose**: All APIs, protocols, and interfaces (internal and external)

**Contains**:
- External API integration (Navitia API)
- Internal protocol definitions
- Repository, Use Case, ViewModel protocols
- Networking layer interfaces
- Persistence layer interfaces
- Error interfaces
- Reactive interfaces (Combine, Observable)

**When to consult**:
- Integrating with external APIs
- Understanding protocol contracts
- Implementing new protocols
- Mocking for tests
- Understanding data communication patterns

**Key Sections**:
- External API Integration
- Internal Protocol Interfaces
- Networking Layer Interfaces
- Persistence Layer Interfaces
- UI Component Interfaces
- Configuration Interfaces
- Error Interfaces
- Reactive Interfaces
- Inter-Module Communication

---

### 5. data_models.md
**Purpose**: Complete data model documentation (Entities, DTOs, mappings)

**Contains**:
- Domain Entities (PlaceEntity, LineEntity, etc.)
- Data Transfer Objects (DTOs)
- Entity ↔ DTO mapping logic
- Persistence models
- ViewModel state models
- Enumerations and type aliases
- Data validation and constraints

**When to consult**:
- Understanding data structures
- Adding new entities or DTOs
- Implementing mappers
- Debugging data transformation issues
- Understanding persistence format
- Working with API responses

**Key Sections**:
- Domain Entities
- Data Transfer Objects (DTOs)
- Entity ↔ DTO Mapping
- Data Flow Diagram
- Persistence Models
- ViewModel State Models
- Type Aliases
- Enumerations
- Model Validation & Constraints
- Data Immutability

---

### 6. workflows.md
**Purpose**: User workflows, application processes, and development workflows

**Contains**:
- User interaction flows (search, favorite, navigate)
- Application lifecycle workflows
- Development workflows (adding features, testing)
- Error handling workflows
- Performance optimization strategies

**When to consult**:
- Understanding user journeys
- Debugging user flow issues
- Adding new workflows or features
- Implementing error handling
- Understanding app lifecycle
- Optimizing performance

**Key Sections**:
- User Workflows (Search, Favorites, Navigation, Timetable)
- Application Lifecycle Workflows
- Development Workflows
- Error Handling Workflows
- Logging Workflow
- Testing Workflows
- Performance Optimization Workflows

---

### 7. dependencies.md
**Purpose**: All project dependencies (internal, external, build-time)

**Contains**:
- Swift Package Manager setup
- Internal package dependencies (Foundation, Network, Persistency)
- Apple framework dependencies
- External API dependencies (Navitia)
- Build dependencies (Xcode, Swift, iOS SDK)
- Testing dependencies
- Configuration dependencies

**When to consult**:
- Understanding dependency graph
- Adding new dependencies
- Resolving dependency issues
- Setting up build environment
- Managing package versions

**Key Sections**:
- External Dependencies
- Internal Package Dependencies
- Apple Framework Dependencies
- External API Dependencies
- Build Dependencies
- Development Tool Dependencies
- Testing Dependencies
- Configuration Dependencies
- Dependency Management Best Practices
- Potential Future Dependencies

---

### 8. review_notes.md
**Purpose**: Documentation review findings, gaps, and recommendations

**Contains**:
- Consistency check results
- Completeness assessment
- Identified gaps and their impact
- Language support limitations
- Future enhancement suggestions
- Maintenance recommendations

**When to consult**:
- Understanding documentation completeness
- Identifying areas needing improvement
- Planning future work
- Understanding known limitations
- Prioritizing enhancements

**Key Sections**:
- Consistency Check Results
- Completeness Check Results
- Language Support Gaps
- Areas for Future Enhancement
- Structural Quality
- Recommendations Priority
- Documentation Maintenance
- Overall Assessment

## Cross-Document Relationships

### Feature Implementation Path
```
workflows.md (Development Workflow) 
  → architecture.md (Layer Structure) 
  → components.md (Component Details) 
  → interfaces.md (Protocol Definitions) 
  → data_models.md (Entity Definitions)
```

### Debugging Path
```
workflows.md (User Workflow) 
  → components.md (Component Interaction) 
  → interfaces.md (API/Protocol Contracts) 
  → data_models.md (Data Structure)
```

### Onboarding Path
```
codebase_info.md (Overview) 
  → architecture.md (Design Patterns) 
  → components.md (Code Organization) 
  → dependencies.md (Setup Requirements)
```

## Important Concepts

### Clean Architecture Layers
1. **Presentation**: Views, ViewModels, Coordinators
2. **Domain**: Entities, Use Cases, Repository Protocols
3. **Infrastructure**: Repositories, Mappers, DTOs, DataSources

**Dependency Rule**: Outer layers depend on inner layers, never the reverse

### Key Patterns
- **MVVM**: View ↔ ViewModel ↔ Use Case
- **Coordinator**: Navigation logic separation
- **Repository**: Data source abstraction
- **Dependency Injection**: Via DIContainer protocol

### Data Flow
```
API Response (JSON) 
  → DTO (Infrastructure) 
  → Mapper 
  → Entity (Domain) 
  → Use Case 
  → ViewModel 
  → View
```

### Package Dependencies
```
RogerVoiceTest App
  ├─→ RogerVoiceNetwork
  │     └─→ RogerVoiceFoundation
  ├─→ RogerVoicePersistency
  │     └─→ RogerVoiceFoundation
  └─→ RogerVoiceFoundation
```

## Codebase Statistics

- **Total Swift Files**: 135
- **Feature Modules**: 3 (Places, Lines, Timetable)
- **Custom Packages**: 3 (Foundation, Network, Persistency)
- **Main Entities**: PlaceEntity, LineEntity, DepartureEntity
- **UI Technologies**: UIKit + SwiftUI (hybrid)
- **External APIs**: 1 (Navitia API)

## Common Tasks Mapped to Documentation

| Task | Primary Document(s) |
|------|-------------------|
| Add new screen/feature | workflows.md, architecture.md, components.md |
| Integrate new API | interfaces.md, dependencies.md, workflows.md |
| Add persistence | data_models.md, dependencies.md (Persistency) |
| Fix navigation issue | components.md (Coordinators), workflows.md |
| Understand data flow | workflows.md, data_models.md, architecture.md |
| Add unit tests | workflows.md (Testing), components.md (targets) |
| Setup development | codebase_info.md, dependencies.md |
| Understand architecture | architecture.md, components.md |
| Debug API issues | interfaces.md, workflows.md (Error Handling) |
| Add UI component | components.md (Common UI), dependencies.md (Foundation) |

## Keywords for Quick Search

### Architecture Keywords
Clean Architecture, MVVM, Coordinator, SOLID, DI, Dependency Injection, Repository Pattern, Protocol-Oriented

### Component Keywords
ViewModel, UseCase, Repository, Entity, DTO, Mapper, DataSource, Coordinator

### Technology Keywords
SwiftUI, UIKit, Combine, Observable, async/await, URLSession, UserDefaults

### Feature Keywords
Places, Lines, Timetable, Search, Favorites, Departures, Navigation

### Package Keywords
RogerVoiceFoundation, RogerVoiceNetwork, RogerVoicePersistency, SPM, Swift Package Manager

## Version Information

- **Documentation Generated**: 2025-01-05
- **Codebase Branch**: develop
- **Swift Version**: 6.0 (language mode 5.9)
- **iOS Target**: 18.0+
- **Xcode Version**: 16+

## Getting Help

If you cannot find information in this knowledge base:
1. Check the source code comments (well-documented)
2. Review the existing README.md in the repository root
3. Examine test files for usage examples
4. Look at file headers for creation date and author context

## Maintenance Note

This documentation was automatically generated by the codebase-summary SOP. When the codebase changes significantly, regenerate this documentation to keep it in sync.
