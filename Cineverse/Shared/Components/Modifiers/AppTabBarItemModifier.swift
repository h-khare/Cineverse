//
//  AppTabBarItemModifier.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct AppTabBarItemModifier: ViewModifier {

    // MARK: - Properties
    @Binding var selection: TabItem
    let item: TabItem

    // MARK: - Body
    func body(content: Content) -> some View {
        let isSelected = item == selection
        content
            .opacity(isSelected ? 1 : 0)
            .allowsHitTesting(isSelected)
            .preference(key: AppTabBarPreferenceKey.self, value: [item])
    }
}
