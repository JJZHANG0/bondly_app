//
//  RelationsSupportingViews.swift
//  bondly_app
//
//  Relations 页：顶栏、摘要条、洞察卡
//

import SwiftUI

// MARK: - Header

struct RelationsPageHeader: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Relations")
                .font(.system(size: 28, weight: .semibold, design: .default))
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

            Text("Your relationship field today")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))

            Text("See how your connections are shaping your energy.")
                .font(.footnote)
                .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Summary cards

struct RelationsSummaryStrip: View {
    @Environment(\.colorScheme) private var colorScheme

    let counts: [RelationSummaryBucket: Int]
    let activeCategory: RelationCategoryKind?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(activeCategory == nil ? "Overview" : "\(activeCategory!.title) Overview")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                Spacer()

                if activeCategory != nil {
                    Text("Dynamic")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BondlyTheme.accent(for: colorScheme))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule(style: .continuous)
                                .fill(BondlyTheme.tabSelection(for: colorScheme).opacity(0.45))
                        )
                }
            }

            HStack(spacing: 10) {
                ForEach(RelationSummaryBucket.allCases) { bucket in
                    let count = counts[bucket, default: 0]

                    VStack(spacing: 7) {
                        HStack(spacing: 5) {
                            Image(systemName: bucket.symbol)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(BondlyTheme.accentMuted(for: colorScheme))

                            Text(bucket.title)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }

                        Text("\(count)")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
                            .monospacedDigit()

                        Text("connections")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(BondlyTheme.cardBackground(for: colorScheme))
                            .shadow(
                                color: BondlyTheme.cardShadow(for: colorScheme),
                                radius: 8,
                                x: 0,
                                y: 3
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
                    )
                }
            }
        }
    }
}

// MARK: - Insight copy

enum RelationsInsightCopy {
    static func personSummary(_ person: RelationPersonFieldModel) -> String {
        switch person.id {
        case "alex":
            return "Work conversations may need more recovery time this week."
        case "mia":
            return "This connection seems to help you feel understood and relaxed."
        case "david", "mark":
            return "Interactions here may feel demanding; small pauses between touchpoints could help."
        case "julia", "tina":
            return "This connection appears relatively restorative within your work circle."
        case "chris", "kevin":
            return "A mixed connection — not necessarily negative, but worth watching your energy after contact."
        case "emma", "sarah", "leo", "leo_f", "nora", "anna":
            return "A steady thread in your week — worth noticing what restores you after time together."
        default:
            return "Every connection carries its own rhythm; this one is part of your field today."
        }
    }

    static func categoryBlurb(_ kind: RelationCategoryKind) -> String {
        switch kind {
        case .family:
            return "Family often anchors your sense of safety. Notice when contact feels nourishing versus hurried."
        case .friends:
            return "Friends shape how you decompress. This cluster holds people who help you feel more like yourself."
        case .classmates:
            return "Shared context creates a softer layer of belonging outside work."
        case .colleagues:
            return "Professional ties influence your daily energy budget. Explore who sits closest in this ring."
        case .partner:
            return "This orbit is currently quiet. When present, it may carry stronger emotional weight."
        }
    }
}

// MARK: - Insight panel

struct RelationsInsightPanel: View {
    @Environment(\.colorScheme) private var colorScheme

    let expandedCategory: RelationCategoryKind?
    let selectedCategory: RelationCategoryKind?
    let selectedPerson: RelationPersonFieldModel?

    var body: some View {
        Group {
            if let selectedPerson {
                personCard(selectedPerson)
            } else if let expandedCategory {
                exploringCard(expandedCategory)
            } else if let selectedCategory {
                categoryCard(selectedCategory)
            } else {
                defaultNoticeCard
            }
        }
    }

    private var defaultNoticeCard: some View {
        XinshiCard {
            ZStack(alignment: .bottomTrailing) {
                Image("GentleInsightFlower")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 90)
                    .opacity(colorScheme == .dark ? 0.16 : 0.28)
                    .offset(x: 8, y: 12)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Relationship to notice")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))

                    HStack(alignment: .center, spacing: 12) {
                        Circle()
                            .fill(BondlyTheme.tabSelection(for: colorScheme).opacity(0.65))
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: "person.2")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(BondlyTheme.accent(for: colorScheme))
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Tap a category")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                            Text("Explore the people inside your relationship field.")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                                .lineSpacing(2)
                        }

                        Spacer()
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .clipShape(RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous))
        }
    }

    private func categoryCard(_ kind: RelationCategoryKind) -> some View {
        XinshiCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(kind.title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                Text(RelationsInsightCopy.categoryBlurb(kind))
                    .font(.subheadline)
                    .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func exploringCard(_ kind: RelationCategoryKind) -> some View {
        XinshiCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Exploring \(kind.title)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(BondlyTheme.accent(for: colorScheme))

                Text("Tap a person to open a gentle relationship note.")
                    .font(.subheadline)
                    .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                    .lineSpacing(3)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func personCard(_ person: RelationPersonFieldModel) -> some View {
        XinshiCard {
            ZStack(alignment: .bottomTrailing) {
                Image("GentleInsightFlower")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 128, height: 96)
                    .opacity(colorScheme == .dark ? 0.16 : 0.30)
                    .offset(x: 10, y: 16)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 12) {
                        Circle()
                            .fill(BondlyTheme.tabSelection(for: colorScheme).opacity(0.68))
                            .frame(width: 38, height: 38)
                            .overlay(
                                Image(systemName: "person")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(BondlyTheme.accent(for: colorScheme))
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text(person.name)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                            Text(person.category.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(BondlyTheme.accent(for: colorScheme))
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 3) {
                            Text(person.energyImpact > 0 ? "+\(person.energyImpact)" : "\(person.energyImpact)")
                                .font(.title3.weight(.semibold).monospacedDigit())
                                .foregroundStyle(BondlyTheme.accent(for: colorScheme))

                            Text("Energy Impact")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                        }
                    }

                    Text(RelationsInsightCopy.personSummary(person))
                        .font(.subheadline)
                        .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .clipShape(RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous))
        }
    }
}
