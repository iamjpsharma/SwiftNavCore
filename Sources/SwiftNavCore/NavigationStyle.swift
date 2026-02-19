//
//  NavigationStyle.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 20/06/25.
//

import SwiftUI

public class NavigationStyle: ObservableObject {
    @Published public var isHidden = false
    public var isHiddenOwner: String = ""

    @Published public var title = ""
    public var titleOwner: String = ""

#if canImport(UIKit)
    @Published public var customizer: NavigationBarCustomizer = NavigationBarCustomizer()
#endif

    public init() {}
}

private struct NavigationTitleKey: EnvironmentKey {
    static let defaultValue: Binding<String> = .constant("")
}

private struct NavigationHiddenKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}

private struct NavigationStyleKey: EnvironmentKey {
    static let defaultValue: NavigationStyle = NavigationStyle()
}

public extension EnvironmentValues {
    var uipNavigationStyle: NavigationStyle {
        get { self[NavigationStyleKey.self] }
        set { self[NavigationStyleKey.self] = newValue }
    }

    var upNavigationHidden: Binding<Bool> {
        get { self[NavigationHiddenKey.self] }
        set { self[NavigationHiddenKey.self] = newValue }
    }

    var upNavigationTitle: Binding<String> {
        get { self[NavigationTitleKey.self] }
        set { self[NavigationTitleKey.self] = newValue }
    }
}
