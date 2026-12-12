//
//  AppTabBarView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

// MARK: - TabItem
enum TabItem: String, Hashable {
    case home = "house"
    case favorite = "heart"
}

// MARK: - AppTabBarView
struct AppTabBarView<Content: View>: View {

    // MARK: - Properties
    @State private var tabItems: [TabItem] = []
    @Binding var selection: TabItem
    let isTabBarHidden: Bool
    let content: Content

    // MARK: - Initialization
    init(
        selection: Binding<TabItem>,
        isTabBarHidden: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self._selection = selection
        self.isTabBarHidden = isTabBarHidden
        self.content = content()
    }

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .bottom) {
            content
                .ignoresSafeArea(edges: [.bottom])

            if !isTabBarHidden {
                VStack {
                    Spacer()
                    AppTabView(selection: $selection, tabItems: tabItems)
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isTabBarHidden)
        .onPreferenceChange(AppTabBarPreferenceKey.self) { value in
            tabItems = value
        }
    }
}
