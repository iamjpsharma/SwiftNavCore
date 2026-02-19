import Testing
@testable import SwiftNavCore

// Simple test enum without raw values
enum SimpleRoute: Equatable {
    case home
    case profile
}

@Test func testCoreUIPilotFunctionality() async throws {
    // Test empty initialization
    let pilot = UIPilot<SimpleRoute>()
    #expect(pilot.routes.isEmpty)
    
    // Test push
    pilot.push(.home)
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .home)
    
    // Test push another
    pilot.push(.profile)
    #expect(pilot.routes.count == 2)
    #expect(pilot.routes[1] == .profile)
    
    // Test pop
    pilot.pop()
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .home)
    
    // Test pop to empty
    pilot.pop()
    #expect(pilot.routes.isEmpty)
}

@Test func testUIPilotWithInitialRoute() async throws {
    let pilot = UIPilot<SimpleRoute>(initial: .home)
    #expect(pilot.routes.count == 1)
    #expect(pilot.routes[0] == .home)
}

@Test func testPopToFunctionality() async throws {
    let pilot = UIPilot<SimpleRoute>(initial: .home)
    pilot.push(.profile)
    pilot.push(.home)
    pilot.push(.profile)
    
    #expect(pilot.routes.count == 4)
    
    // Test popTo - should pop to the last occurrence of .home (index 2)
    // Since inclusive = false by default, it pops everything after index 2
    pilot.popTo(.home)
    #expect(pilot.routes.count == 3) // home, profile, home
    #expect(pilot.routes[2] == .home)
}

@Test func testCanPopToFunctionality() async throws {
    let pilot = UIPilot<SimpleRoute>(initial: .home)
    pilot.push(.profile)
    
    // Test can pop to existing route
    let result = pilot.canPopTo(.home)
    #expect(result == .none)
    
    // Test can pop to non-existent route
    let nonExistentResult = pilot.canPopTo(.profile)
    #expect(nonExistentResult == .none) // .profile exists
    
    // Test empty path
    let emptyPilot = UIPilot<SimpleRoute>()
    let emptyResult = emptyPilot.canPopTo(.home)
    #expect(emptyResult == .pathEmpty)
}
