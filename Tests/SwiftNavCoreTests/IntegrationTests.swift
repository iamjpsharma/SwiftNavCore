import Testing
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
@testable import SwiftNavCore

// Integration test enum
enum IntegrationRoute: Equatable {
    case home
    case profile(userId: String)
    case settings
    case detail(itemId: String)
}

// Test views for integration
struct TestHomeView: View {
    @EnvironmentObject var pilot: UIPilot<IntegrationRoute>
    
    var body: some View {
        VStack {
            Text("Home View")
            Button("Go to Profile") {
                pilot.push(.profile(userId: "123"))
            }
            Button("Go to Settings") {
                pilot.push(.settings)
            }
        }
        .uipNavigationTitle("Home")
    }
}

struct TestProfileView: View {
    let userId: String
    @EnvironmentObject var pilot: UIPilot<IntegrationRoute>
    
    var body: some View {
        VStack {
            Text("Profile: \(userId)")
            Button("Go to Detail") {
                pilot.push(.detail(itemId: "item_\(userId)"))
            }
            Button("Back") {
                pilot.pop()
            }
        }
        .uipNavigationTitle("Profile")
    }
}

struct TestSettingsView: View {
    @EnvironmentObject var pilot: UIPilot<IntegrationRoute>
    
    var body: some View {
        VStack {
            Text("Settings View")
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

struct TestDetailView: View {
    let itemId: String
    @EnvironmentObject var pilot: UIPilot<IntegrationRoute>
    
    var body: some View {
        VStack {
            Text("Detail: \(itemId)")
            Button("Back") {
                pilot.pop()
            }
        }
        .uipNavigationTitle("Detail")
    }
}

@MainActor
@Test func testUIPilotHostIntegration() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home, debug: true)
    
    // Just verify we can create the host
    let _ = UIPilotHost(pilot) { route in
        switch route {
        case .home:
            TestHomeView()
        case .profile(let userId):
            TestProfileView(userId: userId)
        case .settings:
            TestSettingsView()
        case .detail(let itemId):
            TestDetailView(itemId: itemId)
        }
    }
    
    // Verify initial state
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .home)
    
    // Test navigation flow
    pilot.push(.profile(userId: "123"))
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes[1] == .profile(userId: "123"))
    
    pilot.push(.detail(itemId: "item_123"))
    #expect(pilot.routes.count == 3)
    #expect(pilot.routes[2] == .detail(itemId: "item_123"))
    
    pilot.pop()
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes.last == .profile(userId: "123"))
}

@MainActor
@Test func testNavigationStyleIntegration() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home)
    let navStyle = NavigationStyle()
    
    // Test title changes
    navStyle.title = "Test Title"
    #expect(navStyle.title == "Test Title")
    
    // Test hidden state
    navStyle.isHidden = true
    #expect(navStyle.isHidden == true)
    
    // Test owner tracking
    navStyle.titleOwner = "test_view"
    #expect(navStyle.titleOwner == "test_view")
    
    // Keep pilot alive
    _ = pilot
}

@MainActor
@Test func testEnvironmentValuesIntegration() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home)
    
    let host = UIPilotHost(pilot) { route in
        // ... route map
        EmptyView() 
    }
    
    #if canImport(UIKit)
    // The host should properly inject environment values
    let hostingController = UIHostingController(rootView: host)
    
    // Verify environment objects are set (indirectly by ensuring it doesn't crash)
    let _ = hostingController.view
    #endif
}

@MainActor
@Test func testComplexNavigationFlow() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home, debug: true)
    
    // Simulate complex user flow
    pilot.push(.profile(userId: "user1"))
    pilot.push(.detail(itemId: "item1"))
    pilot.pop()
    pilot.push(.settings)
    pilot.push(.profile(userId: "user2"))
    pilot.popTo(.home)
    pilot.push(.detail(itemId: "item2"))
    
    let expectedRoute = IntegrationRoute.detail(itemId: "item2")
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes[0] == .home)
    #expect(pilot.routes[1] == expectedRoute)
}

@MainActor
@Test func testNavigationModifiersIntegration() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home)
    
    let _ = TestHomeView()
        .uipNavigationTitle("Custom Title")
        .uipNavigationBarHidden(true)
        .environmentObject(pilot)
}

@MainActor
@Test func testPopAwareNavigationControllerIntegration() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home, debug: true)
    pilot.push(.profile(userId: "123"))
    
    // Simulate system pop
    pilot.onSystemPop()
    
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .home)
}

@MainActor
@Test func testRouteMapConsistency() async throws {
    let _ = UIPilot<IntegrationRoute>(initial: .home)
    
    let routeMap: (IntegrationRoute) -> AnyView = { route in
        switch route {
        case .home:
            return AnyView(TestHomeView())
        case .profile(let userId):
            return AnyView(TestProfileView(userId: userId))
        case .settings:
            return AnyView(TestSettingsView())
        case .detail(let itemId):
            return AnyView(TestDetailView(itemId: itemId))
        }
    }
    
    // Test all routes can be mapped
    let _ = routeMap(.home)
    let _ = routeMap(.profile(userId: "123"))
    let _ = routeMap(.settings)
    let _ = routeMap(.detail(itemId: "item123"))
}

@MainActor
@Test func testNavigationStateConsistency() async throws {
    let pilot = UIPilot<IntegrationRoute>(initial: .home, debug: true)
    
    // Verify initial state
    #expect(pilot.canPopTo(.home) == .none)
    #expect(pilot.canPopTo(.profile(userId: "123")) == .routeNotFound)
    
    pilot.push(.profile(userId: "123"))
    pilot.push(.settings)
    
    // Verify state after pushes
    #expect(pilot.canPopTo(.home) == .none)
    #expect(pilot.canPopTo(.profile(userId: "123")) == .none)
    #expect(pilot.canPopTo(.settings) == .none)
    
    pilot.popTo(.home)
    
    // Verify state after popTo
    #expect(pilot.routes.count == 1)
    #expect(pilot.canPopTo(.home) == .none)
    #expect(pilot.canPopTo(.profile(userId: "123")) == .routeNotFound)
}
