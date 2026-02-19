//
//  UIPilot.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 20/06/25.
//

import SwiftUI

@available(iOS 13.0, macOS 10.15, *)
public class UIPilot<T: Equatable>: ObservableObject {
    internal let logger: Logger
    internal var _routes: [T] = []

#if canImport(UIKit)
    internal var transitionInfo: (route: T, transition: NavigationTransition)?
#endif

    public var routes: [T] { _routes }

    public var onPush: ((T) -> Void)?
    public var onPopLast: ((Int, Bool) -> Void)?

    public init(initial: T? = nil, debug: Bool = false) {
        self.logger = debug ? DebugLog() : EmptyLog()
        logger.log("UIPilot - Initialized.")

        if let initial = initial {
            push(initial)
        }
    }

    public func push(_ route: T) {
        logger.log("UIPilot - Pushing \(route).")
        _routes.append(route)
        onPush?(route)
    }

    public func pop(animated: Bool = true) {
        guard !_routes.isEmpty else { return }
        let popped = _routes.removeLast()
        logger.log("UIPilot - Popped \(popped).")
        onPopLast?(1, animated)
    }

    public func popTo(_ route: T, inclusive: Bool = false, animated: Bool = true) {
        logger.log("UIPilot - popTo: \(route).")

        guard !_routes.isEmpty else {
            logger.log("UIPilot - Path is empty.")
            return
        }

        guard var found = _routes.lastIndex(where: { $0 == route }) else {
            logger.log("UIPilot - Route not found.")
            return
        }

        if !inclusive { found += 1 }
        let numToPop = (_routes.endIndex - found)
        _routes.removeLast(numToPop)
        onPopLast?(numToPop, animated)
    }

    public func canPopTo(_ route: T) -> PopFailureCases {
        logger.log("UIPilot: canPopTo \(route).")

        if _routes.isEmpty {
            logger.log("UIPilot - Path is empty.")
            return .pathEmpty
        }

        guard _routes.contains(route) else {
            logger.log("UIPilot - Route not found.")
            return .routeNotFound
        }

        return .none
    }

    public func onSystemPop() {
        guard !_routes.isEmpty else { return }
        let popped = _routes.removeLast()
        logger.log("UIPilot - System popped \(popped).")
    }
}
