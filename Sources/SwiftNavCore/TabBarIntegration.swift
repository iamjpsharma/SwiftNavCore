//
//  TabBarIntegration.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 28/11/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

#if canImport(UIKit)
public protocol TabRoute: Equatable {
    var tabItem: UITabBarItem { get }
    var isTabRoot: Bool { get }
}

public extension TabRoute {
    var isTabRoot: Bool { false }
}

public class TabManager: ObservableObject {
    @Published public var selectedTab: Int = 0
    @Published public var tabItems: [UITabBarItem] = []
    @Published public var tabBarHidden: Bool = false
    @Published public var tabBarStyle: UITabBarAppearance = UITabBarAppearance()
    
    public static let shared = TabManager()
    
    public init() {}
    
    public func setTabItems(_ items: [UITabBarItem]) {
        self.tabItems = items
    }
    
    public func selectTab(at index: Int) {
        guard index < tabItems.count else { return }
        selectedTab = index
    }
    
    public func hideTabBar(_ hidden: Bool) {
        tabBarHidden = hidden
    }
    
    public func configureTabBar(backgroundColor: UIColor? = nil,
                               selectedItemTintColor: UIColor? = nil,
                               unselectedItemTintColor: UIColor? = nil,
                               barTintColor: UIColor? = nil) {
        let appearance = UITabBarAppearance()
        
        if let backgroundColor = backgroundColor {
            appearance.backgroundColor = backgroundColor
        }
        if let selectedItemTintColor = selectedItemTintColor {
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: selectedItemTintColor]
            appearance.stackedLayoutAppearance.selected.iconColor = selectedItemTintColor
        }
        if let unselectedItemTintColor = unselectedItemTintColor {
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: unselectedItemTintColor]
            appearance.stackedLayoutAppearance.normal.iconColor = unselectedItemTintColor
        }
        if let barTintColor = barTintColor {
            appearance.backgroundColor = barTintColor
        }
        
        self.tabBarStyle = appearance
    }
}

// Enhanced UIPilot with tab support
public extension UIPilot where T: TabRoute {
    func pushToTab(_ route: T) {
        // Find if this is a tab root route
        if let tabIndex = tabItems.firstIndex(where: { $0.isTabRoot && $0 == route }) {
            // Navigate to tab
            tabManager.selectTab(at: tabIndex)
            // Clear navigation stack for this tab
            _routes = [route]
        } else {
            // Regular push
            push(route)
        }
    }
    
    func popToTabRoot() {
        guard let currentTab = currentTabRoot else { return }
        popTo(currentTab)
    }
    
    var currentTabRoot: T? {
        return _routes.first { $0.isTabRoot }
    }
    
    var tabManager: TabManager {
        return TabManager.shared
    }
    
    private var tabItems: [T] {
        return _routes.filter { $0.isTabRoot }
    }
}

// Tab-aware navigation controller host
struct TabAwareNavigationControllerHost<T: Equatable & TabRoute, Screen: View>: UIViewControllerRepresentable {
    let navTitle: String
    let navHidden: Bool
    let uipilot: UIPilot<T>
    let routeMap: (T) -> Screen
    let tabManager: TabManager

    func makeUIViewController(context: Context) -> UINavigationController {
        let nav = TabAwareUINavigationController()
        nav.tabManager = tabManager
        nav.popHandler = { uipilot.onSystemPop() }
        nav.stackSizeProvider = { uipilot.routes.count }

        for path in uipilot.routes {
            nav.pushViewController(UIHostingController(rootView: routeMap(path)), animated: true)
        }

        uipilot.onPush = { route in
            nav.pushViewController(UIHostingController(rootView: routeMap(route)), animated: true)
        }

        uipilot.onPopLast = { count, animated in
            if count >= nav.viewControllers.count {
                nav.viewControllers = []
            } else {
                let target = nav.viewControllers[nav.viewControllers.count - count - 1]
                nav.popToViewController(target, animated: animated)
            }
        }

        return nav
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        uiViewController.topViewController?.navigationItem.title = navTitle
        uiViewController.navigationBar.isHidden = navHidden
        
        // Update tab bar visibility
        uiViewController.tabBarController?.tabBar.isHidden = tabManager.tabBarHidden
    }

    static func dismantleUIViewController(_ uiViewController: UINavigationController, coordinator: ()) {
        uiViewController.viewControllers = []
        (uiViewController as? TabAwareUINavigationController)?.popHandler = nil
    }

    typealias UIViewControllerType = UINavigationController
}

class TabAwareUINavigationController: UINavigationController, UINavigationControllerDelegate {
    var tabManager: TabManager?
    var popHandler: (() -> Void)?
    var stackSizeProvider: (() -> Int)?

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
    }

    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        if let stackSize = stackSizeProvider, stackSize() > navigationController.viewControllers.count {
            popHandler?()
        }
    }
}

// Tab Bar Controller Host
public struct TabBarHost<T: TabRoute, Screen: View>: UIViewControllerRepresentable {
    let tabManager: TabManager
    let pilot: UIPilot<T>
    let routeMap: (T) -> Screen
    let tabRoutes: [T]

    public init(tabManager: TabManager = TabManager.shared,
                pilot: UIPilot<T>,
                tabRoutes: [T],
                @ViewBuilder routeMap: @escaping (T) -> Screen) {
        self.tabManager = tabManager
        self.pilot = pilot
        self.tabRoutes = tabRoutes
        self.routeMap = routeMap
    }

