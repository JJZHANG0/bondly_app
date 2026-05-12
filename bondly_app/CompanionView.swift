//
//  CompanionView.swift
//  bondly_app
//

import SwiftUI

struct CompanionView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 12) {
            Text("Companion")
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
            Text("Placeholder — your companion experience.")
                .font(.subheadline)
                .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    CompanionView()
}
