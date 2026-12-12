//
//  AppText.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct AppText: View {

    // MARK: - Properties
    private let text: String
    private let style: AppTextStyle
    private let color: Color
    private let alignment: TextAlignment
    private let lineLimit: Int?
    private let action: (() -> Void)?

    // MARK: - Initialization
    init(
        _ text: String,
        style: AppTextStyle = .bodyMedium,
        color: Color = .appPrimaryText,
        alignment: TextAlignment = .leading,
        lineLimit: Int? = nil,
        action: (() -> Void)? = nil
    ) {
        self.text = text
        self.style = style
        self.color = color
        self.alignment = alignment
        self.lineLimit = lineLimit
        self.action = action
    }

    // MARK: - Body
    var body: some View {
        if let action {
            Button(action: action) {
                styledText
            }
            .buttonStyle(.plain)
        } else {
            styledText
        }
    }

    // MARK: - Subviews
    private var styledText: some View {
        Text(text)
            .font(style.font)
            .foregroundStyle(color)
            .multilineTextAlignment(alignment)
            .lineLimit(lineLimit)
    }
}
