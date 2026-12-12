//
//  SearchBarView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct SearchBarView: View {

    // MARK: - Properties
    @Binding var search: String
    var placeholder: String = "Search any movie name here..."
    var isFocused: FocusState<Bool>.Binding? = nil
    var onSubmit: (() -> Void)?

    @FocusState private var fallbackFocus: Bool

    // MARK: - Body
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.appPrimaryText)

            TextField(text: $search) {
                AppText(
                    placeholder,
                    style: .bodyMedium,
                    color: .appPrimaryText.opacity(0.6)
                )
            }
            .focused(isFocused ?? $fallbackFocus)
            .foregroundStyle(.appPrimaryText)
            .submitLabel(.search)
            .autocorrectionDisabled()
            .onSubmit {
                onSubmit?()
            }

            if !search.isEmpty {
                Button {
                    search = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.appPrimaryText.opacity(0.7))
                }
                .accessibilityLabel("Clear search")
            }
        }
        .tint(.appPrimaryText)
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 100).fill(.appPlaceholder))
    }
}

#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()
        SearchBarView(search: .constant("Batman"))
            .padding()
    }
}
