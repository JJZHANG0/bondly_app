//
//  RelationsRelationshipFieldView.swift
//  bondly_app
//
//  心识 — 关系场主视觉：以用户为中心的 Overview / Focus 双模式图谱
//

import SwiftUI

// MARK: - Palette

private enum RelationNodePalette {
    static func fill(
        tone: RelationEmotionalTone,
        scheme: ColorScheme,
        placeholder: Bool
    ) -> Color {
        if placeholder {
            return scheme == .dark
            ? Color.white.opacity(0.035)
            : Color.black.opacity(0.025)
        }

        switch tone {
        case .supportive:
            return BondlyTheme.accent(for: scheme)
                .opacity(scheme == .dark ? 0.54 : 0.44)

        case .balanced:
            return scheme == .dark
            ? Color(red: 0.35, green: 0.33, blue: 0.40).opacity(0.88)
            : Color(red: 0.78, green: 0.74, blue: 0.82).opacity(0.90)

        case .draining:
            return scheme == .dark
            ? Color(red: 0.25, green: 0.25, blue: 0.28).opacity(0.92)
            : Color(red: 0.68, green: 0.66, blue: 0.70).opacity(0.80)
        }
    }

    static func stroke(
        tone: RelationEmotionalTone,
        scheme: ColorScheme,
        placeholder: Bool
    ) -> Color {
        if placeholder {
            return BondlyTheme.accent(for: scheme).opacity(0.13)
        }

        switch tone {
        case .supportive:
            return BondlyTheme.accent(for: scheme).opacity(0.38)
        case .balanced:
            return scheme == .dark ? Color.white.opacity(0.10) : Color.black.opacity(0.06)
        case .draining:
            return scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
        }
    }

    static func glow(scheme: ColorScheme) -> Color {
        BondlyTheme.accent(for: scheme)
            .opacity(scheme == .dark ? 0.42 : 0.32)
    }

    static func line(scheme: ColorScheme, active: Bool = false) -> Color {
        BondlyTheme.accent(for: scheme)
            .opacity(active ? 0.28 : 0.12)
    }

    static func impactColor(
        impact: Int,
        scheme: ColorScheme
    ) -> Color {
        if impact > 0 {
            return BondlyTheme.accent(for: scheme)
        } else if impact < 0 {
            return scheme == .dark
            ? Color.white.opacity(0.58)
            : Color.black.opacity(0.48)
        } else {
            return BondlyTheme.tertiaryLabel(for: scheme)
        }
    }
}

// MARK: - Reveal sequence

private enum RelationFieldRevealStep: Int, Comparable, Equatable {
    case hidden = 0
    case center = 1
    case rings = 2
    case nodes = 3
    case lines = 4

    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Layout

private enum RelationFieldLayout {
    static func fieldCenter(in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * 0.50, y: size.height * 0.50)
    }

    static func baseRadius(in size: CGSize) -> CGFloat {
        min(size.width, size.height) * 0.48
    }

    static func categoryPoint(
        model: RelationCategoryFieldModel,
        in size: CGSize,
        center: CGPoint
    ) -> CGPoint {
        let direction = model.kind.anchorDirection
        let length = max(hypot(direction.x, direction.y), 0.001)

        let nx = direction.x / length
        let ny = direction.y / length

        let radius = baseRadius(in: size) * model.radiusFactor

        return CGPoint(
            x: center.x + nx * radius,
            y: center.y + ny * radius
        )
    }

    static func interpolate(
        from: CGPoint,
        to: CGPoint,
        progress: CGFloat
    ) -> CGPoint {
        CGPoint(
            x: from.x + (to.x - from.x) * progress,
            y: from.y + (to.y - from.y) * progress
        )
    }

    static func personRadius(
        person: RelationPersonFieldModel,
        in size: CGSize
    ) -> CGFloat {
        let minR = min(size.width, size.height) * 0.22
        let maxR = min(size.width, size.height) * 0.42

        let normalized = CGFloat(person.score) / 100.0
        return minR + (1.0 - normalized) * (maxR - minR)
    }

    static func personAngle(
        index: Int,
        count: Int,
        person: RelationPersonFieldModel
    ) -> CGFloat {
        guard count > 0 else { return -.pi / 2 }

        let base = -90.0
        let step = 360.0 / Double(max(count, 1))
        let scoreShift = Double(100 - person.score) * 0.18
        let angle = (base + Double(index) * step + scoreShift) * .pi / 180

        return CGFloat(angle)
    }

