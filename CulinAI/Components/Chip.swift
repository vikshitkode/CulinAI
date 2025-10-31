//
//  Chip.swift
//  CulinAI
//
//  Small info chip component
//

import SwiftUI

struct Chip: View {
    let icon: String
    let text: String
    let accessibilityLabel: String?
    
    init(icon: String, text: String, accessibilityLabel: String? = nil) {
        self.icon = icon
        self.text = text
        self.accessibilityLabel = accessibilityLabel
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(Theme.Typography.caption)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Theme.cardBackground)
        )
        .foregroundStyle(Theme.textSecondary)
        .accessibilityLabel(accessibilityLabel ?? text)
    }
}

#Preview {
    HStack {
        Chip(icon: "clock", text: "25 min", accessibilityLabel: "Total time: 25 minutes")
        Chip(icon: "person.2", text: "2 servings", accessibilityLabel: "Servings: 2")
        Chip(icon: "heat.waves.circle", text: "Served Hot", accessibilityLabel: "Serving temperature: 70°C")
    }
    .padding()
}

