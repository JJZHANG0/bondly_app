//
//  HomeView.swift
//  bondly_app
//
//  心识 / Xinshi — Home (emotional state dashboard).
//

import SwiftUI

struct HomeView: View {
    @Environment(\.colorScheme) private var colorScheme

    private var greetingHeadline: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = "Ruby"

        switch hour {
        case 5..<12:
            return "Good morning, \(name)"
        case 12..<17:
            return "Good afternoon, \(name)"
        default:
            return "Good evening, \(name)"
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: BondlyTheme.sectionSpacing) {
                headerBlock
                SocialEnergyHeroCard()
                interactionsBlock
                GentleInsightCard()
            }
            .padding(.horizontal, BondlyTheme.horizontalPagePadding)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("心识")
                        .font(.system(size: 22, weight: .semibold, design: .default))

                    Text("Xinshi")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                        .tracking(0.6)
                }
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                Spacer()

                Button(action: {}) {
                    Image(systemName: "bell")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(CalmPressStyle())
            }
            .padding(.bottom, 22)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(greetingHeadline)
                    .font(.system(size: 26, weight: .semibold, design: .default))
                    .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                Image(systemName: "sparkle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(BondlyTheme.accent(for: colorScheme).opacity(0.85))
                    .offset(y: -4)
            }
            .padding(.bottom, 10)

            Text("How does your social energy feel today?")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                .padding(.bottom, 6)

            Text("You’ve had meaningful moments. Take time to recharge.")
                .font(.footnote)
                .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var interactionsBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            XinshiSectionHeader(
                title: "Today’s Interactions",
                trailingTitle: "See all",
                trailingAction: {}
            )

            VStack(spacing: 10) {
                TodayInteractionCard(
                    title: "Team Meeting",
                    timeDetail: "10:00 AM · 45m",
                    energyImpact: -12,
                    status: "Drained",
                    iconName: "person.3",
                    iconTint: BondlyTheme.secondaryLabel(for: colorScheme)
                )

                TodayInteractionCard(
                    title: "Chat with Friend",
                    timeDetail: "7:30 PM · 30m",
                    energyImpact: 18,
                    status: "Uplifted",
                    iconName: "heart.fill",
                    iconTint: BondlyTheme.accent(for: colorScheme)
                )
            }
        }
    }
}

#Preview("Home Light") {
    HomeView()
        .background(BondlyTheme.canvas(for: .light))
        .preferredColorScheme(.light)
}

#Preview("Home Dark") {
    HomeView()
        .background(BondlyTheme.canvas(for: .dark))
        .preferredColorScheme(.dark)
}
