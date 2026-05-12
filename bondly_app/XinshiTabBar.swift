//
//  XinshiTabBar.swift
//  bondly_app
//

import SwiftUI

// MARK: - Tabs

enum XinshiTab: Int, CaseIterable, Identifiable, Hashable {
    case home
    case relations
    case companion
    case profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .relations:
            return "Relations"
        case .companion:
            return "Companion"
        case .profile:
            return "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home:
            return "house"
        case .relations:
            return "person.2"
        case .companion:
            return "message"
        case .profile:
            return "person.crop.circle"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home:
            return "house.fill"
        case .relations:
            return "person.2.fill"
        case .companion:
            return "message.fill"
        case .profile:
            return "person.crop.circle.fill"
        }
    }
}

// MARK: - Metrics

enum XinshiTabBarMetrics {
    /// 导航栏可见主体高度，不包含 home indicator safe area
    static let visibleHeight: CGFloat = 54

    /// 4 个 tab item 的主要内容高度
    static let itemHeight: CGFloat = 54

    /// 横向留白
    static let horizontalPadding: CGFloat = 18

    /// 顶部留白
    static let topPadding: CGFloat = 8

    /// item 内部尺寸
    static let pillWidth: CGFloat = 76
    static let pillHeight: CGFloat = 46
    static let pillCornerRadius: CGFloat = 18

    static let iconSize: CGFloat = 21
    static let labelSize: CGFloat = 11
    static let iconLabelSpacing: CGFloat = 3
}

// MARK: - Colors

private enum XinshiTabBarColor {
    static func background(for scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(red: 0.08, green: 0.08, blue: 0.08)
        : Color(red: 0.985, green: 0.972, blue: 0.94)
    }

    static func selectedPill(for scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color(red: 0.70, green: 0.58, blue: 0.90).opacity(0.9)
        : Color(red: 0.88, green: 0.80, blue: 0.98)
    }

    static func selectedForeground(for scheme: ColorScheme) -> Color {
        scheme == .dark
        ? .white
        : Color(red: 0.16, green: 0.16, blue: 0.16)
    }

    static func normalForeground(for scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color.white.opacity(0.56)
        : Color(red: 0.43, green: 0.43, blue: 0.43)
    }

    static func hairline(for scheme: ColorScheme) -> Color {
        scheme == .dark
        ? Color.white.opacity(0.06)
        : Color.black.opacity(0.04)
    }
}

// MARK: - Tab Bar

struct XinshiTabBar: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var selection: XinshiTab

    let safeAreaBottom: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(XinshiTabBarColor.hairline(for: colorScheme))
                .frame(height: 0.5)

            HStack(spacing: 0) {
                ForEach(XinshiTab.allCases) { tab in
                    XinshiTabBarItem(
                        tab: tab,
                        isSelected: selection == tab
                    ) {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            selection = tab
                        }
                    }
                }
            }
            .padding(.horizontal, XinshiTabBarMetrics.horizontalPadding)
            .padding(.top, XinshiTabBarMetrics.topPadding)
            .frame(height: XinshiTabBarMetrics.visibleHeight, alignment: .top)

            Spacer(minLength: 0)
                .frame(height: safeAreaBottom)
        }
        .frame(height: XinshiTabBarMetrics.visibleHeight + safeAreaBottom)
        .frame(maxWidth: .infinity)
        .background(
            XinshiTabBarColor.background(for: colorScheme)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Tab Item

private struct XinshiTabBarItem: View {
    @Environment(\.colorScheme) private var colorScheme

    let tab: XinshiTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isSelected {
                    RoundedRectangle(
                        cornerRadius: XinshiTabBarMetrics.pillCornerRadius,
                        style: .continuous
                    )
                    .fill(XinshiTabBarColor.selectedPill(for: colorScheme))
                    .frame(
                        width: XinshiTabBarMetrics.pillWidth,
                        height: XinshiTabBarMetrics.pillHeight
                    )
                }

                VStack(spacing: XinshiTabBarMetrics.iconLabelSpacing) {
                    Image(systemName: isSelected ? tab.selectedIcon : tab.icon)
                        .font(.system(
                            size: XinshiTabBarMetrics.iconSize,
                            weight: isSelected ? .semibold : .regular
                        ))

                    Text(tab.title)
                        .font(.system(
                            size: XinshiTabBarMetrics.labelSize,
                            weight: isSelected ? .semibold : .medium
                        ))
                        .lineLimit(1)
                }
                .foregroundStyle(
                    isSelected
                    ? XinshiTabBarColor.selectedForeground(for: colorScheme)
                    : XinshiTabBarColor.normalForeground(for: colorScheme)
                )
            }
            .frame(maxWidth: .infinity)
            .frame(height: XinshiTabBarMetrics.itemHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Light") {
    GeometryReader { proxy in
        VStack {
            Spacer()
            XinshiTabBar(
                selection: .constant(.home),
                safeAreaBottom: proxy.safeAreaInsets.bottom
            )
        }
        .ignoresSafeArea(edges: .bottom)
        .background(Color(red: 0.93, green: 0.91, blue: 0.86))
    }
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    GeometryReader { proxy in
        VStack {
            Spacer()
            XinshiTabBar(
                selection: .constant(.home),
                safeAreaBottom: proxy.safeAreaInsets.bottom
            )
        }
        .ignoresSafeArea(edges: .bottom)
        .background(Color.black)
    }
    .preferredColorScheme(.dark)
}
