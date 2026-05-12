//
//  RelationsModels.swift
//  bondly_app
//
//  心识 — Relations 关系场：类型、情绪色调、Mock 数据
//

import SwiftUI

// MARK: - Enums

enum RelationEmotionalTone: Hashable {
    case supportive
    case balanced
    case draining

    var summaryBucket: RelationSummaryBucket {
        switch self {
        case .supportive:
            return .restorative
        case .balanced:
            return .stable
        case .draining:
            return .needsSpace
        }
    }
}

enum RelationActivityLevel: Hashable {
    case low
    case medium
    case high

    var baseDiameter: CGFloat {
        switch self {
        case .low:
            return 40
        case .medium:
            return 48
        case .high:
            return 56
        }
    }

    var personDiameter: CGFloat {
        switch self {
        case .low:
            return 40
        case .medium:
            return 46
        case .high:
            return 52
        }
    }
}

enum RelationCategoryKind: String, CaseIterable, Identifiable, Hashable {
    case family
    case friends
    case classmates
    case colleagues
    case partner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .family:
            return "Family"
        case .friends:
            return "Friends"
        case .classmates:
            return "Classmates"
        case .colleagues:
            return "Colleagues"
        case .partner:
            return "Partner"
        }
    }

    var symbol: String {
        switch self {
        case .family:
            return "person.2"
        case .friends:
            return "face.smiling"
        case .classmates:
            return "graduationcap"
        case .colleagues:
            return "briefcase"
        case .partner:
            return "heart"
        }
    }

    /// 半固定方向。+y 为向下。
    var anchorDirection: CGPoint {
        switch self {
        case .family:
            return CGPoint(x: 0.00, y: -1.00)
        case .friends:
            return CGPoint(x: -0.92, y: -0.30)
        case .classmates:
            return CGPoint(x: 0.92, y: -0.28)
        case .colleagues:
            return CGPoint(x: -0.62, y: 0.82)
        case .partner:
            return CGPoint(x: 0.72, y: 0.72)
        }
    }
}

enum RelationSummaryBucket: String, CaseIterable, Identifiable {
    case restorative
    case stable
    case needsSpace

    var id: String { rawValue }

    var title: String {
        switch self {
        case .restorative:
            return "Restorative"
        case .stable:
            return "Stable"
        case .needsSpace:
            return "Needs Space"
        }
    }

    var symbol: String {
        switch self {
        case .restorative:
            return "leaf"
        case .stable:
            return "water.waves"
        case .needsSpace:
            return "moon"
        }
    }
}

// MARK: - Field models

struct RelationCategoryFieldModel: Identifiable, Hashable {
    let kind: RelationCategoryKind

    /// 0–100，nil = 占位
    let score: Int?
    let activity: RelationActivityLevel
    let tone: RelationEmotionalTone
    let isPlaceholder: Bool

    var id: RelationCategoryKind { kind }

    /// 关系分越高，离中心越近；分越低，离中心越远。
    var radiusFactor: CGFloat {
        if isPlaceholder {
            return 0.82
        }

        guard let score else {
            return 0.72
        }

        let normalized = CGFloat(score) / 100.0
        return 0.56 + (1.0 - normalized) * 0.32
    }
}

struct RelationPersonFieldModel: Identifiable, Hashable {
    let id: String
    let name: String
    let category: RelationCategoryKind
    let score: Int
    let energyImpact: Int
    let activity: RelationActivityLevel
    let tone: RelationEmotionalTone

    /// 旧版局部展开字段，保留备用
    let clusterAngleDegrees: Double
    let clusterRadius: CGFloat
}

// MARK: - Mock Data

enum RelationsMockData {
    static let categories: [RelationCategoryFieldModel] = [
        RelationCategoryFieldModel(
            kind: .family,
            score: 82,
            activity: .medium,
            tone: .supportive,
            isPlaceholder: false
        ),
        RelationCategoryFieldModel(
            kind: .friends,
            score: 88,
            activity: .high,
            tone: .supportive,
            isPlaceholder: false
        ),
        RelationCategoryFieldModel(
            kind: .classmates,
            score: 64,
            activity: .medium,
            tone: .balanced,
            isPlaceholder: false
        ),
        RelationCategoryFieldModel(
            kind: .colleagues,
            score: 58,
            activity: .high,
            tone: .draining,
            isPlaceholder: false
        ),
        RelationCategoryFieldModel(
            kind: .partner,
            score: nil,
            activity: .low,
            tone: .balanced,
            isPlaceholder: true
        )
    ]

