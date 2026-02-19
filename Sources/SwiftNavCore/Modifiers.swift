//
//  Modifiers.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 20/06/25.
//

import SwiftUI

public struct NavTitleModifier: ViewModifier {
    let title: String
    @State private var id = UUID().uuidString
    @State private var initialValue: String = ""
    @Environment(\.uipNavigationStyle) private var navStyle

    public func body(content: Content) -> some View {
        if navStyle.titleOwner == id && navStyle.title != title {
            DispatchQueue.main.async {
                navStyle.title = title
            }
        }

        return content
            .onAppear {
                initialValue = navStyle.title
                navStyle.title = title
                navStyle.titleOwner = id
            }
            .onDisappear {
                if navStyle.titleOwner == id {
                    navStyle.title = initialValue
                    navStyle.titleOwner = ""
                }
            }
    }
}

public struct NavHiddenModifier: ViewModifier {
    let isHidden: Bool
    @State private var id = UUID().uuidString
    @State private var initialValue: Bool = false
    @Environment(\.uipNavigationStyle) private var navStyle

    public func body(content: Content) -> some View {
        if navStyle.isHiddenOwner == id && navStyle.isHidden != isHidden {
            DispatchQueue.main.async {
                navStyle.isHidden = isHidden
            }
        }

        return content
            .onAppear {
                initialValue = navStyle.isHidden
                navStyle.isHidden = isHidden
                navStyle.isHiddenOwner = id
            }
            .onDisappear {
                if navStyle.isHiddenOwner == id {
                    navStyle.isHidden = initialValue
                    navStyle.isHiddenOwner = ""
                }
            }
    }
}

public extension View {
    func uipNavigationBarHidden(_ hidden: Bool) -> some View {
        modifier(NavHiddenModifier(isHidden: hidden))
    }

    func uipNavigationTitle(_ title: String) -> some View {
        modifier(NavTitleModifier(title: title))
    }
}
