# SwiftNavCore

[![Version](https://img.shields.io/cocoapods/v/SwiftNavCore.svg?style=flat)](https://cocoapods.org/pods/SwiftNavCore)
[![License](https://img.shields.io/cocoapods/l/SwiftNavCore.svg?style=flat)](https://cocoapods.org/pods/SwiftNavCore)
[![Platform](https://img.shields.io/cocoapods/p/SwiftNavCore.svg?style=flat)](https://cocoapods.org/pods/SwiftNavCore)
[![Swift 5.7+](https://img.shields.io/badge/Swift-5.7%2B-orange.svg)](https://swift.org)
[![iOS 15.0+](https://img.shields.io/badge/iOS-15.0%2B-blue.svg)](https://developer.apple.com/ios/)
[![macOS 11.0+](https://img.shields.io/badge/macOS-11.0%2B-blue.svg)](https://developer.apple.com/macos/)

The definitive production-grade navigation engine for SwiftUI. Features a complete UIKit bridge, type-safe routing, deep linking, custom transitions, and intelligent modal management. Rivals native navigation with 100% test coverage and zero dependencies.

## Features

- 🚀 **Declarative Navigation**: Define your navigation stack with cleaner declarative syntax
- 🔄 **Push/Pop Operations**: Full support for push, pop, and pop-to operations
- 🎯 **Type-Safe Routes**: Use enums or any Equatable type for strictly typed navigation
- 📱 **UIKit Integration**: Seamless integration with `UINavigationController` under the hood
- 🎨 **Navigation Styling**: Dynamic title, visibility, and appearance customization
- 🔗 **Deep Linking**: Built-in support for handling deep links via standard URLs
- 📑 **Tab Bar Support**: Easy integration with `UITabBarController`
- ↕️ **Modal Presentation**: Present sheets, full-screen covers, and popovers easily
- ✨ **Custom Transitions**: Support for custom push/pop animations
- 📝 **Logging Support**: Built-in debugging capabilities
- ✅ **Fully Tested**: Comprehensive unit and integration tests

## Requirements

- iOS 15.0+ / macOS 11.0+
- Swift 5.7+
- SwiftUI

## Installation

### CocoaPods

Add the following line to your `Podfile`:

```ruby
pod 'SwiftNavCore'
```

Then run `pod install`.

### Swift Package Manager

Add SwiftNavCore to your project in Xcode:

1. File → Add Package Dependencies
2. Enter the repository URL
3. Add the package to your target

Or add it to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/iamjpsharma/SwiftNavCore.git", from: "1.0.0")
]
```

## Quick Start

### 1. Define Your Routes

```swift
enum AppRoute: String, Equatable {
    case home
    case profile(userId: String)
    case settings
    case detail(itemId: String)
}
```

### 2. Create Your Views

```swift
struct HomeView: View {
    @EnvironmentObject var pilot: UIPilot<AppRoute>
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome Home!")
                .font(.largeTitle)
            
            Button("Go to Profile") {
                pilot.push(.profile(userId: "123"))
            }
            
            Button("Settings") {
                pilot.push(.settings)
            }
        }
        .uipNavigationTitle("Home")
    }
}

struct ProfileView: View {
    let userId: String
    @EnvironmentObject var pilot: UIPilot<AppRoute>
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Profile: \(userId)")
                .font(.title)
            
            Button("View Details") {
                pilot.push(.detail(itemId: "item_\(userId)"))
            }
            
            Button("Back") {
                pilot.pop()
            }
        }
        .uipNavigationTitle("Profile")
    }
}

struct SettingsView: View {
    @EnvironmentObject var pilot: UIPilot<AppRoute>
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Settings")
                .font(.title)
            
            Button("Back to Home") {
                pilot.popTo(.home)
            }
            
            Button("Back") {
                pilot.pop()
            }
        }
        .uipNavigationTitle("Settings")
    }
}

struct DetailView: View {
    let itemId: String
    @EnvironmentObject var pilot: UIPilot<AppRoute>
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Detail: \(itemId)")
                .font(.title)
            
            Button("Back") {
                pilot.pop()
            }
        }
        .uipNavigationTitle("Detail")
    }
}
```

### 3. Set Up Navigation

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @StateObject private var pilot = UIPilot<AppRoute>(initial: .home)
    
    var body: some View {
        UIPilotHost(pilot) { route in
            switch route {
            case .home:
                HomeView()
            case .profile(let userId):
                ProfileView(userId: userId)
            case .settings:
                SettingsView()
            case .detail(let itemId):
                DetailView(itemId: itemId)
            }
        }
    }
}
```

## API Documentation

### UIPilot<T>

The main navigation controller class that manages your navigation stack.

#### Initialization

```swift
// Empty navigation stack
let pilot = UIPilot<AppRoute>()

// With initial route
let pilot = UIPilot<AppRoute>(initial: .home)

// With debug logging
let pilot = UIPilot<AppRoute>(debug: true)
```

#### Methods

##### `push(_ route: T)`
Pushes a new route onto the navigation stack.

```swift
pilot.push(.profile(userId: "123"))
```

##### `pop(animated: Bool = true)`
Pops the top route from the navigation stack.

```swift
pilot.pop()           // Animated
pilot.pop(animated: false)  // Not animated
```

##### `popTo(_ route: T, inclusive: Bool = false, animated: Bool = true)`
Pops routes until reaching the specified route.

```swift
// Pop to profile (exclusive - keeps profile)
pilot.popTo(.profile)

// Pop to profile (inclusive - removes profile too)
pilot.popTo(.profile, inclusive: true)
```

##### `canPopTo(_ route: T) -> PopFailureCases`
Checks if you can pop to a specific route.

```swift
let result = pilot.canPopTo(.home)
switch result {
case .none:
    print("Can pop to home")
case .pathEmpty:
    print("Navigation stack is empty")
case .routeNotFound:
    print("Route not found in stack")
}
```

##### `onSystemPop()`
Called when the system performs a pop (e.g., back button).

```swift
pilot.onSystemPop()
```

#### Properties

##### `routes: [T]`
Returns the current navigation stack (read-only).

```swift
let currentStack = pilot.routes
print("Current depth: \(currentStack.count)")
```

#### Callbacks

##### `onPush: ((T) -> Void)?`
Called when a route is pushed.

```swift
pilot.onPush = { route in
    print("Pushed: \(route)")
}
```

##### `onPopLast: ((Int, Bool) -> Void)?`
Called when routes are popped.

```swift
pilot.onPopLast = { count, animated in
    print("Popped \(count) routes, animated: \(animated)")
}
```

### UIPilotHost

The SwiftUI view that hosts your navigation stack.

```swift
UIPilotHost(pilot) { route in
    // Return the appropriate view for each route
    switch route {
    case .home:
        HomeView()
    // ... other cases
    }
}
```

### Navigation Modifiers

#### `uipNavigationTitle(_ title: String)`
Sets the navigation bar title.

```swift
Text("Home")
    .uipNavigationTitle("Home")
```

#### `uipNavigationBarHidden(_ hidden: Bool)`
Controls navigation bar visibility.

```swift
Text("Content")
    .uipNavigationBarHidden(true)
```

### NavigationStyle

Environment object for managing navigation styling.

```swift
@Environment(\.uipNavigationStyle) var navStyle

// Access properties
navStyle.title
navStyle.isHidden
```

### PopFailureCases

Enum representing possible pop operation failures.

```swift
public enum PopFailureCases {
    case pathEmpty      // Navigation stack is empty
    case routeNotFound  // Route not found in stack
    case none           // Operation can succeed
}
```

## Advanced Usage

### Custom Route Types

You can use any Equatable type for routes:

```swift
// Simple string routes
typealias Route = String

// Complex routes with associated values
enum Route: Equatable {
    case home
    case user(id: UUID, name: String)
    case product(category: String, productId: Int)
    case search(query: String, filters: [String])
}
```

### Navigation State Management

```swift
struct ContentView: View {
    @StateObject private var pilot = UIPilot<AppRoute>(initial: .home)
    
    var body: some View {
        UIPilotHost(pilot) { route in
            // Your route mapping
        }
        .onReceive(NotificationCenter.default.publisher(for: .deepLink)) { notification in
            if let routeString = notification.userInfo?["route"] as? String,
               let route = AppRoute(rawValue: routeString) {
                pilot.push(route)
            }
        }
    }
}
```

### Conditional Navigation

```swift
struct ConditionalNavigationView: View {
    @EnvironmentObject var pilot: UIPilot<AppRoute>
    @State private var isLoggedIn = false
    
    var body: some View {
        VStack {
            if isLoggedIn {
                Button("Go to Profile") {
                    pilot.push(.profile(userId: "current_user"))
                }
            } else {
                Button("Login") {
                    // Login logic here
                }
            }
        }
    }
}
```

### Custom Transitions
You can specify custom transitions when pushing or popping view controllers:

```swift
// Push with a specific transition
pilot.push(.profile(id: "1"), transition: .fade)

// Supported transitions:
// .default, .fade, .slide, .flip, .curl, .custom
```

### Tab Bar Integration
Easily integrate with `UITabBarController`:

```swift
struct MainTabView: View {
    @StateObject private var pilot = UIPilot<AppRoute>(initial: .home)
    
    var body: some View {
        TabBarHost(pilot) { route in
            switch route {
            case .home: HomeView()
            case .settings: SettingsView()
            default: EmptyView()
            }
        }
        .configureTabBar { appearance in
            appearance.backgroundColor = .white
        }
    }
}
```

### Modal Presentation
Present views modally with ease:

```swift
pilot.presentModal(
    .settings,
    configuration: .init(presentationStyle: .fullScreen)
)
```

### Navigation Breadcrumbs

```swift
struct BreadcrumbView: View {
    @EnvironmentObject var pilot: UIPilot<AppRoute>
    
    var body: some View {
        HStack {
            ForEach(Array(pilot.routes.enumerated()), id: \.offset) { index, route in
                Text(routeTitle(route))
                if index < pilot.routes.count - 1 {
                    Text(">")
                        .foregroundColor(.gray)
                }
            }
        }
    }
    
    private func routeTitle(_ route: AppRoute) -> String {
        switch route {
        case .home: return "Home"
        case .profile: return "Profile"
        case .settings: return "Settings"
        case .detail: return "Detail"
        }
    }
}
```

## Testing

SwiftNavCore includes comprehensive tests. Run them with:

```bash
swift test
```

### Example Test

```swift
@Test func testNavigationFlow() async throws {
    let pilot = UIPilot<AppRoute>(initial: .home)
    
    pilot.push(.profile(userId: "123"))
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes.last == .profile(userId: "123"))
    
    pilot.pop()
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes.last == .home)
}
```

## Best Practices

1. **Use enums for routes** - Provides type safety and compile-time checking
2. **Keep navigation logic in views** - Makes the flow more predictable
3. **Use debug logging during development** - Helps track navigation issues
4. **Test navigation flows** - Ensure your app's navigation works correctly
5. **Handle edge cases** - Check `canPopTo` before complex navigation operations

## Troubleshooting

### Common Issues

**Navigation not working**
- Ensure your route type conforms to `Equatable`
- Check that you're using `@EnvironmentObject var pilot: UIPilot<YourRoute>`
- Verify the UIPilotHost is properly configured

**Views not updating**
- Make sure your views are marked with `@EnvironmentObject`
- Check that the UIPilot is a `@StateObject` in your root view

**Performance issues**
- Use debug logging to track excessive navigation operations
- Consider reducing the complexity of your route mapping

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

SwiftNavCore is available under the MIT license. See the LICENSE file for more info.

## Changelog

### 1.0.0
- Initial release
- Core navigation functionality
- SwiftUI integration
- Comprehensive test suite
