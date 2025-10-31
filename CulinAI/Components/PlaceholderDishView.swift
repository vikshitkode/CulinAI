//
//  PlaceholderDishView.swift
//  CulinAI
//
//  Animated placeholder dish image
//

import SwiftUI

struct PlaceholderDishView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: Theme.CornerRadius.xl)
            .fill(
                LinearGradient(
                    colors: [
                        Theme.primaryAccent.opacity(0.6),
                        Theme.secondaryAccent.opacity(0.6),
                        Theme.primaryAccent.opacity(0.6)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 200)
            .overlay(
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.black.opacity(0.8))
            )
            .accessibilityLabel("Recipe image placeholder")
    }
}

#Preview {
    PlaceholderDishView()
        .padding()
}

