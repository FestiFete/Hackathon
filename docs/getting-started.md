# Getting Started Guide

This guide will help you set up and run the RogerVoice iOS test application on your development machine.

## Prerequisites

Before you begin, ensure you have the following installed:

- **macOS**: 14.0 (Sonoma) or later
- **Xcode**: 16.0 or later
- **Command Line Tools**: Latest version (run `xcode-select --install` if needed)
- **Git**: For cloning the repository
- **iOS Simulator or Device**: iOS 18.0 or later

## Step 1: Clone the Repository

```bash
# Clone from GitHub
git clone https://github.com/FestiFete/Hackathon.git

# Navigate to the project directory
cd Hackathon
```

## Step 2: Understanding the Project Structure

The repository contains:

- **RogerVoiceTest.xcodeproj**: Main Xcode project
- **RogerVoiceTest/**: Application source code
- **Package/**: Local Swift packages
- **RogerVoiceTestTests/**: Unit tests
- **RogerVoiceTestUITests/**: UI tests

## Step 3: Configure API Credentials

The application uses the **Navitia API** for public transportation data. You need to configure API credentials before running the app.

### Option A: Using Xcode Build Settings (Recommended)

1. Open the project in Xcode:
   ```bash
   open RogerVoiceTest.xcodeproj
   ```

2. Select the **RogerVoiceTest** project in the navigator

3. Select the **RogerVoiceTest** target

4. Navigate to **Build Settings** tab

5. Scroll down to **User-Defined** section (or add it)

6. Add two new settings:
   - **Key**: `NAVITIA_API_HOST_NAME`
     **Value**: `api.navitia.io` (or your custom host)
   
   - **Key**: `ROGERVOICE_API_ACCESS_KEY`
     **Value**: Your Navitia API token

### Option B: Using xcconfig Files

Create a file named `Secrets.xcconfig`:

```bash
# In project root
cat > Secrets.xcconfig << 'EOF'
NAVITIA_API_HOST_NAME = api.navitia.io
ROGERVOICE_API_ACCESS_KEY = your_api_token_here
EOF
```

Then link it in Xcode:
1. Add the file to your project
2. Set it in Project > Info > Configurations

### Getting a Navitia API Token

1. Visit [Navitia.io](https://www.navitia.io/)
2. Sign up for a free account
3. Generate an API token from your dashboard
4. Use the token in the configuration above

## Step 4: Install Dependencies

The project uses **Swift Package Manager** for local package dependencies. Xcode should automatically resolve these when you open the project.

### Verify Package Resolution

1. In Xcode, go to **File > Packages > Resolve Package Versions**
2. Wait for resolution to complete
3. Check the **Package Dependencies** section in the project navigator

The three local packages should appear:
- RogerVoiceFoundation
- RogerVoiceNetwork
- RogerVoicePersistency

## Step 5: Build the Project

### Using Xcode GUI

1. Select a simulator or device:
   - Click the scheme selector at the top
   - Choose **RogerVoiceTest** scheme
   - Select an iOS 18.0+ simulator or connected device

2. Build the project:
   - Press `Cmd + B` or
   - Click **Product > Build**

3. Verify the build succeeds with no errors

### Using Command Line

```bash
# Build for simulator
xcodebuild -project RogerVoiceTest.xcodeproj \
  -scheme RogerVoiceTest \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build

# Build for specific device
xcodebuild -project RogerVoiceTest.xcodeproj \
  -scheme RogerVoiceTest \
  -destination 'platform=iOS,name=Your Device Name' \
  build
```

## Step 6: Run the Application

### Using Xcode

1. Ensure your scheme and destination are selected
2. Press `Cmd + R` or click the **Run** button (▶️)
3. The simulator will launch and install the app
4. The app opens to the **Places** search screen

### Using Command Line

```bash
xcodebuild -project RogerVoiceTest.xcodeproj \
  -scheme RogerVoiceTest \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  run
```

## Step 7: Verify Installation

Once the app launches, verify it's working correctly:

1. **Places Screen**: You should see a search bar at the top
2. **Favorites Section**: Initially empty, shows "Favorite places"
3. **Search Functionality**:
   - Type "Paris" in the search bar
   - You should see a list of places appear
   - Tap the star icon to favorite a place

4. **Navigation**:
   - Tap on a place
   - You'll navigate to the **Lines** screen
   - Tap a line to see the **Timetable** screen

If all these steps work, your installation is complete!

## Running Tests

### Unit Tests

Run tests for the persistence layer:

```bash
# Using Xcode
Cmd + U

# Using command line
xcodebuild test \
  -project RogerVoiceTest.xcodeproj \
  -scheme RogerVoicePersistency \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

### UI Tests

```bash
xcodebuild test \
  -project RogerVoiceTest.xcodeproj \
  -scheme RogerVoiceTest \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:RogerVoiceTestUITests
```

## Troubleshooting

### Build Failures

**Problem**: "No such module 'RogerVoiceNetwork'"

**Solution**: 
- Go to **File > Packages > Reset Package Caches**
- Clean build folder (`Cmd + Shift + K`)
- Rebuild (`Cmd + B`)

**Problem**: API configuration errors

**Solution**:
- Verify your `Info.plist` contains `NAVITIA_API_HOST_NAME` and `ROGERVOICE_API_ACCESS_KEY`
- Check build settings have the correct environment variables
- Ensure API token is valid

### Runtime Errors

**Problem**: App crashes on launch

**Solution**:
- Check Xcode console for error messages
- Verify you're using iOS 18.0+ simulator/device
- Clean and rebuild the project

**Problem**: No search results appear

**Solution**:
- Verify API credentials are correct
- Check network connectivity
- Look for network errors in Xcode console
- Verify Navitia API is accessible

### Simulator Issues

**Problem**: Simulator won't launch

**Solution**:
- Restart Xcode
- Delete and reinstall the simulator
- Run `xcrun simctl erase all` to reset simulators

## Development Workflow

### Making Changes

1. Create a feature branch:
   ```bash
   git checkout -b feature/my-feature
   ```

2. Make your changes in Xcode

3. Build and test:
   ```bash
   Cmd + B  # Build
   Cmd + U  # Test
   Cmd + R  # Run
   ```

4. Commit your changes:
   ```bash
   git add .
   git commit -m "Add my feature"
   ```

### Code Style

- Follow Swift API Design Guidelines
- Use programmatic UI (no Storyboards)
- Maintain Clean Architecture boundaries
- Add unit tests for new business logic
- Use MARK comments for organization

## Next Steps

Now that you have the app running:

1. **Explore the codebase**: See [modules.md](modules.md)
2. **Understand the architecture**: See [architecture.md](architecture.md)
3. **Review the data model**: See [data-model.md](data-model.md)
4. **Check API integration**: See [api.md](api.md)

## Additional Resources

- [Swift Documentation](https://swift.org/documentation/)
- [Xcode Documentation](https://developer.apple.com/documentation/xcode)
- [Navitia API Docs](https://doc.navitia.io/)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

## Getting Help

If you encounter issues:

1. Check the [Troubleshooting](#troubleshooting) section
2. Review Xcode console logs
3. Verify all prerequisites are met
4. Check the API status at [status.navitia.io](https://status.navitia.io)

---

**Ready to develop?** Head over to [architecture.md](architecture.md) to understand the system design!
