//
//  RootView.swift
//  bondly_app
//
//  Shows the launch sequence once, then hands off to the main tab shell.
//

import SwiftUI

struct RootView: View {
    @State private var showLaunch = true

    var body: some View {
        ZStack {
            if showLaunch {
                BondlyLaunchView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        showLaunch = false
                    }
                }
                .transition(.opacity)
            }

            if !showLaunch {
                MainTabView()
                    .transition(.opacity)
            }
        }
    }
}

#Preview("Root — Light") {
    RootView()
        .preferredColorScheme(.light)
}

#Preview("Root — Dark") {
    RootView()
        .preferredColorScheme(.dark)
}
