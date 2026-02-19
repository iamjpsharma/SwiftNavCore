//
//  TransitionAnimations.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 28/11/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

#if canImport(UIKit)
public enum NavigationTransition {
    case `default`
    case slide
    case fade
    case flip
    case curl
    case custom(UINavigationController.Operation)
    
    var operation: UINavigationController.Operation {
        switch self {
        case .default, .slide:
            return .push
        case .fade, .flip, .curl:
            return .push // These use different animations but same operation
        case .custom(let op):
            return op
        }
    }
    
    var animationOptions: UIView.AnimationOptions {
        switch self {
        case .default, .slide:
            return .curveEaseInOut
        case .fade:
            return .transitionCrossDissolve
        case .flip:
            return .transitionFlipFromRight
        case .curl:
            return .transitionCurlUp
        case .custom:
            return .curveEaseInOut
        }
    }
}

public class TransitionAnimator {
    public static let shared = TransitionAnimator()
    private init() {}
    
    public func animate(from fromVC: UIViewController, to toVC: UIViewController, 
                      transition: NavigationTransition, duration: TimeInterval = 0.3,
                      completion: @escaping () -> Void) {
        
        switch transition {
        case .default, .slide:
            animateSlide(from: fromVC, to: toVC, duration: duration, completion: completion)
        case .fade:
            animateFade(from: fromVC, to: toVC, duration: duration, completion: completion)
        case .flip:
            animateFlip(from: fromVC, to: toVC, duration: duration, completion: completion)
        case .curl:
            animateCurl(from: fromVC, to: toVC, duration: duration, completion: completion)
        case .custom:
            animateCustom(from: fromVC, to: toVC, duration: duration, completion: completion)
        }
    }
    
    private func animateSlide(from fromVC: UIViewController, to toVC: UIViewController,
                            duration: TimeInterval, completion: @escaping () -> Void) {
        UIView.transition(with: fromVC.view.superview ?? fromVC.view,
                        duration: duration,
                        options: .transitionCrossDissolve,
                        animations: {
            fromVC.view.alpha = 0
            toVC.view.alpha = 1
        }) { _ in
            completion()
        }
    }
    
    private func animateFade(from fromVC: UIViewController, to toVC: UIViewController,
                           duration: TimeInterval, completion: @escaping () -> Void) {
        UIView.transition(with: fromVC.view.superview ?? fromVC.view,
                        duration: duration,
                        options: .transitionCrossDissolve,
                        animations: {
            fromVC.view.alpha = 0
            toVC.view.alpha = 1
        }) { _ in
            completion()
        }
    }
    
    private func animateFlip(from fromVC: UIViewController, to toVC: UIViewController,
                           duration: TimeInterval, completion: @escaping () -> Void) {
        UIView.transition(with: fromVC.view.superview ?? fromVC.view,
                        duration: duration,
                        options: .transitionFlipFromRight,
                        animations: {
            fromVC.view.alpha = 0
            toVC.view.alpha = 1
        }) { _ in
            completion()
        }
    }
    
    private func animateCurl(from fromVC: UIViewController, to toVC: UIViewController,
                           duration: TimeInterval, completion: @escaping () -> Void) {
        UIView.transition(with: fromVC.view.superview ?? fromVC.view,
                        duration: duration,
                        options: .transitionCurlUp,
                        animations: {
            fromVC.view.alpha = 0
            toVC.view.alpha = 1
        }) { _ in
            completion()
        }
    }
    
    private func animateCustom(from fromVC: UIViewController, to toVC: UIViewController,
                             duration: TimeInterval, completion: @escaping () -> Void) {
        UIView.animate(withDuration: duration, animations: {
            fromVC.view.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            fromVC.view.alpha = 0
            
            toVC.view.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
            toVC.view.alpha = 1
        }) { _ in
            completion()
        }
    }
}

// Enhanced UIPilot with transition support
public extension UIPilot {
    func push(_ route: T, transition: NavigationTransition = .default) {
        logger.log("UIPilot - Pushing \(route) with transition: \(transition).")
        
        // Store transition info for the navigation controller
        transitionInfo = (route: route, transition: transition)
        _routes.append(route)
        onPush?(route)
    }
    
    func pop(animated: Bool = true, transition: NavigationTransition = .default) {
        guard !_routes.isEmpty else { return }
        let popped = _routes.removeLast()
        logger.log("UIPilot - Popped \(popped) with transition: \(transition).")
        
        transitionInfo = (route: popped, transition: transition)
        onPopLast?(1, animated)
    }
    
    func popTo(_ route: T, inclusive: Bool = false, animated: Bool = true, 
               transition: NavigationTransition = .default) {
        logger.log("UIPilot - popTo: \(route) with transition: \(transition).")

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
        
        transitionInfo = (route: route, transition: transition)
        onPopLast?(numToPop, animated)
    }
}