    static func personPoint(
        person: RelationPersonFieldModel,
        index: Int,
        count: Int,
        center: CGPoint,
        size: CGSize,
        expansion: CGFloat
    ) -> CGPoint {
        let radius = personRadius(person: person, in: size) * expansion
        let angle = personAngle(index: index, count: count, person: person)

        return CGPoint(
            x: center.x + cos(angle) * radius,
            y: center.y + sin(angle) * radius
        )
    }

    static func morePoint(
        index: Int,
        totalCount: Int,
        center: CGPoint,
        size: CGSize,
        expansion: CGFloat
    ) -> CGPoint {
        let radius = min(size.width, size.height) * 0.42 * expansion
        let angle = (-90.0 + Double(index) * (360.0 / Double(max(totalCount, 1)))) * .pi / 180

        return CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
    }
}

// MARK: - Orbit rings

private struct RelationOrbitRingsView: View {
    @Environment(\.colorScheme) private var colorScheme

    var opacity: CGFloat
    var focusMode: Bool

    @State private var rotate = false

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * (focusMode ? 0.95 : 0.92)

            ZStack {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .stroke(
                            BondlyTheme.ringTrack(for: colorScheme)
                                .opacity(Double(focusMode ? 0.46 : 0.70) - Double(index) * 0.075),
                            style: StrokeStyle(
                                lineWidth: index == 0 ? 0.6 : 0.7,
                                dash: index == 3 ? [3, 7] : []
                            )
                        )
                        .frame(
                            width: side * (0.30 + CGFloat(index) * 0.20),
                            height: side * (0.30 + CGFloat(index) * 0.20)
                        )
                        .rotationEffect(.degrees(rotate ? 360 : 0))
                        .animation(
                            .linear(duration: Double(34 + index * 8))
                                .repeatForever(autoreverses: false),
                            value: rotate
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .opacity(opacity)
        .allowsHitTesting(false)
        .onAppear {
            rotate = true
        }
    }
}

// MARK: - Lines

private struct RelationConnectionLines: View {
    @Environment(\.colorScheme) private var colorScheme

    let center: CGPoint
    let pairs: [(kind: RelationCategoryKind, point: CGPoint)]
    let activeKind: RelationCategoryKind?
    let opacity: CGFloat

