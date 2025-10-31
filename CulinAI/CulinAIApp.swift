//
//  CulinAIApp.swift
//  CulinAI
//
//  Created by Sai Vikshit Kode on 10/23/25.
//

import SwiftUI

@main
struct CulinAIApp: App {
    
    @State private var recipeStore = RecipeStore()
    @State private var recipeGenerator = AIRecipeGenerator()
    
    var body: some Scene {
        WindowGroup {
            HomeView(
                viewModel: RecipeViewModel(
                    generator: recipeGenerator,
                    store: recipeStore
                )
            ).preferredColorScheme(.light)
            .task {
                try? await recipeStore.load()
            }
        }
    }
}