// Enhanced NavigationControllerHost with transition support
struct TransitionAwareNavigationControllerHost<T: Equatable, Screen: View>: UIViewControllerRepresentable {
    let navTitle: String
    let navHidden: Bool
    let uipilot: UIPilot<T>
    let routeMap: (T) -> Screen
    let defaultTransition: NavigationTransition

    func makeUIViewController(context: Context) -> UINavigationController {
        let nav = TransitionAwareUINavigationController()
        nav.defaultTransition = defaultTransition
        nav.popHandler = { uipilot.onSystemPop() }
        nav.stackSizeProvider = { uipilot.routes.count }

        for path in uipilot.routes {
            nav.pushViewController(UIHostingController(rootView: routeMap(path)), animated: true)
        }

        uipilot.onPush = { route in
            let transition = uipilot.transitionInfo?.transition ?? defaultTransition
            nav.pushViewController(UIHostingController(rootView: routeMap(route)), 
                                 animated: true, transition: transition)
        }

        uipilot.onPopLast = { count, animated in
            let transition = uipilot.transitionInfo?.transition ?? defaultTransition
            if count >= nav.viewControllers.count {
                nav.setViewControllers([], animated: animated, transition: transition)
            } else {
                let target = nav.viewControllers[nav.viewControllers.count - count - 1]
                nav.popToViewController(target, animated: animated, transition: transition)
            }
        }

        return nav
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        uiViewController.topViewController?.navigationItem.title = navTitle
        uiViewController.navigationBar.isHidden = navHidden
    }

    static func dismantleUIViewController(_ uiViewController: UINavigationController, coordinator: ()) {
        uiViewController.viewControllers = []
        (uiViewController as? TransitionAwareUINavigationController)?.popHandler = nil
    }

    typealias UIViewControllerType = UINavigationController
}

class TransitionAwareUINavigationController: UINavigationController, UINavigationControllerDelegate {
    var defaultTransition: NavigationTransition = .default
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
    
    // Custom push with transition
    func pushViewController(_ viewController: UIViewController, animated: Bool, transition: NavigationTransition) {
        if case .default = transition {
            pushViewController(viewController, animated: animated)
        } else {
            let animator = TransitionAnimator.shared
            viewController.view.alpha = 0
            
            pushViewController(viewController, animated: false)
            
            if let fromVC = viewControllers.dropLast().last {
                animator.animate(from: fromVC, to: viewController, 
                              transition: transition, duration: 0.3) {
                    // Animation complete
                }
            }
        }
    }
    
    // Custom pop with transition
    override func popViewController(animated: Bool) -> UIViewController? {
        return super.popViewController(animated: animated)
    }
    
    // Custom popToViewController with transition
    func popToViewController(_ viewController: UIViewController, animated: Bool, transition: NavigationTransition) {
        if case .default = transition {
            popToViewController(viewController, animated: animated)
        } else {
            let animator = TransitionAnimator.shared
            viewController.view.alpha = 0
            
            if let fromVC = topViewController {
                animator.animate(from: fromVC, to: viewController, 
                              transition: transition, duration: 0.3) {
                    self.popToViewController(viewController, animated: false)
                }
            }
        }
    }
    
    // Custom setViewControllers with transition
    func setViewControllers(_ viewControllers: [UIViewController], animated: Bool, transition: NavigationTransition) {
        if case .default = transition {
            setViewControllers(viewControllers, animated: animated)
        } else {
            let animator = TransitionAnimator.shared
            
            if let fromVC = self.topViewController, let toVC = viewControllers.last {
                toVC.view.alpha = 0
                
                animator.animate(from: fromVC, to: toVC, 
                              transition: transition, duration: 0.3) {
                    self.setViewControllers(viewControllers, animated: false)
                }
            } else {
                setViewControllers(viewControllers, animated: animated)
            }
        }
    }
}

// Enhanced UIPilotHost with transition support
public struct UIPilotHostWithTransitions<T: Equatable, Screen: View>: View {
    @StateObject private var navigationStyle = NavigationStyle()
    private let pilot: UIPilot<T>
    private let routeMap: (T) -> Screen
    private let defaultTransition: NavigationTransition

    public init(_ pilot: UIPilot<T>, defaultTransition: NavigationTransition = .default, 
                @ViewBuilder _ routeMap: @escaping (T) -> Screen) {
        self.pilot = pilot
        self.routeMap = routeMap
        self.defaultTransition = defaultTransition
    }

    public var body: some View {
        TransitionAwareNavigationControllerHost(
            navTitle: navigationStyle.title,
            navHidden: navigationStyle.isHidden,
            uipilot: pilot,
            routeMap: routeMap,
            defaultTransition: defaultTransition
        )
        .environmentObject(pilot)
        .environment(\.uipNavigationStyle, navigationStyle)
    }
}

// Convenience initializer for UIPilotHost
public extension UIPilotHost {
    init<T: Equatable, Screen: View>(_ pilot: UIPilot<T>, defaultTransition: NavigationTransition = .default,
                                     @ViewBuilder _ routeMap: @escaping (T) -> Screen) where T == Screen {
        self.init(pilot, routeMap)
    }
}
#endif
