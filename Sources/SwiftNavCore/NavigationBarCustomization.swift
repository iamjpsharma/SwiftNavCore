//
//  NavigationBarCustomization.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 28/11/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

#if canImport(UIKit)
public struct NavigationBarAppearance {
    public var backgroundColor: UIColor?
    public var foregroundColor: UIColor?
    public var tintColor: UIColor?
    public var shadowColor: UIColor?
    public var shadowImage: UIImage?
    public var backgroundImage: UIImage?
    public var isTranslucent: Bool = true
    public var prefersLargeTitles: Bool = false
    public var largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode = .automatic
    
    public init(
        backgroundColor: UIColor? = nil,
        foregroundColor: UIColor? = nil,
        tintColor: UIColor? = nil,
        shadowColor: UIColor? = nil,
        shadowImage: UIImage? = nil,
        backgroundImage: UIImage? = nil,
        isTranslucent: Bool = true,
        prefersLargeTitles: Bool = false,
        largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode = .automatic
    ) {
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.tintColor = tintColor
        self.shadowColor = shadowColor
        self.shadowImage = shadowImage
        self.backgroundImage = backgroundImage
        self.isTranslucent = isTranslucent
        self.prefersLargeTitles = prefersLargeTitles
        self.largeTitleDisplayMode = largeTitleDisplayMode
    }
    
    public static let `default` = NavigationBarAppearance()
    
    public static let clear = NavigationBarAppearance(
        backgroundColor: .clear,
        foregroundColor: .label,
        tintColor: .systemBlue,
        shadowColor: .clear,
        isTranslucent: true,
        prefersLargeTitles: false
    )
    
    public static let dark = NavigationBarAppearance(
        backgroundColor: .systemBackground,
        foregroundColor: .label,
        tintColor: .systemBlue,
        shadowColor: .separator,
        isTranslucent: false,
        prefersLargeTitles: true
    )
    
    public static let colored = NavigationBarAppearance(
        backgroundColor: .systemBlue,
        foregroundColor: .white,
        tintColor: .white,
        shadowColor: .clear,
        isTranslucent: false,
        prefersLargeTitles: false
    )
}

public struct NavigationBarButton {
    public enum Style {
        case plain
        case bordered
        case borderedProminent
        case done
    }
    
    public let title: String
    public let action: () -> Void
    public let style: Style
    public let image: UIImage?
    public let isEnabled: Bool
    
    public init(title: String, action: @escaping () -> Void, style: Style = .plain, 
                image: UIImage? = nil, isEnabled: Bool = true) {
        self.title = title
        self.action = action
        self.style = style
        self.image = image
        self.isEnabled = isEnabled
    }
}

public class NavigationBarCustomizer: ObservableObject {
    @Published public var appearance: NavigationBarAppearance = .default
    @Published public var leftButtons: [NavigationBarButton] = []
    @Published public var rightButtons: [NavigationBarButton] = []
    @Published public var backButtonHidden: Bool = false
    @Published public var backButtonTitle: String?
    @Published public var hidesBackButton: Bool = false
    
    public init() {}
    
    public func setAppearance(_ appearance: NavigationBarAppearance) {
        self.appearance = appearance
    }
    
    public func addLeftButton(_ button: NavigationBarButton) {
        leftButtons.append(button)
    }
    
    public func addRightButton(_ button: NavigationBarButton) {
        rightButtons.append(button)
    }
    
    public func clearLeftButtons() {
        leftButtons.removeAll()
    }
    
    public func clearRightButtons() {
        rightButtons.removeAll()
    }
    
    public func setBackButton(hidden: Bool, title: String? = nil) {
        backButtonHidden = hidden
        backButtonTitle = title
    }
}



// Environment keys for customization
private struct NavigationBarCustomizerKey: EnvironmentKey {
    static let defaultValue: NavigationBarCustomizer = NavigationBarCustomizer()
}

