import Testing
@testable import SwiftNavCore

// Test enum for navigation routes
enum TestRoute: Equatable {
    case home
    case profile
    case settings
    case details(String)
}

@Test func testUIPilotInitialization() async throws {
    // Test empty initialization
    let pilot = UIPilot<TestRoute>(debug: true)
    #expect(pilot.routes.isEmpty)
    
    // Test initialization with initial route
    let pilotWithInitial = UIPilot<TestRoute>(initial: .home)
    #expect(pilotWithInitial.routes.count == 1)
    #expect(pilotWithInitial.routes[0] == .home)
}

@Test func testPushOperation() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    
    pilot.push(.home)
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .home)
    
    pilot.push(.profile)
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes[1] == .profile)
    
    pilot.push(.details("test"))
    #expect(pilot.routes.count == 3)
    #expect(pilot.routes[2] == .details("test"))
}

@Test func testPopOperation() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    pilot.push(.home)
    pilot.push(.profile)
    pilot.push(.settings)
    
    // Test single pop
    pilot.pop()
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes.last == .profile)
    
    pilot.pop()
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes.last == .home)
    
    // Test pop on single route
    pilot.pop()
    #expect(pilot.routes.isEmpty)
    
    // Test pop on empty stack (should not crash)
    pilot.pop()
    #expect(pilot.routes.isEmpty)
}

@Test func testPopToOperation() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    pilot.push(.home)
    pilot.push(.profile)
    pilot.push(.settings)
    pilot.push(.details("test"))
    
    // Test pop to specific route (exclusive)
    pilot.popTo(.profile)
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes.last == .profile)
    
    // Reset stack
    pilot.push(.settings)
    pilot.push(.details("test2"))
    
    // Test pop to specific route (inclusive)
    pilot.popTo(.settings, inclusive: true)
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes.last == .profile)
}

@Test func testCanPopTo() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    
    // Test empty path
    #expect(pilot.canPopTo(.home) == .pathEmpty)
    
    pilot.push(.home)
    pilot.push(.profile)
    
    // Test route not found
    #expect(pilot.canPopTo(.settings) == .routeNotFound)
    
    // Test successful case
    #expect(pilot.canPopTo(.home) == .none)
    #expect(pilot.canPopTo(.profile) == .none)
}

@Test func testOnSystemPop() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    pilot.push(.home)
    pilot.push(.profile)
    
    pilot.onSystemPop()
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes.last == .home)
    
    pilot.onSystemPop()
    #expect(pilot.routes.isEmpty)
    
    // Test on empty stack
    pilot.onSystemPop()
    #expect(pilot.routes.isEmpty)
}

@Test func testCallbacks() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    
    var pushedRoutes: [TestRoute] = []
    var popCounts: [(Int, Bool)] = []
    
    pilot.onPush = { route in
        pushedRoutes.append(route)
    }
    
    pilot.onPopLast = { count, animated in
        popCounts.append((count, animated))
    }
    
    // Test push callback
    pilot.push(.home)
    #expect(pushedRoutes.count == 1)
    #expect(pushedRoutes[0] == .home)
    
    // Test pop callback
    pilot.pop()
    #expect(popCounts.count == 1)
    #expect(popCounts[0].0 == 1)
    #expect(popCounts[0].1 == true)
    
    // Test popTo callback
    pilot.push(.profile)
    pilot.push(.settings)
    pilot.push(.details("test"))
    
    pilot.popTo(.profile)
    #expect(popCounts.count == 2)
    #expect(popCounts[1].0 == 2) // Should pop 2 routes
}

@Test func testComplexRouteTypes() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    
    pilot.push(.details("item1"))
    pilot.push(.details("item2"))
    pilot.push(.settings)
    
    #expect(pilot.routes.count == 3)
    #expect(pilot.routes[0] == .details("item1"))
    #expect(pilot.routes[1] == .details("item2"))
    #expect(pilot.routes[2] == .settings)
    
    // Test pop to complex route
    pilot.popTo(.details("item1"))
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .details("item1"))
}

@Test func testPopToInclusiveEdgeCases() async throws {
    let pilot = UIPilot<TestRoute>(debug: true)
    pilot.push(.home)
    pilot.push(.profile)
    
    // Test inclusive pop to last route
    pilot.popTo(.profile, inclusive: true)
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes.last == .home)
    
    // Test inclusive pop to first route
    pilot.popTo(.home, inclusive: true)
    #expect(pilot.routes.isEmpty)
}
