//
//  AppTabBarPreferenceKey.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct AppTabBarPreferenceKey: PreferenceKey {

    // MARK: - Properties
    static var defaultValue: [TabItem] = []

    // MARK: - Methods
    static func reduce(value: inout [TabItem], nextValue: () -> [TabItem]) {
        value += nextValue()
    }
}
