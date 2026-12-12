//
//  View+Extension.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

extension View {

    /// Registers a view as a tab inside `AppTabBarView` and binds its visibility to `selection`.
    func tabBarItem(item: TabItem, selection: Binding<TabItem>) -> some View {
        modifier(AppTabBarItemModifier(selection: selection, item: item))
    }
}
