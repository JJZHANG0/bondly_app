//
//  RelationsView.swift
//  bondly_app
//
//  心识 / Xinshi — Relations（关系场）
//

import SwiftUI

struct RelationsView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var expandedCategory: RelationCategoryKind?
    @State private var selectedCategory: RelationCategoryKind?
    @State private var selectedPerson: RelationPersonFieldModel?

    private let categories = RelationsMockData.categories

    private var activeCategory: RelationCategoryKind? {
        expandedCategory ?? selectedCategory
    }

    private var summaryCounts: [RelationSummaryBucket: Int] {
        RelationsMockData.summaryCounts(for: activeCategory)
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                RelationsPageHeader()

                XinshiCard {
                    RelationsRelationshipFieldView(
                        categories: categories,
                        expandedCategory: $expandedCategory,
                        selectedCategory: $selectedCategory,
                        selectedPerson: $selectedPerson
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 12)
                }

                RelationsSummaryStrip(
                    counts: summaryCounts,
                    activeCategory: activeCategory
                )

                RelationsInsightPanel(
                    expandedCategory: expandedCategory,
                    selectedCategory: selectedCategory,
                    selectedPerson: selectedPerson
                )
            }
            .padding(.horizontal, BondlyTheme.horizontalPagePadding)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .background(BondlyTheme.canvas(for: colorScheme).ignoresSafeArea())
    }
}

#Preview("Relations Light") {
    RelationsView()
        .preferredColorScheme(.light)
}

#Preview("Relations Dark") {
    RelationsView()
        .preferredColorScheme(.dark)
}
