//
//  MainTabView.swift
//  bondly_app
//

import SwiftUI

struct MainTabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selection: XinshiTab = .home

    var body: some View {
        GeometryReader { proxy in
            let safeBottom = proxy.safeAreaInsets.bottom
            let tabBarTotalHeight = XinshiTabBarMetrics.visibleHeight + safeBottom

            ZStack(alignment: .bottom) {
                BondlyTheme.canvas(for: colorScheme)
                    .ignoresSafeArea()

                currentPage
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, tabBarTotalHeight)

                XinshiTabBar(
                    selection: $selection,
                    safeAreaBottom: safeBottom
                )
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    @ViewBuilder
    private var currentPage: some View {
        switch selection {
        case .home:
            HomeView()
        case .relations:
            RelationsView()
        case .companion:
            CompanionView()
        case .profile:
            ProfileView()
        }
    }
}

#Preview("Light") {
    MainTabView()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    MainTabView()
        .preferredColorScheme(.dark)
}