private struct NavigationBarAppearanceKey: EnvironmentKey {
    static let defaultValue: NavigationBarAppearance = .default
}

public extension EnvironmentValues {
    var navigationBarCustomizer: NavigationBarCustomizer {
        get { self[NavigationBarCustomizerKey.self] }
        set { self[NavigationBarCustomizerKey.self] = newValue }
    }
    
    var navigationBarAppearance: NavigationBarAppearance {
        get { self[NavigationBarAppearanceKey.self] }
        set { self[NavigationBarAppearanceKey.self] = newValue }
    }
}

// Enhanced NavigationControllerHost with customization
struct CustomizableNavigationControllerHost<T: Equatable, Screen: View>: UIViewControllerRepresentable {
    let navTitle: String
    let navHidden: Bool
    let uipilot: UIPilot<T>
    let routeMap: (T) -> Screen
    let appearance: NavigationBarAppearance
    let customizer: NavigationBarCustomizer

    func makeUIViewController(context: Context) -> UINavigationController {
        let nav = CustomizableUINavigationController()
        nav.popHandler = { uipilot.onSystemPop() }
        nav.stackSizeProvider = { uipilot.routes.count }
        
        // Apply appearance
        applyAppearance(to: nav, appearance: appearance)
        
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
        applyAppearance(to: uiViewController, appearance: appearance)
        updateNavigationItems(uiViewController)
        
        uiViewController.topViewController?.navigationItem.title = navTitle
        uiViewController.navigationBar.isHidden = navHidden
    }
    
    private func applyAppearance(to nav: UINavigationController, appearance: NavigationBarAppearance) {
        let navBar = nav.navigationBar
        
        // Standard appearance
        let standardAppearance = UINavigationBarAppearance()
        if let backgroundColor = appearance.backgroundColor {
            standardAppearance.backgroundColor = backgroundColor
        }
        if let foregroundColor = appearance.foregroundColor {
            standardAppearance.titleTextAttributes = [.foregroundColor: foregroundColor]
            standardAppearance.largeTitleTextAttributes = [.foregroundColor: foregroundColor]
        }
        if let tintColor = appearance.tintColor {
            navBar.tintColor = tintColor
        }
        if let shadowColor = appearance.shadowColor {
            standardAppearance.shadowColor = shadowColor
        }
        if let shadowImage = appearance.shadowImage {
            standardAppearance.shadowImage = shadowImage
        }
        if let backgroundImage = appearance.backgroundImage {
            standardAppearance.backgroundImage = backgroundImage
        }
        standardAppearance.configureWithTransparentBackground()

        
        // Scroll edge appearance
        let scrollEdgeAppearance = UINavigationBarAppearance()
        scrollEdgeAppearance.backgroundColor = appearance.backgroundColor
        scrollEdgeAppearance.titleTextAttributes = standardAppearance.titleTextAttributes
        scrollEdgeAppearance.largeTitleTextAttributes = standardAppearance.largeTitleTextAttributes

        
        navBar.standardAppearance = standardAppearance
        navBar.scrollEdgeAppearance = scrollEdgeAppearance
        navBar.compactAppearance = standardAppearance
        
        // Large titles
        navBar.prefersLargeTitles = appearance.prefersLargeTitles
        
        // Update existing navigation items
        for item in nav.viewControllers.compactMap({ $0.navigationItem }) {
            item.largeTitleDisplayMode = appearance.largeTitleDisplayMode
        }
    }
    
    private func updateNavigationItems(_ nav: UINavigationController) {
        guard let topItem = nav.topViewController?.navigationItem else { return }
        
        // Update back button
        if customizer.backButtonHidden {
            topItem.hidesBackButton = true
        } else {
            topItem.hidesBackButton = customizer.hidesBackButton
            if let backTitle = customizer.backButtonTitle {
                topItem.backButtonDisplayMode = .minimal
                // Note: Custom back button title requires more complex setup
            }
        }
        
        // Update left buttons
        topItem.leftBarButtonItems = customizer.leftButtons.map { button in
            UIBarButtonItem(
                title: button.title,
                image: button.image,
                primaryAction: UIAction { _ in button.action() },
                menu: nil
            )
        }
        
        // Update right buttons
        topItem.rightBarButtonItems = customizer.rightButtons.map { button in
            UIBarButtonItem(
                title: button.title,
                image: button.image,
                primaryAction: UIAction { _ in button.action() },
                menu: nil
            )
        }
    }