    static func people(for kind: RelationCategoryKind) -> [RelationPersonFieldModel] {
        switch kind {
        case .colleagues:
            return [
                RelationPersonFieldModel(
                    id: "alex",
                    name: "Alex",
                    category: .colleagues,
                    score: 62,
                    energyImpact: -18,
                    activity: .medium,
                    tone: .draining,
                    clusterAngleDegrees: -125,
                    clusterRadius: 70
                ),
                RelationPersonFieldModel(
                    id: "emma",
                    name: "Emma",
                    category: .colleagues,
                    score: 70,
                    energyImpact: 4,
                    activity: .low,
                    tone: .balanced,
                    clusterAngleDegrees: -55,
                    clusterRadius: 66
                ),
                RelationPersonFieldModel(
                    id: "david",
                    name: "David",
                    category: .colleagues,
                    score: 48,
                    energyImpact: -10,
                    activity: .high,
                    tone: .draining,
                    clusterAngleDegrees: 45,
                    clusterRadius: 76
                ),
                RelationPersonFieldModel(
                    id: "sarah",
                    name: "Sarah",
                    category: .colleagues,
                    score: 77,
                    energyImpact: 8,
                    activity: .medium,
                    tone: .supportive,
                    clusterAngleDegrees: 130,
                    clusterRadius: 68
                ),
                RelationPersonFieldModel(
                    id: "chris",
                    name: "Chris",
                    category: .colleagues,
                    score: 54,
                    energyImpact: -8,
                    activity: .medium,
                    tone: .draining,
                    clusterAngleDegrees: 180,
                    clusterRadius: 72
                ),
                RelationPersonFieldModel(
                    id: "julia",
                    name: "Julia",
                    category: .colleagues,
                    score: 81,
                    energyImpact: 12,
                    activity: .medium,
                    tone: .supportive,
                    clusterAngleDegrees: 220,
                    clusterRadius: 64
                ),
                RelationPersonFieldModel(
                    id: "mark",
                    name: "Mark",
                    category: .colleagues,
                    score: 44,
                    energyImpact: -16,
                    activity: .high,
                    tone: .draining,
                    clusterAngleDegrees: 260,
                    clusterRadius: 80
                ),
                RelationPersonFieldModel(
                    id: "anna",
                    name: "Anna",
                    category: .colleagues,
                    score: 68,
                    energyImpact: 2,
                    activity: .low,
                    tone: .balanced,
                    clusterAngleDegrees: 300,
                    clusterRadius: 66
                ),
                RelationPersonFieldModel(
                    id: "kevin",
                    name: "Kevin",
                    category: .colleagues,
                    score: 59,
                    energyImpact: -5,
                    activity: .medium,
                    tone: .balanced,
                    clusterAngleDegrees: 335,
                    clusterRadius: 70
                ),
                RelationPersonFieldModel(
                    id: "tina",
                    name: "Tina",
                    category: .colleagues,
                    score: 86,
                    energyImpact: 15,
                    activity: .medium,
                    tone: .supportive,
                    clusterAngleDegrees: 20,
                    clusterRadius: 60
                )
            ]

        case .friends:
            return [
                RelationPersonFieldModel(
                    id: "mia",
                    name: "Mia",
                    category: .friends,
                    score: 84,
                    energyImpact: 22,
                    activity: .high,
                    tone: .supportive,
                    clusterAngleDegrees: -80,
                    clusterRadius: 70
                ),
                RelationPersonFieldModel(
                    id: "leo_f",
                    name: "Leo",
                    category: .friends,
                    score: 72,
                    energyImpact: 7,
                    activity: .medium,
                    tone: .supportive,
                    clusterAngleDegrees: 10,
                    clusterRadius: 64
                ),
                RelationPersonFieldModel(
                    id: "nora",
                    name: "Nora",
                    category: .friends,
                    score: 65,
                    energyImpact: 0,
                    activity: .low,
                    tone: .balanced,
                    clusterAngleDegrees: 95,
                    clusterRadius: 58
                )
            ]

        case .family:
            return [
                RelationPersonFieldModel(
                    id: "mom",
                    name: "Mom",
                    category: .family,
                    score: 86,
                    energyImpact: 14,
                    activity: .medium,
                    tone: .supportive,
                    clusterAngleDegrees: -40,
                    clusterRadius: 62
                ),
                RelationPersonFieldModel(
                    id: "dad",
                    name: "Dad",
                    category: .family,
                    score: 76,
                    energyImpact: 6,
                    activity: .low,
                    tone: .supportive,
                    clusterAngleDegrees: 40,
                    clusterRadius: 64
                )
            ]

        case .classmates:
            return [
                RelationPersonFieldModel(
                    id: "amy",
                    name: "Amy",
                    category: .classmates,
                    score: 67,
                    energyImpact: 4,
                    activity: .medium,
                    tone: .balanced,
                    clusterAngleDegrees: -60,
                    clusterRadius: 62
                ),
                RelationPersonFieldModel(
                    id: "ben",
                    name: "Ben",
                    category: .classmates,
                    score: 52,
                    energyImpact: -7,
                    activity: .low,
                    tone: .draining,
                    clusterAngleDegrees: 70,
                    clusterRadius: 70
                )
            ]

        case .partner:
            return []
        }
    }

    static func relationshipCount(for kind: RelationCategoryKind) -> Int {
        people(for: kind).count
    }

    static func summaryCounts(for activeCategory: RelationCategoryKind?) -> [RelationSummaryBucket: Int] {
        if let activeCategory {
            let people = people(for: activeCategory)

            if people.isEmpty {
                guard let model = categories.first(where: { $0.kind == activeCategory }) else {
                    return emptySummary
                }

                return [
                    .restorative: model.tone.summaryBucket == .restorative ? 1 : 0,
                    .stable: model.tone.summaryBucket == .stable ? 1 : 0,
                    .needsSpace: model.tone.summaryBucket == .needsSpace ? 1 : 0
                ]
            }

            return counts(from: people.map(\.tone))
        }

        return counts(from: categories.filter { !$0.isPlaceholder }.map(\.tone))
    }

    private static var emptySummary: [RelationSummaryBucket: Int] {
        [
            .restorative: 0,
            .stable: 0,
            .needsSpace: 0
        ]
    }

    private static func counts(from tones: [RelationEmotionalTone]) -> [RelationSummaryBucket: Int] {
        var result = emptySummary

        for tone in tones {
            let bucket = tone.summaryBucket
            result[bucket, default: 0] += 1
        }

        return result
    }
}
