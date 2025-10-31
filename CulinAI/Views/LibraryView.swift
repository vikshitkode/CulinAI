//
//  LibraryView.swift
//  CulinAI
//
//  Saved recipes library
//

import SwiftUI

struct LibraryView: View {
    
    @Bindable var viewModel: LibraryViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    loadingView
                } else if viewModel.isEmpty {
                    EmptyView
                } else {
                    recipeList
                }
            }
            .navigationTitle("Recipe Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.primaryAccent)
                }
            }
            .task {
                await viewModel.loadRecipes()
            }
            .sheet(item: $viewModel.selectedRecipe) { recipe in
                NavigationStack {
                    ResultView(recipe: recipe)
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ProgressView()
                .tint(Theme.primaryAccent)
            Text("Loading recipes…")
                .font(Theme.Typography.callout)
                .foregroundStyle(.secondary)
        }
    }
    
    private var EmptyView: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "book.closed")
                .font(.system(size: 60))
                .foregroundStyle(Theme.primaryAccent.opacity(0.8))
            
            Text("No Saved Recipes")
                .font(Theme.Typography.title2)
            
            Text("Create and save recipes to see them here")
                .font(Theme.Typography.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.Spacing.xl)
    }
    
    private var recipeList: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.md) {
                ForEach(viewModel.recipes) { recipe in
                    RecipeCard(recipe: recipe)
                        .onTapGesture {
                            viewModel.selectRecipe(recipe)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                Task {
                                    await viewModel.deleteRecipe(recipe)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(Theme.Spacing.md)
        }
    }
}


struct RecipeCard: View {
    let recipe: Recipe
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(recipe.title)
                    .font(Theme.Typography.title3)
                    .lineLimit(2)
                
                HStack(spacing: Theme.Spacing.sm) {
                    if let time = recipe.totalTimeMinutes {
                        Label("\(time) min", systemImage: "clock")
                            .font(Theme.Typography.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let servings = recipe.servings {
                        Label("\(servings)", systemImage: "person.2")
                            .font(Theme.Typography.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(recipe.createdAt, style: .date)
                        .font(Theme.Typography.caption)
                        .foregroundStyle(.tertiary)
                }
                
                Divider()
                
                Text("\(recipe.ingredients.count) ingredients • \(recipe.steps.count) steps")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Recipe: \(recipe.title)")
        .accessibilityHint("Double tap to view details")
    }
}

#Preview {
    LibraryView(viewModel: LibraryViewModel(store: RecipeStore()))
}
