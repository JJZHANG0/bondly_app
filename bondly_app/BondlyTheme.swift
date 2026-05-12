//
//  BondlyTheme.swift
//  bondly_app
//
//  Design tokens for 心识 / Xinshi — light & dark, calm lavender accent.
//

import SwiftUI

enum BondlyTheme {
    /// 白天：暖米灰画布
    static let dayCanvas = Color(red: 0.93, green: 0.91, blue: 0.88)
    /// 夜间：深炭黑画布
    static let nightCanvas = Color(red: 0.06, green: 0.06, blue: 0.07)

    static func canvas(for scheme: ColorScheme) -> Color {
        scheme == .dark ? nightCanvas : dayCanvas
    }

    /// 卡片：浅色偏暖白；深色略抬升的灰
    static func cardBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.12, green: 0.12, blue: 0.13)
            : Color(red: 0.995, green: 0.992, blue: 0.988)
    }

    static func primaryLabel(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.96, green: 0.95, blue: 0.94) : Color(red: 0.14, green: 0.14, blue: 0.15)
    }

    static func secondaryLabel(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(white: 0.52) : Color(white: 0.42)
    }

    static func tertiaryLabel(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(white: 0.38) : Color(white: 0.55)
    }

    /// 主强调：柔和薰衣草（勿滥用）
    static func accent(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.72, green: 0.64, blue: 0.86)
            : Color(red: 0.52, green: 0.42, blue: 0.68)
    }

    static func accentMuted(for scheme: ColorScheme) -> Color {
        accent(for: scheme).opacity(scheme == .dark ? 0.45 : 0.35)
    }

    static func ringTrack(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    static func ringProgress(for scheme: ColorScheme) -> Color {
        accent(for: scheme)
    }

    static func cardBorder(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.05)
    }

    static func cardShadow(for scheme: ColorScheme) -> Color {
        Color.black.opacity(scheme == .dark ? 0.35 : 0.07)
    }

    /// 选中 Tab 的淡紫背景
    static let tabSelectionFill = Color(red: 0.90, green: 0.84, blue: 0.96)
    static let tabSelectionFillDark = Color(red: 0.30, green: 0.24, blue: 0.40)

    static func tabSelection(for scheme: ColorScheme) -> Color {
        scheme == .dark ? tabSelectionFillDark : tabSelectionFill
    }

    /// 底部导航栏：完全不透明；浅色略亮于画布，避免与米灰背景融成「假空白」
    static func tabBarSolid(for scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.10, green: 0.10, blue: 0.11)
            : Color(red: 1.0, green: 0.998, blue: 0.995)
    }

    /// 与常见 iPhone 屏幕下圆角视觉接近（pt），用于底栏下沿两角
    static let tabBarBottomDisplayCornerRadius: CGFloat = 46

    // MARK: - Custom tab bar (心识)

    enum XinshiTabBarMetrics {
        /// 图标 + 文案区域目标高度（不含 Home Indicator 占位）
        static let mainRowHeight: CGFloat = 52
        /// 含底部安全区时整体约 52 + 21~34 ≈ 73~86pt
        static let designTargetTotalHeight: CGFloat = 88
        static let horizontalPadding: CGFloat = 18
        static let iconSize: CGFloat = 21
        static let iconLabelSpacing: CGFloat = 4
        static let labelFontSize: CGFloat = 11
        static let pillWidth: CGFloat = 72
        static let pillHeight: CGFloat = 38
        static let pillCornerRadius: CGFloat = 19
        static let minTapHeight: CGFloat = 44
        static let tabSelectionAnimationDuration: Double = 0.22

        static func tabBarTopHairline(for scheme: ColorScheme) -> Color {
            scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.07)
        }
    }

    static let horizontalPagePadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 26
    static let cardCornerRadius: CGFloat = 22
}