    var body: some View {
        Canvas { context, _ in
            for pair in pairs {
                var path = Path()
                path.move(to: center)
                path.addLine(to: pair.point)

                let active = activeKind == pair.kind

                context.stroke(
                    path,
                    with: .color(RelationNodePalette.line(scheme: colorScheme, active: active)),
                    style: StrokeStyle(
                        lineWidth: active ? 1.15 : 0.65,
                        lineCap: .round
                    )
                )
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }
}

private struct RelationPersonConnectionLines: View {
    @Environment(\.colorScheme) private var colorScheme

    let center: CGPoint
    let peoplePoints: [CGPoint]
    let expansion: CGFloat

    var body: some View {
        Canvas { context, _ in
            for point in peoplePoints {
                var path = Path()
                path.move(to: center)
                path.addLine(to: point)

                context.stroke(
                    path,
                    with: .color(
                        BondlyTheme.accent(for: colorScheme)
                            .opacity(0.14 * Double(expansion))
                    ),
                    style: StrokeStyle(
                        lineWidth: 0.75,
                        lineCap: .round
                    )
                )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Ambient particles

private struct RelationAmbientParticles: View {
    @Environment(\.colorScheme) private var colorScheme

    let active: Bool

    @State private var float = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<12, id: \.self) { index in
                    Circle()
                        .fill(
                            BondlyTheme.accent(for: colorScheme)
                                .opacity(colorScheme == .dark ? 0.16 : 0.12)
                        )
                        .frame(width: CGFloat([3, 4, 5, 3, 4, 3][index % 6]))
                        .position(
                            x: geo.size.width * particleX(index),
                            y: geo.size.height * particleY(index)
                        )
                        .offset(y: float ? -7 : 7)
                        .opacity(active ? 1 : 0)
                        .animation(
                            .easeInOut(duration: Double(2.8 + Double(index) * 0.16))
                                .repeatForever(autoreverses: true),
                            value: float
                        )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            float = true
        }
    }

    private func particleX(_ index: Int) -> CGFloat {
        let values: [CGFloat] = [
            0.18, 0.31, 0.42, 0.59, 0.73, 0.84,
            0.26, 0.50, 0.67, 0.78, 0.36, 0.58
        ]
        return values[index % values.count]
    }

    private func particleY(_ index: Int) -> CGFloat {
        let values: [CGFloat] = [
            0.28, 0.44, 0.21, 0.37, 0.54, 0.31,
            0.68, 0.73, 0.65, 0.78, 0.57, 0.23
        ]
        return values[index % values.count]
    }
}

// MARK: - Center user node

private struct RelationCenterUserNode: View {
    @Environment(\.colorScheme) private var colorScheme

    let revealOpacity: CGFloat

    @State private var breathe = false

    var body: some View {
        ZStack {
            Circle()
                .fill(RelationNodePalette.glow(scheme: colorScheme))
                .frame(width: 132, height: 132)
                .blur(radius: 22)
                .scaleEffect(breathe ? 1.08 : 1.0)
                .opacity(breathe ? 0.58 : 0.36)

            Circle()
                .fill(
                    colorScheme == .dark
                    ? Color(red: 0.18, green: 0.16, blue: 0.22)
                    : Color.white.opacity(0.96)
                )
                .frame(width: 76, height: 76)
                .overlay(
                    Circle()
                        .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
                )
                .shadow(
                    color: BondlyTheme.cardShadow(for: colorScheme),
                    radius: 10,
                    x: 0,
                    y: 4
                )

            Text("Ruby")
                .font(.system(size: 18, weight: .semibold, design: .default))
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
        }
        .opacity(revealOpacity)
        .scaleEffect(0.4 + revealOpacity * 0.6)
        .onAppear {
            breathe = true
        }
        .animation(
            .easeInOut(duration: 3.4).repeatForever(autoreverses: true),
            value: breathe
        )
    }
}

// MARK: - Category node

private struct RelationCategoryOrbitNode: View {
    @Environment(\.colorScheme) private var colorScheme

    let model: RelationCategoryFieldModel
    let isSelected: Bool
    let revealScale: CGFloat
    let subtlePulse: Bool
    let onTap: () -> Void

    private var relationshipCount: Int {
        RelationsMockData.relationshipCount(for: model.kind)
    }

    private var dynamicDiameter: CGFloat {
        if model.isPlaceholder {
            return 42
        }

        let countBoost = min(CGFloat(relationshipCount), 10) * 2.2
        return min(model.activity.baseDiameter + countBoost, 76)
    }

    private var nodeOpacity: Double {
        if model.isPlaceholder {
            return colorScheme == .dark ? 0.30 : 0.34
        }
        return 1.0
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 7) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(BondlyTheme.accent(for: colorScheme).opacity(0.18))
                            .frame(
                                width: dynamicDiameter + 24,
                                height: dynamicDiameter + 24
                            )
                            .blur(radius: 6)
                    }

                    Circle()
                        .fill(
                            RelationNodePalette.fill(
                                tone: model.tone,
                                scheme: colorScheme,
                                placeholder: model.isPlaceholder
                            )
                        )
                        .frame(
                            width: dynamicDiameter,
                            height: dynamicDiameter
                        )
                        .overlay(
                            Circle()
                                .stroke(
                                    RelationNodePalette.stroke(
                                        tone: model.tone,
                                        scheme: colorScheme,
                                        placeholder: model.isPlaceholder
                                    ),
                                    lineWidth: model.isPlaceholder ? 1.0 : 0.8
                                )
                        )

                    Image(systemName: model.kind.symbol)
                        .font(.system(size: dynamicDiameter > 64 ? 21 : 17, weight: .medium))
                        .foregroundStyle(
                            model.isPlaceholder
                            ? BondlyTheme.tertiaryLabel(for: colorScheme).opacity(0.45)
                            : BondlyTheme.primaryLabel(for: colorScheme).opacity(0.70)
                        )
                }
                .scaleEffect(isSelected ? 1.08 : 1.0)

                Text(model.kind.title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(
                        model.isPlaceholder
                        ? BondlyTheme.tertiaryLabel(for: colorScheme).opacity(0.48)
                        : BondlyTheme.secondaryLabel(for: colorScheme)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: 96)
        }
        .buttonStyle(.plain)
        .scaleEffect(revealScale)
        .opacity(nodeOpacity)
        .scaleEffect(subtlePulse && !model.isPlaceholder ? 1.015 : 1.0)
        .animation(
            .easeInOut(duration: 4.0).repeatForever(autoreverses: true),
            value: subtlePulse
        )
    }
}

// MARK: - Person node

private struct RelationPersonOrbitNode: View {
    @Environment(\.colorScheme) private var colorScheme

