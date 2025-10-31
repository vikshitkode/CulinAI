//
//  ResultView.swift
//  CulinAI
//
//  Recipe result display
//

import SwiftUI

struct ResultView: View {
    
    let recipe: Recipe
    let viewModel: RecipeViewModel?
    
    @Environment(\.dismiss) var dismiss
    @State private var showSaveToast = false
    @State private var shareItem: RecipeShareItem?
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    
    init(recipe: Recipe, viewModel: RecipeViewModel? = nil) {
        self.recipe = recipe
        self.viewModel = viewModel
    }
    
    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    // Dish placeholder
                    PlaceholderDishView()
                        .padding(.top, Theme.Spacing.sm)
                    
                    // Recipe content
                    VStack(spacing: Theme.Spacing.lg) {
                        titleSection
                        metaSection
                        ingredientsSection.frame(maxWidth: .infinity, alignment: .leading)
                        Divider()
                        stepsSection.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // Actions
                    if viewModel != nil {
                        actionsSection
                    }
                }
                .padding(Theme.Spacing.md)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .top) {
            if showSaveToast {
                toastView
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    shareItem = RecipeShareItem(recipe: recipe)
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share recipe")
            }
        }
        .sheet(item: $shareItem) { item in
            ShareSheet(activityItems: [item.text])
        }
    }
    
    
    private var titleSection: some View {
        Text(recipe.title)
            .font(Theme.Typography.largeTitle)
            .multilineTextAlignment(.center)
            .accessibilityAddTraits(.isHeader)
    }
    
    private var metaSection: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let time = recipe.totalTimeMinutes {
                Chip(
                    icon: "clock",
                    text: "\(time) min",
                    accessibilityLabel: "Total time: \(time) minutes"
                )
            }
            
            if let servings = recipe.servings {
                Chip(
                    icon: "person.2",
                    text: "\(servings) serving\(servings == 1 ? "" : "s")",
                    accessibilityLabel: "Servings: \(servings)"
                )
            }
        }
    }
    
    private var ingredientsSection: some View {
        
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Ingredients")
                    .font(Theme.Typography.title2)
                    .accessibilityAddTraits(.isHeader)
                
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    ForEach(Array(recipe.ingredients.enumerated()), id: \.offset) { index, ingredient in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Text("⬩")
                                .foregroundStyle(Theme.primaryAccent)
                            Text(ingredient)
                                .font(Theme.Typography.body)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Ingredient \(index + 1): \(ingredient)")
                    }
                }
            }.padding()
        
    }
    
    private var stepsSection: some View {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Instructions")
                    .font(Theme.Typography.title2)
                    .accessibilityAddTraits(.isHeader)
                
                
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            ZStack {
                                Circle()
                                    .fill(Theme.primaryAccent.opacity(0.2))
                                    .frame(width: 28, height: 28)
                                Text("\(index + 1)")
                                    .font(Theme.Typography.caption.weight(.semibold))
                                    .foregroundStyle(Theme.primaryAccent)
                            }
                            
                            Text(step)
                                .font(Theme.Typography.body)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Step \(index + 1): \(step)")
                    }
                }
            }.padding()
        
    }
    
    private var actionsSection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PrimaryButton(title: "Save to Library") {
                Task {
                    await viewModel?.saveCurrentRecipe()
                    withAnimation(Theme.spring) {
                        showSaveToast = true
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation(Theme.spring) {
                            showSaveToast = false
                        }
                    }
                }
            }
            
            Button("Done") {
                dismiss()
                viewModel?.reset()
            }
            .font(Theme.Typography.headline)
            .foregroundStyle(Theme.primaryAccent)
            .frame(height: 44)
        }
        .padding(.bottom, Theme.Spacing.md)
    }
    
    private var toastView: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text("Saved to Library")
                .font(Theme.Typography.callout.weight(.medium))
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(radius: 8)
        )
        .padding(.top, 8)
    }
}


struct RecipeShareItem: Identifiable {
    let id = UUID()
    let text: String
    
    init(recipe: Recipe) {
        var content = "🍳 \(recipe.title)\n\n"
        
        if let servings = recipe.servings {
            content += "Servings: \(servings)\n"
        }
        if let time = recipe.totalTimeMinutes {
            content += "Time: \(time) minutes\n"
        }
        
        content += "\nIngredients:\n"
        for (index, ingredient) in recipe.ingredients.enumerated() {
            content += "\(index + 1). \(ingredient)\n"
        }
        
        content += "\nInstructions:\n"
        for (index, step) in recipe.steps.enumerated() {
            content += "\(index + 1). \(step)\n"
        }
        
        content += "\n✨ Created with CulinAI"
        
        self.text = content
    }
}


struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        ResultView(
            recipe: Recipe(
                id: UUID(),
                title: "Pan-Seared Chicken with Rice",
                servings: 2,
                totalTimeMinutes: 25,
                ingredients: ["chicken breast", "rice", "broccoli", "soy sauce"],
                steps: [
                    "Prepare all ingredients by washing and chopping.",
                    "Heat pan over medium-high heat.",
                    "Cook chicken until golden brown.",
                    "Add vegetables and stir-fry.",
                    "Season and serve over rice."
                ],
                createdAt: Date()
            )
        )
    }
}

