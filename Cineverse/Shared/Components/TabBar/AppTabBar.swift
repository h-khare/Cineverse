//
//  AppTabBar.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct AppTabView: View {

    // MARK: - Properties
    @Binding var selection: TabItem
    let tabItems: [TabItem]
    @Namespace var animation

    // MARK: - Body
    var body: some View {
        HStack(spacing: 20) {
            ForEach(tabItems, id: \.self) { tab in
                tabItem(tab: tab)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 100)
                .fill(.appPlaceholder)
        }
    }

    // MARK: - Subviews
    private func tabItem(tab: TabItem) -> some View {
        HStack {
            Image(systemName: selection == tab ? "\(tab.rawValue).fill" : tab.rawValue)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background {
            if selection == tab {
                RoundedRectangle(cornerRadius: 100)
                    .fill(.appPrimary)
                    .matchedGeometryEffect(id: "TabChange", in: animation)
            }
        }
        .onTapGesture {
            withAnimation {
                selection = tab
            }
        }
    }
}
