//
//  ModalPresentation.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 28/11/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

#if canImport(UIKit)
public enum ModalPresentationStyle {
    case automatic
    case fullScreen
    case pageSheet
    case formSheet
    case currentContext
    case custom(UIViewControllerTransitioningDelegate)
    case overFullScreen
    case overCurrentContext
    case popover
}

public enum ModalTransitionStyle {
    case coverVertical
    case crossDissolve
    case flipHorizontal
    case partialCurl
    case custom
}

public struct ModalConfiguration {
    public let presentationStyle: ModalPresentationStyle
    public let transitionStyle: ModalTransitionStyle
    public let isModalInPresentation: Bool
    public let prefersStatusBarHidden: Bool
    public let animated: Bool
    
    public init(presentationStyle: ModalPresentationStyle = .automatic,
                transitionStyle: ModalTransitionStyle = .coverVertical,
                isModalInPresentation: Bool = false,
                prefersStatusBarHidden: Bool = false,
                animated: Bool = true) {
        self.presentationStyle = presentationStyle
        self.transitionStyle = transitionStyle
        self.isModalInPresentation = isModalInPresentation
        self.prefersStatusBarHidden = prefersStatusBarHidden
        self.animated = animated
    }
    
    public static let `default` = ModalConfiguration()
    
    public static let fullScreen = ModalConfiguration(
        presentationStyle: .fullScreen,
        transitionStyle: .coverVertical
    )
    
    public static let formSheet = ModalConfiguration(
        presentationStyle: .formSheet,
        transitionStyle: .coverVertical
    )
    
    public static let popover = ModalConfiguration(
        presentationStyle: .popover,
        transitionStyle: .coverVertical
    )
}

public class ModalManager: ObservableObject {
    @Published public var presentedModals: [UUID] = []
    @Published public var modalConfigurations: [UUID: ModalConfiguration] = [:]
    
    public init() {}
    
    public func presentModal<T: View>(_ modal: T, configuration: ModalConfiguration = .default) -> UUID {
        let modalId = UUID()
        presentedModals.append(modalId)
        modalConfigurations[modalId] = configuration
        return modalId
    }
    
    public func dismissModal(_ modalId: UUID) {
        presentedModals.removeAll { $0 == modalId }
        modalConfigurations.removeValue(forKey: modalId)
    }
    
    public func dismissAllModals() {
        presentedModals.removeAll()
        modalConfigurations.removeAll()
    }
    
    public func configuration(for modalId: UUID) -> ModalConfiguration? {
        return modalConfigurations[modalId]
    }
}

// Modal Presenter
public struct ModalPresenter<Content: View>: UIViewControllerRepresentable {
    let content: Content
    let configuration: ModalConfiguration
    let onDismiss: (() -> Void)?
    
    public init(content: Content, configuration: ModalConfiguration = .default, onDismiss: (() -> Void)? = nil) {
        self.content = content
        self.configuration = configuration
        self.onDismiss = onDismiss
    }
    
    public func makeUIViewController(context: Context) -> UIHostingController<Content> {
        let hostingController = UIHostingController(rootView: content)
        
        // Configure modal presentation
        switch configuration.presentationStyle {
        case .automatic:
            hostingController.modalPresentationStyle = .automatic
        case .fullScreen:
            hostingController.modalPresentationStyle = .fullScreen
        case .pageSheet:
            hostingController.modalPresentationStyle = .pageSheet
        case .formSheet:
            hostingController.modalPresentationStyle = .formSheet
        case .currentContext:
            hostingController.modalPresentationStyle = .currentContext
        case .custom(let transitioningDelegate):
            hostingController.modalPresentationStyle = .custom
            hostingController.transitioningDelegate = transitioningDelegate
        case .overFullScreen:
            hostingController.modalPresentationStyle = .overFullScreen
        case .overCurrentContext:
            hostingController.modalPresentationStyle = .overCurrentContext
        case .popover:
            hostingController.modalPresentationStyle = .popover
        }
        
        // Configure modal transition
        switch configuration.transitionStyle {
        case .coverVertical:
            hostingController.modalTransitionStyle = .coverVertical
        case .crossDissolve:
            hostingController.modalTransitionStyle = .crossDissolve
        case .flipHorizontal:
            hostingController.modalTransitionStyle = .flipHorizontal
        case .partialCurl:
            hostingController.modalTransitionStyle = .partialCurl
        case .custom:
            hostingController.modalTransitionStyle = .coverVertical // Default for custom
        }
        
        hostingController.isModalInPresentation = configuration.isModalInPresentation
        
        return hostingController
    }
    
    public func updateUIViewController(_ uiViewController: UIHostingController<Content>, context: Context) {
        // Update if needed
    }
    
    public static func dismantleUIViewController(_ uiViewController: UIHostingController<Content>, coordinator: ()) {
        // Cleanup if needed
    }
}
#endif

#if canImport(UIKit)
// Enhanced UIPilot with modal support
public extension UIPilot {
    func presentModal<T: View>(_ modal: T, configuration: ModalConfiguration = .default, onDismiss: (() -> Void)? = nil) {
        let modalPresenter = ModalPresenter(content: modal, configuration: configuration, onDismiss: onDismiss)
        
        // This would need to be presented from the current view controller
        // In a real implementation, you'd need access to the presenting view controller
        logger.log("UIPilot - Presenting modal with configuration: \(configuration)")
    }
    
