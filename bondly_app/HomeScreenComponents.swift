//
//  HomeScreenComponents.swift
//  bondly_app
//
//  Reusable building blocks for the Xinshi Home screen.
//

import SwiftUI

// MARK: - Section header

struct XinshiSectionHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    var trailingTitle: String?
    var trailingAction: (() -> Void)?

    init(title: String, trailingTitle: String? = nil, trailingAction: (() -> Void)? = nil) {
        self.title = title
        self.trailingTitle = trailingTitle
        self.trailingAction = trailingAction
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

            Spacer(minLength: 8)

            if let trailingTitle, let trailingAction {
                Button(action: trailingAction) {
                    Text(trailingTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(BondlyTheme.accent(for: colorScheme))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 10)
    }
}

// MARK: - Card container

struct XinshiCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous)
                    .fill(BondlyTheme.cardBackground(for: colorScheme))
                    .shadow(color: BondlyTheme.cardShadow(for: colorScheme), radius: 14, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous)
                    .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
            )
    }
}

// MARK: - Press feedback

struct CalmPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.92 : 1)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.18), value: configuration.isPressed)
    }
}

// MARK: - Social energy ring

struct SocialEnergyRingView: View {
    @Environment(\.colorScheme) private var colorScheme
    var progress: CGFloat
    var lineWidth: CGFloat = 9

    var body: some View {
        ZStack {
            Circle()
                .stroke(BondlyTheme.ringTrack(for: colorScheme), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [
                            BondlyTheme.accent(for: colorScheme).opacity(0.55),
                            BondlyTheme.accent(for: colorScheme),
                            BondlyTheme.accent(for: colorScheme).opacity(0.75)
                        ],
                        center: .center,
                        startAngle: .degrees(-12),
                        endAngle: .degrees(320)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
    }
}

// MARK: - Soft wave

struct SoftEnergyWaveLine: View {
    @Environment(\.colorScheme) private var colorScheme
    var amplitude: CGFloat = 14
    var cycles: CGFloat = 2.2

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let midY = h * 0.52

            Canvas { context, size in
                var path = Path()
                path.move(to: CGPoint(x: 0, y: midY))

                let steps = max(Int(w), 1)

                for i in 0...steps {
                    let x = CGFloat(i) / w
                    let angle = x * .pi * 2 * cycles + 0.4
                    let y = midY
                    + sin(angle) * amplitude
                    + sin(x * .pi * 4 + 1) * (amplitude * 0.25)

                    path.addLine(to: CGPoint(x: CGFloat(i), y: y))
                }

                context.stroke(
                    path,
                    with: .color(
                        BondlyTheme.accent(for: colorScheme)
                            .opacity(colorScheme == .dark ? 0.55 : 0.42)
                    ),
                    style: StrokeStyle(lineWidth: 1.35, lineCap: .round, lineJoin: .round)
                )
            }
            .blur(radius: 0.35)
        }
    }
}

// MARK: - Hero: Social Energy

struct SocialEnergyHeroCard: View {
    @Environment(\.colorScheme) private var colorScheme

    private let score: Int = 72
    private let maxScore: Int = 100

