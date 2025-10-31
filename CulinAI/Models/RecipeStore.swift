//
//  RecipeStore.swift
//  CulinAI
//
//  Local recipe persistence
//

import Foundation
import Observation

/// Recipe storage and persistence
@Observable
final class RecipeStore: Sendable {
    private(set) var recipes: [Recipe] = []
    private let filename = "recipes.json"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }
    
    /// Load recipes from disk
    func load() async throws {
        guard FileHelpers.fileExists(named: filename) else {
            recipes = []
            return
        }
        
        let data = try FileHelpers.read(from: filename)
        let loadedRecipes = try decoder.decode([Recipe].self, from: data)
        
        await MainActor.run {
            self.recipes = loadedRecipes.sorted { $0.createdAt > $1.createdAt }
        }
    }
    
    /// Save a new recipe
    func save(recipe: Recipe) async throws {
        await MainActor.run {
            recipes.insert(recipe, at: 0)
        }
        try await persist()
    }
    
    /// Delete a recipe by ID
    func delete(_ id: UUID) async throws {
        await MainActor.run {
            recipes.removeAll { $0.id == id }
        }
        try await persist()
    }
    
    /// Persist all recipes to disk
    private func persist() async throws {
        let data = try encoder.encode(recipes)
        try FileHelpers.write(data, to: filename)
    }
}

