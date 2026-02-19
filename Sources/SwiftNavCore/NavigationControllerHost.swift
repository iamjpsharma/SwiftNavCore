//
//  NavigationControllerHost.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 20/06/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

#if canImport(UIKit)
struct NavigationControllerHost<T: Equatable, Screen: View>: UIViewControllerRepresentable {
    let navTitle: String
    let navHidden: Bool
    let uipilot: UIPilot<T>
    let routeMap: (T) -> Screen

    func makeUIViewController(context: Context) -> UINavigationController {
        let nav = PopAwareUINavigationController()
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
    }

    static func dismantleUIViewController(_ uiViewController: UINavigationController, coordinator: ()) {
        uiViewController.viewControllers = []
        (uiViewController as? PopAwareUINavigationController)?.popHandler = nil
    }

    typealias UIViewControllerType = UINavigationController
}

class PopAwareUINavigationController: UINavigationController, UINavigationControllerDelegate {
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
#endif
