//
//  RecipeViewModel.swift
//  CulinAI
//
//  ViewModel for recipe generation
//

import Foundation
import Observation

@Observable
@MainActor
final class RecipeViewModel {
    // MARK: - Published State
    
    var rawText: String = ""
    var servings: Int = 2
    var tone: RecipeTone = .simple
    var isGenerating: Bool = false
    var error: String?
    var generatedRecipe: Recipe?
    
    // MARK: - Dependencies
    
    private let generator: RecipeGenerating
    private let store: RecipeStore
    
    // MARK: - Computed Properties
    
    var canGenerate: Bool {
        !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isGenerating
    }
    
    var characterCount: Int {
        rawText.count
    }
    
    // MARK: - Initialization
    
    init(generator: RecipeGenerating, store: RecipeStore) {
        self.generator = generator
        self.store = store
    }
    
    // MARK: - Actions
    
    func generate() async {
        guard canGenerate else { return }
        
        isGenerating = true
        error = nil
        generatedRecipe = nil
        
        Haptics.light()
        
        do {
            let input = IngredientInput(rawText: rawText)
            let recipe = try await generator.generateRecipe(
                from: input,
                servings: servings,
                tone: tone
            )
            
            generatedRecipe = recipe
            Haptics.success()
            
        } catch {
            self.error = error.localizedDescription
            Haptics.error()
        }
        
        isGenerating = false
    }
    
    func saveCurrentRecipe() async {
        guard let recipe = generatedRecipe else { return }
        
        do {
            try await store.save(recipe: recipe)
            Haptics.success()
        } catch {
            self.error = "Failed to save recipe: \(error.localizedDescription)"
            Haptics.error()
        }
    }
    
    func reset() {
        rawText = ""
        servings = 2
        tone = .simple
        error = nil
        generatedRecipe = nil
    }
    
    func dismissError() {
        error = nil
    }
}