    public func makeUIViewController(context: Context) -> UITabBarController {
        let tabBarController = CustomizableTabBarController()
        tabBarController.tabManager = tabManager
        
        // Create navigation controllers for each tab
        let viewControllers = tabRoutes.enumerated().map { index, route in
            let nav = TabAwareUINavigationController()
            nav.tabManager = tabManager
            nav.popHandler = { pilot.onSystemPop() }
            nav.stackSizeProvider = { pilot.routes.count }
            
            // Push initial route
            nav.pushViewController(UIHostingController(rootView: routeMap(route)), animated: true)
            
            nav.tabBarItem = route.tabItem
            nav.title = route.tabItem.title
            
            return nav
        }
        
        tabBarController.setViewControllers(viewControllers, animated: false)
        tabBarController.selectedIndex = tabManager.selectedTab
        
        // Apply tab bar appearance
        tabBarController.tabBar.standardAppearance = tabManager.tabBarStyle
        tabBarController.tabBar.scrollEdgeAppearance = tabManager.tabBarStyle
        
        return tabBarController
    }

    public func updateUIViewController(_ uiViewController: UITabBarController, context: Context) {
        uiViewController.selectedIndex = tabManager.selectedTab
        uiViewController.tabBar.isHidden = tabManager.tabBarHidden
        
        // Update appearance
        uiViewController.tabBar.standardAppearance = tabManager.tabBarStyle
        uiViewController.tabBar.scrollEdgeAppearance = tabManager.tabBarStyle
    }

    public static func dismantleUIViewController(_ uiViewController: UITabBarController, coordinator: ()) {
        // Cleanup if needed
    }

    public typealias UIViewControllerType = UITabBarController
}

class CustomizableTabBarController: UITabBarController {
    var tabManager: TabManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
    }
}

extension CustomizableTabBarController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        tabManager?.selectedTab = tabBarController.selectedIndex
    }
}

// Enhanced UIPilotHost with tab support
public struct UIPilotHostWithTabs<T: TabRoute, Screen: View>: View {
    @StateObject private var navigationStyle = NavigationStyle()
    @StateObject private var tabManager = TabManager()
    private let pilot: UIPilot<T>
    private let routeMap: (T) -> Screen
    private let tabRoutes: [T]

    public init(_ pilot: UIPilot<T>, tabRoutes: [T],
                @ViewBuilder _ routeMap: @escaping (T) -> Screen) {
        self.pilot = pilot
        self.tabRoutes = tabRoutes
        self.routeMap = routeMap
    }

    public var body: some View {
        TabBarHost(tabManager: tabManager, pilot: pilot, tabRoutes: tabRoutes, routeMap: routeMap)
            .environmentObject(pilot)
            .environmentObject(tabManager)
            .environment(\.uipNavigationStyle, navigationStyle)
    }
}

// View modifiers for tab bar customization
public extension View {
    func tabBarItem(title: String, image: UIImage?, selectedImage: UIImage? = nil, tag: Int = 0) -> some View {
        modifier(TabBarItemModifier(
            title: title,
            image: image,
            selectedImage: selectedImage,
            tag: tag
        ))
    }
    
    func tabBarHidden(_ hidden: Bool) -> some View {
        environment(\.tabBarHidden, hidden)
    }
    
    func configureTabBar(backgroundColor: UIColor? = nil,
                         selectedItemTintColor: UIColor? = nil,
                         unselectedItemTintColor: UIColor? = nil,
                         barTintColor: UIColor? = nil) -> some View {
        modifier(TabBarConfigurationModifier(
            backgroundColor: backgroundColor,
            selectedItemTintColor: selectedItemTintColor,
            unselectedItemTintColor: unselectedItemTintColor,
            barTintColor: barTintColor
        ))
    }
}

struct TabBarItemModifier: ViewModifier {
    let title: String
    let image: UIImage?
    let selectedImage: UIImage?
    let tag: Int
    
    func body(content: Content) -> some View {
        content
            .tabItem {
                if let image = image {
                    Image(uiImage: image)
                }
                Text(title)
            }
            .tag(tag)
    }
}

struct TabBarConfigurationModifier: ViewModifier {
    let backgroundColor: UIColor?
    let selectedItemTintColor: UIColor?
    let unselectedItemTintColor: UIColor?
    let barTintColor: UIColor?
    
    @Environment(\.tabManager) private var tabManager
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                tabManager.configureTabBar(
                    backgroundColor: backgroundColor,
                    selectedItemTintColor: selectedItemTintColor,
                    unselectedItemTintColor: unselectedItemTintColor,
                    barTintColor: barTintColor
                )
            }
    }
}

// Environment keys
private struct TabManagerKey: EnvironmentKey {
    static let defaultValue: TabManager = TabManager()
}

private struct TabBarHiddenKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

public extension EnvironmentValues {
    var tabManager: TabManager {
        get { self[TabManagerKey.self] }
        set { self[TabManagerKey.self] = newValue }
    }
    
    var tabBarHidden: Bool {
        get { self[TabBarHiddenKey.self] }
        set { self[TabBarHiddenKey.self] = newValue }
    }
}

// Utility for creating tab items
public extension UITabBarItem {
    static func create(title: String, image: UIImage?, selectedImage: UIImage? = nil, tag: Int = 0) -> UITabBarItem {
        let item = UITabBarItem(title: title, image: image, tag: tag)
        item.selectedImage = selectedImage
        return item
    }
}

// Example usage helper
public struct TabRouteHelper {
    public static func createTabRoutes<T: TabRoute>(routes: [T]) -> [T] {
        return routes.filter { $0.isTabRoot }
    }
    
    public static func findTabIndex<T: TabRoute>(routes: [T], targetRoute: T) -> Int? {
        return routes.firstIndex { $0.isTabRoot && $0 == targetRoute }
    }
}
#endif
