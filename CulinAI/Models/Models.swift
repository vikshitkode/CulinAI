//
//  Models.swift
//  CulinAI
//
//  Domain models for recipe generation
//

import Foundation

/// Raw ingredient input from the user
struct IngredientInput: Codable, Equatable, Sendable {
    var rawText: String // e.g., "chicken, rice, broccoli, soy sauce"
}

/// Complete recipe with all details
struct Recipe: Codable, Identifiable, Equatable, Sendable, Hashable{
    var id: UUID
    var title: String
    var servings: Int?
    var totalTimeMinutes: Int?
    var ingredients: [String]
    var steps: [String]
    var createdAt: Date
}

/// Tone for recipe generation
enum RecipeTone: String, CaseIterable, Codable, Sendable, Hashable {
    case simple = "Simple"
    case professional = "Professional"
    case cheerful = "Cheerful"
    
    var systemPromptModifier: String {
        switch self {
        case .simple:
            return "Use simple, beginner-friendly language."
        case .professional:
            return "Use professional culinary terminology."
        case .cheerful:
            return "Use cheerful, encouraging language with a friendly tone."
        }
    }
}

