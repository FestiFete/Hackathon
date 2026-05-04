# README - RogerVoice test #

This README will provide you explanations on the project, its architecture and my choices

With this test you do have a representation of how I would hanlde a project if I had to start from scratch.

Keep in mind that I tried to the direction you are taking based on discussion with Francois-Xavier (architecture, mixing UIKit & SwiftUI, ...) where I did had personnal touch.


## Table of Contents
1. [Setup](#Setup)
2. [Screens](#Screens)
3. [Architecture](#Architecture)
4. [Packages](#Packages)
5. [Choices](#Choices)
6. [Other](#Other)

____________

## Setup

- XCode 16
- iOS 18
- UIKit & SwiftUI

____________

## Screens
- Places (UIKit)
- Lines (SwiftUI enmbed in an hosting controller)
- Timetable (Swiftui)

____________

## Architecture
- MVVM
- Clean Architecture
- Coordinator
- S.O.L.I.D principle
- Micro Services

____________

## Packages

### RogerVoiceNetwork
Allow us the simply make API calls for different domains with each there specificities

### RogerVoiceFoundation
Contains or toolbox (helper, extension, formatter, logger, ...)


### RogerVoicePersistency
Handle the persistency (Read, Write, Edit) in UserDefaults for any object since it has a generic approach 

____________

## Choices

- UI configured programmatically (no Storyboards or XIB) for performances purpose
- 3 screen instead of 2 for UX purpose I preferred to be closer to a production behaviour 

____________

## Other

### Unit tests
Only on persistency package which was the most critical

### Design system
For UIKit and SwiftUI in 2 different object to make it easier to drop when migrating to fully to SwiftUI

### Localization

### Combine
For reactive programming in UIKit controller

### Observable
For reacrive programming in SwiftUI views
test
test
test
test
test
test
test
test
test
test
test
test
test
test
test
test
test
test
test
