//
//  TypographyPalette.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

enum AppTextStyle: Hashable {
    case headlineLarge
    case headlineSmall
    case titleLarge
    case titleMedium
    case bodyLarge
    case bodyMedium
    case bodySmall
    case labelLarge
    case buttonMedium

    var font: Font {
        switch self {
        case .headlineLarge: .custom("Poppins-Bold", size: 32)
        case .headlineSmall: .custom("Poppins-SemiBold", size: 24)
        case .titleLarge:    .custom("Poppins-SemiBold", size: 22)
        case .titleMedium:   .custom("Poppins-SemiBold", size: 18)
        case .bodyLarge:     .custom("Poppins-Regular", size: 16)
        case .bodyMedium:    .custom("Poppins-Regular", size: 14)
        case .bodySmall:     .custom("Poppins-Regular", size: 12)
        case .labelLarge:    .custom("Poppins-Medium", size: 14)
        case .buttonMedium:  .custom("Poppins-Medium", size: 14)
        }
    }
}
