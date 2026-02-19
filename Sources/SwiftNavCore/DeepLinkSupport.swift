//
//  DeepLinkSupport.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 28/11/25.
//

import SwiftUI
import Foundation

public protocol DeepLinkRoute {
    var path: String { get }
    static func from(path: String, parameters: [String: String]) -> Self?
}

public extension UIPilot where T: DeepLinkRoute {
    func navigate(to deepLink: String) -> Bool {
        let components = parseDeepLink(deepLink)
        guard let route = T.from(path: components.path, parameters: components.parameters) else {
            return false
        }
        
        push(route)
        return true
    }
    
    func navigateAndReplace(to deepLink: String) -> Bool {
        let components = parseDeepLink(deepLink)
        guard let route = T.from(path: components.path, parameters: components.parameters) else {
            return false
        }
        
        // Clear current stack and push new route
        _routes = [route]
        onPush?(route)
        return true
    }
    
    private func parseDeepLink(_ deepLink: String) -> (path: String, parameters: [String: String]) {
        var path = deepLink
        var parameters: [String: String] = [:]
        
        // Remove scheme if present
        if let schemeRange = deepLink.range(of: "://") {
            path = String(deepLink[schemeRange.upperBound...])
        }
        
        // Split path and query
        let components = path.components(separatedBy: "?")
        path = components[0]
        
        if components.count > 1 {
            let queryString = components[1]
            let pairs = queryString.components(separatedBy: "&")
            
            for pair in pairs {
                let keyValue = pair.components(separatedBy: "=")
                if keyValue.count == 2 {
                    parameters[keyValue[0]] = keyValue[1].removingPercentEncoding ?? keyValue[1]
                }
            }
        }
        
        return (path: path, parameters: parameters)
    }
}

@available(iOS 13.0, macOS 10.15, *)
public struct DeepLinkHandler: ViewModifier {
    let pilot: any UIPilotProtocol
    let onDeepLink: (String) -> Bool
    
    public func body(content: Content) -> some View {
        Group {
            if #available(iOS 14.0, macOS 11.0, *) {
                content
                    .onOpenURL { url in
                        handleDeepLink(url.absoluteString)
                    }
            } else {
                content
            }
        }
            .onReceive(NotificationCenter.default.publisher(for: .deepLink)) { notification in
                if let deepLink = notification.userInfo?["deepLink"] as? String {
                    handleDeepLink(deepLink)
                }
            }
    }
    
    private func handleDeepLink(_ deepLink: String) {
        _ = onDeepLink(deepLink)
    }
}

@available(iOS 13.0, macOS 10.15, *)
public extension View {
    func handleDeepLinks<T: DeepLinkRoute>(pilot: UIPilot<T>) -> some View {
        modifier(DeepLinkHandler(pilot: pilot) { deepLink in
            return pilot.navigate(to: deepLink)
        })
    }
    
    func handleDeepLinks<T: DeepLinkRoute>(pilot: UIPilot<T>, onDeepLink: @escaping (String) -> Bool) -> some View {
        modifier(DeepLinkHandler(pilot: pilot, onDeepLink: onDeepLink))
    }
}

// Protocol for generic pilot handling
public protocol UIPilotProtocol {
    func push(_ route: Any)
    var routes: [Any] { get }
}

extension UIPilot: UIPilotProtocol where T: DeepLinkRoute {
    public func push(_ route: Any) {
        if let typedRoute = route as? T {
            push(typedRoute)
        }
    }
    
    public var routes: [Any] {
        _routes as [Any]
    }
}

// Notification extension
public extension Notification.Name {
    static let deepLink = Notification.Name("DeepLink")
}

// Utility for posting deep links
public struct DeepLinkPoster {
    public static func post(_ deepLink: String) {
        NotificationCenter.default.post(
            name: .deepLink,
            object: nil,
            userInfo: ["deepLink": deepLink]
        )
    }
}