    var body: some View {
        XinshiCard {
            VStack(alignment: .leading, spacing: 0) {
                Text("Social Energy")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                    .padding(.bottom, 16)

                HStack(alignment: .center, spacing: 18) {
                    ZStack {
                        SocialEnergyRingView(
                            progress: CGFloat(score) / CGFloat(maxScore),
                            lineWidth: 8
                        )
                        .frame(width: 112, height: 112)

                        VStack(spacing: 2) {
                            Text("\(score)")
                                .font(.system(size: 28, weight: .semibold, design: .rounded))
                                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                            Text("/ \(maxScore)")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Social energy \(score) out of \(maxScore)")

                    ZStack(alignment: .trailing) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                BondlyTheme.accent(for: colorScheme)
                                    .opacity(colorScheme == .dark ? 0.08 : 0.06)
                            )
                            .frame(height: 100)

                        SoftEnergyWaveLine(amplitude: 13, cycles: 2.4)
                            .frame(height: 100)
                            .padding(.horizontal, 6)
                    }
                    .frame(maxWidth: .infinity)
                }

                Text("Calm & Connected")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
                    .padding(.top, 14)

                Rectangle()
                    .fill(BondlyTheme.cardBorder(for: colorScheme))
                    .frame(height: 1)
                    .padding(.vertical, 14)

                HStack(alignment: .top, spacing: 0) {
                    metric(
                        icon: "cloud",
                        label: "Emotional Load",
                        value: "Moderate"
                    )

                    Spacer(minLength: 8)

                    metric(
                        icon: "leaf",
                        label: "Recovery Needed",
                        value: "Some"
                    )

                    Spacer(minLength: 8)

                    metric(
                        icon: "infinity.circle",
                        label: "Balance",
                        value: "Good"
                    )
                }
            }
            .padding(20)
        }
    }

    private func metric(icon: String, label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(BondlyTheme.accentMuted(for: colorScheme))

            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Interaction row

struct TodayInteractionCard: View {
    @Environment(\.colorScheme) private var colorScheme

    let title: String
    let timeDetail: String
    let energyImpact: Int
    let status: String
    let iconName: String
    let iconTint: Color

    var body: some View {
        Button(action: {}) {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            BondlyTheme.canvas(for: colorScheme)
                                .opacity(colorScheme == .dark ? 0.5 : 0.65)
                        )
                        .frame(width: 44, height: 44)

                    Image(systemName: iconName)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(iconTint)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))

                    Text(timeDetail)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(BondlyTheme.tertiaryLabel(for: colorScheme))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 4) {
                    Text(energyImpact > 0 ? "+\(energyImpact)" : "\(energyImpact)")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(
                            energyImpact > 0
                            ? BondlyTheme.accent(for: colorScheme)
                            : BondlyTheme.secondaryLabel(for: colorScheme)
                        )

                    Text(status)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                }
            }
            .padding(16)
        }
        .buttonStyle(CalmPressStyle())
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(BondlyTheme.cardBackground(for: colorScheme))
                .shadow(color: BondlyTheme.cardShadow(for: colorScheme), radius: 8, x: 0, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)
        )
    }
}

// MARK: - Gentle insight

struct GentleInsightCard: View {
    @Environment(\.colorScheme) private var colorScheme

    private var cardHeight: CGFloat {
        112
    }

    private var flowerOpacity: Double {
        colorScheme == .dark ? 0.18 : 0.34
    }

    private var quoteOpacity: Double {
        colorScheme == .dark ? 0.70 : 0.82
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous)
                .fill(BondlyTheme.cardBackground(for: colorScheme))
                .shadow(color: BondlyTheme.cardShadow(for: colorScheme), radius: 10, x: 0, y: 4)

            RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous)
                .stroke(BondlyTheme.cardBorder(for: colorScheme), lineWidth: 1)

            Image("GentleInsightFlower")
                .resizable()
                .scaledToFit()
                .frame(width: 126, height: 96)
                .opacity(flowerOpacity)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: 4, y: 6)



            VStack(alignment: .leading, spacing: 7) {
                Text("Gentle Insight")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))

                Text("Meaningful connections restore you.")
                    .font(.callout.weight(.medium))
                    .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.86)

                Text("Quality always outweighs quantity.")
                    .font(.callout.weight(.regular))
                    .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.86)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.top, 18)
            .padding(.leading, 20)
            .padding(.trailing, 118)
        }
        .frame(height: cardHeight)
        .clipShape(RoundedRectangle(cornerRadius: BondlyTheme.cardCornerRadius, style: .continuous))
    }
}

// MARK: - Quick actions removed

struct QuickActionsRow: View {
    var body: some View {
        EmptyView()
    }
}