    let person: RelationPersonFieldModel
    let isSelected: Bool
    let peerDimmed: Bool
    let expansion: CGFloat
    let staggerIndex: Int
    let onTap: () -> Void

    private var diameter: CGFloat {
        person.activity.personDiameter
    }

    private var impactText: String {
        person.energyImpact > 0 ? "+\(person.energyImpact)" : "\(person.energyImpact)"
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(BondlyTheme.accent(for: colorScheme).opacity(0.22))
                            .frame(width: diameter + 24, height: diameter + 24)
                            .blur(radius: 5)
                    }

                    Circle()
                        .fill(
                            RelationNodePalette.fill(
                                tone: person.tone,
                                scheme: colorScheme,
                                placeholder: false
                            )
                        )
                        .frame(width: diameter, height: diameter)
                        .overlay(
                            Circle()
                                .stroke(
                                    RelationNodePalette.stroke(
                                        tone: person.tone,
                                        scheme: colorScheme,
                                        placeholder: false
                                    ),
                                    lineWidth: 0.75
                                )
                        )

                    Image(systemName: "person")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme).opacity(0.70))
                }

                Text(person.name)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)

                Text(impactText)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(
                        RelationNodePalette.impactColor(
                            impact: person.energyImpact,
                            scheme: colorScheme
                        )
                    )
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(
                        Capsule(style: .continuous)
                            .fill(
                                colorScheme == .dark
                                ? Color.white.opacity(0.05)
                                : Color.white.opacity(0.68)
                            )
                    )
                    .opacity(expansion > 0.92 ? 1 : 0)
            }
            .frame(width: 70)
        }
        .buttonStyle(.plain)
        .opacity(peerDimmed && !isSelected ? 0.34 : 1.0)
        .scaleEffect((0.42 + 0.58 * expansion) * (isSelected ? 1.10 : 1.0))
        .animation(
            .spring(response: 0.52, dampingFraction: 0.80)
                .delay(Double(staggerIndex) * 0.045),
            value: expansion
        )
    }
}

// MARK: - More node

private struct RelationMorePeopleNode: View {
    @Environment(\.colorScheme) private var colorScheme

    let count: Int
    let expansion: CGFloat

    var body: some View {
        VStack(spacing: 5) {
            Circle()
                .fill(BondlyTheme.cardBackground(for: colorScheme).opacity(0.86))
                .frame(width: 46, height: 46)
                .overlay(
                    Circle()
                        .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
                )
                .overlay(
                    Text("+\(count)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(BondlyTheme.accent(for: colorScheme))
                )

            Text("more")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
        }
        .frame(width: 70)
        .scaleEffect(0.42 + 0.58 * expansion)
        .opacity(expansion)
    }
}

// MARK: - Focus label

private struct RelationFocusLabel: View {
    @Environment(\.colorScheme) private var colorScheme

    let category: RelationCategoryKind
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: category.symbol)
                .font(.system(size: 13, weight: .semibold))

            Text(category.title)
                .font(.caption.weight(.semibold))

            Text("\(count)")
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme).opacity(0.72))
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(
                    Capsule(style: .continuous)
                        .fill(BondlyTheme.tabSelection(for: colorScheme).opacity(0.55))
                )
        }
        .foregroundStyle(BondlyTheme.accent(for: colorScheme))
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule(style: .continuous)
                .fill(BondlyTheme.cardBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.82 : 0.94))
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
                )
        )
    }
}

// MARK: - Focus layer

private struct RelationFocusLayerView: View {
    @Environment(\.colorScheme) private var colorScheme

    let categoryModel: RelationCategoryFieldModel
    let size: CGSize
    let center: CGPoint
    let expansion: CGFloat
    let maxVisiblePeople: Int

    @Binding var selectedPerson: RelationPersonFieldModel?
    @Binding var selectedCategory: RelationCategoryKind?

    let collapse: () -> Void

    private var allPeople: [RelationPersonFieldModel] {
        RelationsMockData.people(for: categoryModel.kind)
    }

