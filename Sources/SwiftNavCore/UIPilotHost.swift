//
//  UIPilotHost.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 20/06/25.
//

import SwiftUI

public struct UIPilotHost<T: Equatable, Screen: View>: View {
    @StateObject private var navigationStyle = NavigationStyle()
    private let pilot: UIPilot<T>
    private let routeMap: (T) -> Screen

    public init(_ pilot: UIPilot<T>, @ViewBuilder _ routeMap: @escaping (T) -> Screen) {
        self.pilot = pilot
        self.routeMap = routeMap
    }

    public var body: some View {
        #if canImport(UIKit)
        NavigationControllerHost(
            navTitle: navigationStyle.title,
            navHidden: navigationStyle.isHidden,
            uipilot: pilot,
            routeMap: routeMap
        )
        .environmentObject(pilot)
        .environment(\.uipNavigationStyle, navigationStyle)
        #else
        // macOS Fallback: Render the last route in the stack
        ZStack {
            if let lastRoute = pilot.routes.last {
                routeMap(lastRoute)
            } else {
                // If no routes, show nothing or defined initial view
                Color.clear
            }
        }
        .environmentObject(pilot)
        .environment(\.uipNavigationStyle, navigationStyle)
        #endif
    }
}