    static func dismantleUIViewController(_ uiViewController: UINavigationController, coordinator: ()) {
        uiViewController.viewControllers = []
        (uiViewController as? CustomizableUINavigationController)?.popHandler = nil
    }

    typealias UIViewControllerType = UINavigationController
}

class CustomizableUINavigationController: UINavigationController, UINavigationControllerDelegate {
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

// Style conversion
extension NavigationBarButton.Style {
    func toUIBarButtonItemStyle() -> UIBarButtonItem.Style {
        switch self {
        case .plain:
            return .plain
        case .bordered:
            return .bordered
        case .borderedProminent:
            return .done // Best approximation in UIKit
        case .done:
            return .done
        }
    }
}

// Enhanced UIPilotHost with customization
public struct UIPilotHostWithCustomization<T: Equatable, Screen: View>: View {
    @StateObject private var navigationStyle = NavigationStyle()
    @StateObject private var customizer = NavigationBarCustomizer()
    private let pilot: UIPilot<T>
    private let routeMap: (T) -> Screen
    private let appearance: NavigationBarAppearance

    public init(_ pilot: UIPilot<T>, appearance: NavigationBarAppearance = .default,
                @ViewBuilder _ routeMap: @escaping (T) -> Screen) {
        self.pilot = pilot
        self.routeMap = routeMap
        self.appearance = appearance
    }

    public var body: some View {
        CustomizableNavigationControllerHost(
            navTitle: navigationStyle.title,
            navHidden: navigationStyle.isHidden,
            uipilot: pilot,
            routeMap: routeMap,
            appearance: appearance,
            customizer: customizer
        )
        .environmentObject(pilot)
        .environment(\.uipNavigationStyle, navigationStyle)
        .environment(\.navigationBarCustomizer, customizer)
        .environment(\.navigationBarAppearance, appearance)
    }
}

// View modifiers for customization
public extension View {
    func navigationBarAppearance(_ appearance: NavigationBarAppearance) -> some View {
        environment(\.navigationBarAppearance, appearance)
    }
    
    func navigationBarButton(placement: NavigationBarPlacement = .trailing,
                           title: String, action: @escaping () -> Void,
                           style: NavigationBarButton.Style = .plain,
                           image: UIImage? = nil) -> some View {
        modifier(NavigationBarButtonModifier(
            placement: placement,
            button: NavigationBarButton(title: title, action: action, style: style, image: image)
        ))
    }
    
    func navigationBackButton(hidden: Bool, title: String? = nil) -> some View {
        modifier(NavigationBackButtonModifier(hidden: hidden, title: title))
    }
}

public enum NavigationBarPlacement {
    case leading
    case trailing
}

struct NavigationBarButtonModifier: ViewModifier {
    let placement: NavigationBarPlacement
    let button: NavigationBarButton
    @Environment(\.navigationBarCustomizer) private var customizer
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                switch placement {
                case .leading:
                    customizer.addLeftButton(button)
                case .trailing:
                    customizer.addRightButton(button)
                }
            }
            .onDisappear {
                switch placement {
                case .leading:
                    customizer.leftButtons.removeAll { $0.title == button.title }
                case .trailing:
                    customizer.rightButtons.removeAll { $0.title == button.title }
                }
            }
    }
}

struct NavigationBackButtonModifier: ViewModifier {
    let hidden: Bool
    let title: String?
    @Environment(\.navigationBarCustomizer) private var customizer
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                customizer.setBackButton(hidden: hidden, title: title)
            }
    }
}
#endif