    private var visiblePeople: [RelationPersonFieldModel] {
        Array(allPeople.prefix(maxVisiblePeople))
    }

    private var hiddenCount: Int {
        max(allPeople.count - visiblePeople.count, 0)
    }

    private var totalNodeCount: Int {
        visiblePeople.count + (hiddenCount > 0 ? 1 : 0)
    }

    var body: some View {
        ZStack {
            connectionLayer
            peopleLayer
            moreLayer
            focusLabel
            closeButton
        }
    }

    private var personPoints: [CGPoint] {
        visiblePeople.enumerated().map { index, person in
            RelationFieldLayout.personPoint(
                person: person,
                index: index,
                count: totalNodeCount,
                center: center,
                size: size,
                expansion: expansion
            )
        }
    }

    private var connectionLayer: some View {
        RelationPersonConnectionLines(
            center: center,
            peoplePoints: personPoints,
            expansion: expansion
        )
        .zIndex(2)
    }

    private var peopleLayer: some View {
        ZStack {
            ForEach(Array(visiblePeople.enumerated()), id: \.element.id) { index, person in
                let point = RelationFieldLayout.personPoint(
                    person: person,
                    index: index,
                    count: totalNodeCount,
                    center: center,
                    size: size,
                    expansion: expansion
                )

                RelationPersonOrbitNode(
                    person: person,
                    isSelected: selectedPerson?.id == person.id,
                    peerDimmed: selectedPerson != nil,
                    expansion: expansion,
                    staggerIndex: index
                ) {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) {
                        selectedPerson = person
                        selectedCategory = categoryModel.kind
                    }
                }
                .position(x: point.x, y: point.y)
                .zIndex(selectedPerson?.id == person.id ? 18 : 14)
            }
        }
    }

    @ViewBuilder
    private var moreLayer: some View {
        if hiddenCount > 0 {
            let point = RelationFieldLayout.morePoint(
                index: visiblePeople.count,
                totalCount: totalNodeCount,
                center: center,
                size: size,
                expansion: expansion
            )

            RelationMorePeopleNode(
                count: hiddenCount,
                expansion: expansion
            )
            .position(x: point.x, y: point.y)
            .zIndex(14)
        }
    }

    private var focusLabel: some View {
        RelationFocusLabel(
            category: categoryModel.kind,
            count: allPeople.count
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, 4)
        .padding(.leading, 4)
        .opacity(expansion)
        .zIndex(40)
    }

    private var closeButton: some View {
        Button(action: collapse) {
            HStack(spacing: 4) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .semibold))

                Text("Close")
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(BondlyTheme.accent(for: colorScheme))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        BondlyTheme.cardBackground(for: colorScheme)
                            .opacity(colorScheme == .dark ? 0.84 : 0.92)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(CalmPressStyle())
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        .padding(.top, 4)
        .padding(.trailing, 4)
        .zIndex(40)
    }
}

// MARK: - Field

struct RelationsRelationshipFieldView: View {
    @Environment(\.colorScheme) private var colorScheme

    let categories: [RelationCategoryFieldModel]

    @Binding var expandedCategory: RelationCategoryKind?
    @Binding var selectedCategory: RelationCategoryKind?
    @Binding var selectedPerson: RelationPersonFieldModel?

    @State private var revealStep: RelationFieldRevealStep = .hidden
    @State private var subtleCategoryPulse = false
    @State private var clusterExpansion: CGFloat = 0

    private let maxVisiblePeople = 8

    private var centerReveal: CGFloat {
        revealStep >= .center ? 1 : 0
    }

    private var ringsReveal: CGFloat {
        revealStep >= .rings ? 1 : 0
    }

    private var nodesReveal: CGFloat {
        revealStep >= .nodes ? 1 : 0
    }

    private var linesReveal: CGFloat {
        revealStep >= .lines ? 1 : 0
    }

