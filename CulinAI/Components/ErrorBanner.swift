//
//  ErrorBanner.swift
//  CulinAI
//
//  Error display banner
//

import SwiftUI

struct ErrorBanner: View {
    let message: String
    let onRetry: (() -> Void)?
    
    init(message: String, onRetry: (() -> Void)? = nil) {
        self.message = message
        self.onRetry = onRetry
    }
    
    var body: some View {
        
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Something went wrong")
                        .font(Theme.Typography.headline)
                    Text(message)
                        .font(Theme.Typography.callout)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                if let onRetry {
                    Button("Retry") {
                        Haptics.light()
                        onRetry()
                    }
                    .font(Theme.Typography.callout.weight(.medium))
                    .foregroundStyle(Theme.primaryAccent)
                }
            }.padding()
        
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        ErrorBanner(message: "Failed to generate recipe. Please try again.")
        ErrorBanner(message: "Network connection lost.", onRetry: {})
    }
    .padding()
}

