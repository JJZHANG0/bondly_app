//
//  ProfileView.swift
//  bondly_app
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 12) {
            Text("Profile")
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(BondlyTheme.primaryLabel(for: colorScheme))
            Text("Placeholder — account and settings.")
                .font(.subheadline)
                .foregroundStyle(BondlyTheme.secondaryLabel(for: colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ProfileView()
}