    private var isFocusMode: Bool {
        expandedCategory != nil
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let center = RelationFieldLayout.fieldCenter(in: size)

            ZStack {
                RelationOrbitRingsView(
                    opacity: ringsReveal,
                    focusMode: isFocusMode
                )
                .frame(width: size.width, height: size.height)

                RelationAmbientParticles(active: isFocusMode)
                    .opacity(isFocusMode ? 1 : 0)

                if !isFocusMode, linesReveal > 0.05 {
                    RelationConnectionLines(
                        center: center,
                        pairs: overviewPairs(size: size, center: center),
                        activeKind: selectedCategory,
                        opacity: linesReveal
                    )
                }

                if let expandedCategory,
                   let model = categories.first(where: { $0.kind == expandedCategory }) {
                    RelationFocusLayerView(
                        categoryModel: model,
                        size: size,
                        center: center,
                        expansion: clusterExpansion,
                        maxVisiblePeople: maxVisiblePeople,
                        selectedPerson: $selectedPerson,
                        selectedCategory: $selectedCategory,
                        collapse: collapseField
                    )
                } else {
                    overviewLayer(
                        size: size,
                        center: center
                    )
                }

                RelationCenterUserNode(revealOpacity: centerReveal)
                    .position(x: center.x, y: center.y)
                    .zIndex(30)
            }
            .frame(width: size.width, height: size.height)
            .contentShape(Rectangle())
            .onTapGesture {
                if isFocusMode {
                    selectedPerson = nil
                } else {
                    selectedCategory = nil
                    selectedPerson = nil
                }
            }
        }
        .frame(height: 390)
        .onAppear {
            runRevealSequence()
            subtleCategoryPulse = true
        }
        .onChange(of: expandedCategory) { _, newValue in
            if newValue != nil {
                clusterExpansion = 0

                withAnimation(.spring(response: 0.70, dampingFraction: 0.82)) {
                    clusterExpansion = 1
                }
            } else {
                withAnimation(.spring(response: 0.48, dampingFraction: 0.88)) {
                    clusterExpansion = 0
                }
            }
        }
    }

    private func overviewPairs(
        size: CGSize,
        center: CGPoint
    ) -> [(kind: RelationCategoryKind, point: CGPoint)] {
        categories.map { model in
            let finalPoint = RelationFieldLayout.categoryPoint(
                model: model,
                in: size,
                center: center
            )

            let displayPoint = RelationFieldLayout.interpolate(
                from: center,
                to: finalPoint,
                progress: nodesReveal
            )

            return (model.kind, displayPoint)
        }
    }

    @ViewBuilder
    private func overviewLayer(
        size: CGSize,
        center: CGPoint
    ) -> some View {
        ForEach(categories) { model in
            let finalPoint = RelationFieldLayout.categoryPoint(
                model: model,
                in: size,
                center: center
            )

            let displayPoint = RelationFieldLayout.interpolate(
                from: center,
                to: finalPoint,
                progress: nodesReveal
            )

            let isSelected = selectedCategory == model.kind

            RelationCategoryOrbitNode(
                model: model,
                isSelected: isSelected,
                revealScale: 0.45 + nodesReveal * 0.55,
                subtlePulse: subtleCategoryPulse
            ) {
                tapCategory(model.kind)
            }
            .position(x: displayPoint.x, y: displayPoint.y)
            .zIndex(isSelected ? 8 : 6)
            .transition(.scale.combined(with: .opacity))
        }
    }

    private func tapCategory(_ kind: RelationCategoryKind) {
        if expandedCategory == kind {
            collapseField()
            return
        }

        let people = RelationsMockData.people(for: kind)

        if people.isEmpty {
            withAnimation(.easeOut(duration: 0.24)) {
                selectedCategory = kind
                selectedPerson = nil
                expandedCategory = nil
            }
            return
        }

        withAnimation(.spring(response: 0.52, dampingFraction: 0.84)) {
            expandedCategory = kind
            selectedCategory = kind
            selectedPerson = nil
        }
    }

    private func collapseField() {
        withAnimation(.spring(response: 0.50, dampingFraction: 0.88)) {
            expandedCategory = nil
            selectedPerson = nil
            selectedCategory = nil
        }
    }

    private func runRevealSequence() {
        revealStep = .hidden

        Task { @MainActor in
            withAnimation(.easeOut(duration: 0.28)) {
                revealStep = .center
            }

            try? await Task.sleep(nanoseconds: 120_000_000)

            withAnimation(.easeOut(duration: 0.34)) {
                revealStep = .rings
            }

            try? await Task.sleep(nanoseconds: 140_000_000)

            withAnimation(.spring(response: 0.62, dampingFraction: 0.88)) {
                revealStep = .nodes
            }

            try? await Task.sleep(nanoseconds: 220_000_000)

            withAnimation(.easeOut(duration: 0.38)) {
                revealStep = .lines
            }
        }
    }
}
