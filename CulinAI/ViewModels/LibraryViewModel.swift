//
//  LibraryViewModel.swift
//  CulinAI
//
//  ViewModel for recipe library
//

import Foundation
import Observation

@Observable
@MainActor
final class LibraryViewModel {
    // MARK: - Published State
    
    var selectedRecipe: Recipe?
    var isLoading: Bool = false
    var error: String?
    
    // MARK: - Dependencies
    
    private let store: RecipeStore
    
    // MARK: - Computed Properties
    
    var recipes: [Recipe] {
        store.recipes
    }
    
    var isEmpty: Bool {
        recipes.isEmpty
    }
    
    // MARK: - Initialization
    
    init(store: RecipeStore) {
        self.store = store
    }
    
    // MARK: - Actions
    
    func loadRecipes() async {
        isLoading = true
        error = nil
        
        do {
            try await store.load()
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func deleteRecipe(_ recipe: Recipe) async {
        do {
            try await store.delete(recipe.id)
            Haptics.light()
        } catch {
            self.error = "Failed to delete recipe: \(error.localizedDescription)"
            Haptics.error()
        }
    }
    
    func selectRecipe(_ recipe: Recipe) {
        selectedRecipe = recipe
        Haptics.selection()
    }
    
    func dismissError() {
        error = nil
    }
}