    func dismissModal() {
        logger.log("UIPilot - Dismissing modal")
        // Implementation would dismiss the top modal
    }
}

// Modal Host View
public struct ModalHost<T: Equatable, Screen: View>: View {
    @StateObject private var modalManager = ModalManager()
    @StateObject private var navigationStyle = NavigationStyle()
    private let pilot: UIPilot<T>
    private let routeMap: (T) -> Screen
    
    public init(_ pilot: UIPilot<T>, @ViewBuilder _ routeMap: @escaping (T) -> Screen) {
        self.pilot = pilot
        self.routeMap = routeMap
    }
    
    public var body: some View {
        UIPilotHost(pilot, routeMap)
            .environmentObject(modalManager)
            .environmentObject(navigationStyle)
    }
}

// View modifiers for modal presentation
public extension View {
    func presentModal<Content: View>(
        isPresented: Binding<Bool>,
        configuration: ModalConfiguration = .default,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented) {
            ModalPresenter(content: content(), configuration: configuration)
        }
    }
    
    func presentFullScreenModal<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        fullScreenCover(isPresented: isPresented) {
            ModalPresenter(content: content(), configuration: .fullScreen)
        }
    }
    
    func presentFormSheetModal<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented) {
            ModalPresenter(content: content(), configuration: .formSheet)
        }
    }
    
    func presentPopoverModal<Content: View>(
        isPresented: Binding<Bool>,
        arrowEdge: Edge = .bottom,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        sheet(isPresented: isPresented) {
            ModalPresenter(content: content(), configuration: .popover)
        }
    }
}

// Environment keys for modal management
private struct ModalManagerKey: EnvironmentKey {
    static let defaultValue: ModalManager = ModalManager()
}

public extension EnvironmentValues {
    var modalManager: ModalManager {
        get { self[ModalManagerKey.self] }
        set { self[ModalManagerKey.self] = newValue }
    }
}

// Modal View Modifier
public struct ModalViewModifier<ModalContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let configuration: ModalConfiguration
    let modalContent: ModalContent
    
    public func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented) {
                ModalPresenter(content: modalContent, configuration: configuration)
            }
    }
}

// Convenience methods for common modal presentations
public extension View {
    func modal<Content: View>(
        isPresented: Binding<Bool>,
        style: ModalPresentationStyle = .automatic,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let configuration = ModalConfiguration(presentationStyle: style)
        return modifier(ModalViewModifier(isPresented: isPresented, configuration: configuration, modalContent: content()))
    }
    
    func fullScreenModal<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        modal(isPresented: isPresented, style: .fullScreen, content: content)
    }
    
    func formSheetModal<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        modal(isPresented: isPresented, style: .formSheet, content: content)
    }
    
    func popoverModal<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        modal(isPresented: isPresented, style: .popover, content: content)
    }
}

// Alert and Action Sheet support
public extension UIPilot {
    func showAlert(title: String, message: String, actions: [UIAlertAction] = []) {
        logger.log("UIPilot - Showing alert: \(title)")
        // Implementation would present alert from current view controller
    }
    
    func showActionSheet(title: String?, message: String?, actions: [UIAlertAction] = []) {
        logger.log("UIPilot - Showing action sheet: \(title ?? "")")
        // Implementation would present action sheet from current view controller
    }
}

// Utility for creating alert actions
public extension UIAlertAction {
    static func create(title: String, style: Style = .default, handler: (() -> Void)? = nil) -> UIAlertAction {
        return UIAlertAction(title: title, style: style) { _ in
            handler?()
        }
    }
}

// Modal Stack Manager for complex modal hierarchies
public class ModalStackManager: ObservableObject {
    @Published public var modalStack: [UUID] = []
    @Published public var modalData: [UUID: Any] = [:]
    
    public init() {}
    
    public func pushModal<T>(_ modal: T, configuration: ModalConfiguration = .default) -> UUID {
        let modalId = UUID()
        modalStack.append(modalId)
        modalData[modalId] = (modal, configuration)
        return modalId
    }
    
    public func popModal() -> UUID? {
        guard let modalId = modalStack.last else { return nil }
        modalStack.removeLast()
        modalData.removeValue(forKey: modalId)
        return modalId
    }
    
    public func popToModal(_ modalId: UUID) {
        guard let index = modalStack.firstIndex(of: modalId) else { return }
        let modalsToRemove = modalStack[index...]
        for id in modalsToRemove {
            modalData.removeValue(forKey: id)
        }
        modalStack = Array(modalStack[..<index])
    }
    
    public func popToRootModal() {
        guard let rootModalId = modalStack.first else { return }
        popToModal(rootModalId)
    }
    
    public func dismissAllModals() {
        modalStack.removeAll()
        modalData.removeAll()
    }
    
    public var topModal: UUID? {
        return modalStack.last
    }
    
    public var modalCount: Int {
        return modalStack.count
    }
}

// Environment integration for modal stack
private struct ModalStackManagerKey: EnvironmentKey {
    static let defaultValue: ModalStackManager = ModalStackManager()
}

public extension EnvironmentValues {
    var modalStackManager: ModalStackManager {
        get { self[ModalStackManagerKey.self] }
        set { self[ModalStackManagerKey.self] = newValue }
    }
}
#endif
