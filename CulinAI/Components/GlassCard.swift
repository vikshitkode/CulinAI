//
//  GlassCard.swift
//  CulinAI
//
//  Glass morphism card component
//

import SwiftUI

struct GlassCard<Content: View>: View {
    
    let content: Content
    let padding: CGFloat
    
    init(padding: CGFloat = Theme.Spacing.md, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.padding = padding
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.xxl)
                    .fill(Theme.primaryAccent.opacity(0.3))
                    .shadow(
                        color: Theme.cardShadow.color,
                        radius: Theme.cardShadow.radius,
                        x: Theme.cardShadow.x,
                        y: Theme.cardShadow.y
                    )
            )
    }
}

#Preview {
    ZStack {
        Theme.background
            .ignoresSafeArea()
        
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Glass Card")
                    .font(Theme.Typography.title2)
                Text("Beautiful glass morphism effect")
                    .font(Theme.Typography.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

