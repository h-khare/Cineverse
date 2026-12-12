//
//  SplashView.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import SwiftUI

struct SplashView: View {

    // MARK: - Body
    var body: some View {
        content()
            .ignoresSafeArea()
    }

    // MARK: - Private Methods
    private func content() -> some View {
        Image(.splash)
            .resizable()
    }
}

#Preview {
    SplashView()
}
