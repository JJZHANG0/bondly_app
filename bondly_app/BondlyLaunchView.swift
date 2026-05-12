//
//  BondlyLaunchView.swift
//  bondly_app
//
//  Premium typographic splash: stroke reveal → fill → subtle glow → handoff to main UI.
//

import SwiftUI

// MARK: - Wordmark stroke geometry (normalized 0…1 per letter cell)

private enum BondlyWordmarkStrokePaths {
    /// One subpath per letter, drawn left-to-right; trim is applied per letter from global progress.
    static func path(for letterIndex: Int, in size: CGSize) -> Path {
        let w = size.width
        let h = size.height
        var p = Path()

        switch letterIndex {
        case 0: // B
            let sx = w * 0.14
            let stemTop = h * 0.06
            let stemBot = h * 0.94
            let midY = h * 0.48
            let outerR = w * 0.62
            p.move(to: CGPoint(x: sx, y: stemTop))
            p.addLine(to: CGPoint(x: sx, y: stemBot))
            p.move(to: CGPoint(x: sx, y: stemTop))
            p.addQuadCurve(
                to: CGPoint(x: outerR, y: h * 0.26),
                control: CGPoint(x: outerR * 0.92, y: stemTop)
            )
            p.addQuadCurve(
                to: CGPoint(x: sx, y: midY),
                control: CGPoint(x: outerR, y: h * 0.36)
            )
            p.move(to: CGPoint(x: sx, y: midY))
            p.addQuadCurve(
                to: CGPoint(x: outerR * 0.98, y: h * 0.74),
                control: CGPoint(x: outerR, y: h * 0.58)
            )
            p.addQuadCurve(
                to: CGPoint(x: sx, y: stemBot),
                control: CGPoint(x: outerR * 0.9, y: stemBot)
            )

        case 1: // O (squircle-ish rounded rect outline)
            let inset = min(w, h) * 0.1
            let r = min(w, h) * 0.38
            let rect = CGRect(
                x: inset,
                y: h * 0.06,
                width: w - inset * 2,
                height: h * 0.88
            )
            p.addRoundedRect(in: rect, cornerSize: CGSize(width: r, height: r))

        case 2: // N — one continuous stroke: left stem, diagonal to top-right, right stem down
            let lx = w * 0.16
            let rx = w * 0.84
            let top = h * 0.08
            let bot = h * 0.92
            p.move(to: CGPoint(x: lx, y: top))
            p.addLine(to: CGPoint(x: lx, y: bot))
            p.addLine(to: CGPoint(x: rx, y: top))
            p.addLine(to: CGPoint(x: rx, y: bot))

        case 3: // D — stem then outer bowl curve
            let sx = w * 0.14
            let stemTop = h * 0.08
            let stemBot = h * 0.92
            p.move(to: CGPoint(x: sx, y: stemTop))
            p.addLine(to: CGPoint(x: sx, y: stemBot))
            p.move(to: CGPoint(x: sx, y: stemTop))
            p.addCurve(
                to: CGPoint(x: sx, y: stemBot),
                control1: CGPoint(x: w * 0.92, y: h * 0.22),
                control2: CGPoint(x: w * 0.92, y: h * 0.78)
            )

        case 4: // L
            let lx = w * 0.22
            let top = h * 0.08
            let bot = h * 0.88
            let rx = w * 0.88
            let corner: CGFloat = min(w, h) * 0.08
            p.move(to: CGPoint(x: lx, y: top))
            p.addLine(to: CGPoint(x: lx, y: bot - corner))
            p.addQuadCurve(
                to: CGPoint(x: lx + corner, y: bot),
                control: CGPoint(x: lx, y: bot)
            )
            p.addLine(to: CGPoint(x: rx, y: bot))

        case 5: // Y
            let cx = w * 0.5
            let joinY = h * 0.42
            let topL = CGPoint(x: w * 0.12, y: h * 0.08)
            let topR = CGPoint(x: w * 0.88, y: h * 0.08)
            let stemBot = CGPoint(x: cx, y: h * 0.92)
            p.move(to: topL)
            p.addLine(to: CGPoint(x: cx, y: joinY))
            p.addLine(to: topR)
            p.move(to: CGPoint(x: cx, y: joinY))
            p.addLine(to: stemBot)

        default:
            break
        }

        return p
    }

    static let letterCount = 6
}

// MARK: - Stroked letters row

private struct BondlyWordmarkStrokeRow: View {
    var progress: CGFloat
    var color: Color
    var lineWidth: CGFloat
    var letterWidth: CGFloat
    var letterHeight: CGFloat
    var letterSpacing: CGFloat

