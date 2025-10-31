//
//  PrimaryButton.swift
//  CulinAI
//
//  Primary action button
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isEnabled: Bool = true
    var isLoading: Bool = false
    
    var body: some View {
        Button(action: {
            Haptics.light()
            action()
        }) {
            HStack(spacing: Theme.Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
                Text(title)
                    .font(Theme.Typography.headline)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .foregroundStyle(.white)
            .background(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.lg)
                    .fill(isEnabled ? Theme.primaryAccent : Color.gray)
            )
            .shadow(
                color: isEnabled ? Theme.primaryAccent.opacity(0.3) : .clear,
                radius: 8,
                y: 4
            )
        }
        .disabled(!isEnabled || isLoading)
        .animation(Theme.spring, value: isEnabled)
        .animation(Theme.spring, value: isLoading)
    }
}

#Preview {
    VStack(spacing: 20) {
        PrimaryButton(title: "Create Recipe", action: {})
        PrimaryButton(title: "Loading", action: {}, isLoading: true)
        PrimaryButton(title: "Disabled", action: {}, isEnabled: false)
    }
    .padding()
}