    var body: some View {
        HStack(spacing: letterSpacing) {
            ForEach(0..<BondlyWordmarkStrokePaths.letterCount, id: \.self) { index in
                let local = letterTrim(index: index, global: progress)
                BondlyWordmarkStrokePaths.path(for: index, in: CGSize(width: letterWidth, height: letterHeight))
                    .trim(from: 0, to: local)
                    .stroke(
                        color,
                        style: StrokeStyle(
                            lineWidth: lineWidth,
                            lineCap: .round,
                            lineJoin: .round
                        )
                    )
                    .frame(width: letterWidth, height: letterHeight)
            }
        }
    }

    private func letterTrim(index: Int, global: CGFloat) -> CGFloat {
        let n = CGFloat(BondlyWordmarkStrokePaths.letterCount)
        let start = CGFloat(index) / n
        let span = 1 / n
        return min(1, max(0, (global - start) / span))
    }
}

// MARK: - Launch screen

struct BondlyLaunchView: View {
    var onFinished: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    @State private var drawProgress: CGFloat = 0
    @State private var fillOpacity: Double = 0
    @State private var glowOpacity: Double = 0
    @State private var logoScale: CGFloat = 0.98
    @State private var screenOpacity: Double = 1
    @State private var strokeOpacity: Double = 1
    @State private var didStartSequence = false

    private let strokeDrawDuration: Double = 1.25
    private let fillDuration: Double = 0.45
    private let holdAfterFill: Double = 0.32
    private let exitDuration: Double = 0.35
    private let fillStartDelay: Double = 0.04

    var body: some View {
        ZStack {
            splashBackground
                .ignoresSafeArea()

            ZStack {
                glowLayer

                BondlyWordmarkStrokeRow(
                    progress: drawProgress,
                    color: logoColor,
                    lineWidth: 1.35,
                    letterWidth: letterWidth,
                    letterHeight: letterHeight,
                    letterSpacing: letterSpacing
                )
                .opacity(strokeOpacity)

                Text("BONDLY")
                    .font(.system(size: 54, weight: .medium, design: .rounded))
                    .tracking(10)
                    .foregroundStyle(logoColor)
                    .opacity(fillOpacity)
            }
            .scaleEffect(logoScale)
            .opacity(screenOpacity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bondly")
        .onAppear(perform: startIfNeeded)
    }

    private var splashBackground: Color {
        if colorScheme == .dark {
            return Color(red: 0.031, green: 0.031, blue: 0.035)
        }
        return Color(red: 0.953, green: 0.937, blue: 0.906)
    }

    private var logoColor: Color {
        if colorScheme == .dark {
            return Color(red: 0.97, green: 0.96, blue: 0.99)
        }
        return Color(red: 0.12, green: 0.12, blue: 0.13)
    }

    private var accentGlow: Color {
        BondlyTheme.accent(for: colorScheme).opacity(colorScheme == .dark ? 0.42 : 0.32)
    }

    private var letterWidth: CGFloat { 46 }
    private var letterHeight: CGFloat { 58 }
    private var letterSpacing: CGFloat { 4 }

    @ViewBuilder
    private var glowLayer: some View {
        Text("BONDLY")
            .font(.system(size: 54, weight: .medium, design: .rounded))
            .tracking(10)
            .foregroundStyle(accentGlow)
            .blur(radius: 22)
            .opacity(glowOpacity * 0.85)
    }

    private func startIfNeeded() {
        guard !didStartSequence else { return }
        didStartSequence = true

        withAnimation(.easeOut(duration: strokeDrawDuration * 0.35)) {
            logoScale = 1.0
        }

        withAnimation(.easeInOut(duration: strokeDrawDuration)) {
            drawProgress = 1
        }

        let fillStart = strokeDrawDuration + fillStartDelay
        DispatchQueue.main.asyncAfter(deadline: .now() + fillStart) {
            withAnimation(.easeOut(duration: fillDuration)) {
                fillOpacity = 1
                glowOpacity = 1
            }
        }

        let strokeFadeStart = fillStart + fillDuration * 0.55
        DispatchQueue.main.asyncAfter(deadline: .now() + strokeFadeStart) {
            withAnimation(.easeOut(duration: fillDuration * 0.5)) {
                strokeOpacity = 0
            }
        }

        let glowEase = fillStart + fillDuration + 0.08
        DispatchQueue.main.asyncAfter(deadline: .now() + glowEase) {
            withAnimation(.easeInOut(duration: 0.28)) {
                glowOpacity = 0.38
            }
        }

        let exitStart = fillStart + fillDuration + holdAfterFill
        DispatchQueue.main.asyncAfter(deadline: .now() + exitStart) {
            withAnimation(.easeInOut(duration: exitDuration)) {
                screenOpacity = 0
                logoScale = 1.02
            }
        }

        let total = exitStart + exitDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + total) {
            onFinished()
        }
    }
}

// MARK: - Previews

#Preview("Launch — Light") {
    BondlyLaunchView(onFinished: {})
        .preferredColorScheme(.light)
}

#Preview("Launch — Dark") {
    BondlyLaunchView(onFinished: {})
        .preferredColorScheme(.dark)
}
