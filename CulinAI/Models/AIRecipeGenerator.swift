//
//  AIRecipeGenerator.swift
//  CulinAI
//
//  On-device AI recipe generation with Apple Foundation Models
//

import Foundation

/// Protocol for recipe generation
protocol RecipeGenerating: Sendable {
    func generateRecipe(
        from input: IngredientInput,
        servings: Int?,
        tone: RecipeTone
    ) async throws -> Recipe
}

/// On-device recipe generator using Apple's Foundation Models
final class AIRecipeGenerator: RecipeGenerating {
    struct Config: Sendable {
        var modelIdentifier: String? // Choose default on-device model
        var maxTokens: Int = 512
        var temperature: Double = 0.6
    }
    
    enum GeneratorError: LocalizedError {
        case modelUnavailable
        case generationFailed(String)
        case invalidResponse
        
        var errorDescription: String? {
            switch self {
            case .modelUnavailable:
                return "On-device model is not available"
            case .generationFailed(let message):
                return "Generation failed: \(message)"
            case .invalidResponse:
                return "Received invalid response from model"
            }
        }
    }
    
    private let config: Config
    
    init(config: Config = .init()) {
        self.config = config
    }
    
    func generateRecipe(from input: IngredientInput, servings: Int?, tone: RecipeTone) async throws -> Recipe {
        
        let systemPrompt = buildSystemPrompt(tone: tone)
        let userPrompt = buildUserPrompt(ingredients: input.rawText, servings: servings)
        
        do {
            // First attempt
            let raw = try await runOnDeviceLLM(
                system: systemPrompt,
                user: userPrompt,
                maxTokens: config.maxTokens,
                temperature: config.temperature
            )
            
            if let recipe = try? parseRecipeResponse(raw, input: input, servings: servings) {
                return recipe
            }
            
            // Retry with stricter instruction
            let stricterSystem = systemPrompt + "\nReturn STRICT JSON only. No commentary. No markdown."
            let raw2 = try await runOnDeviceLLM(
                system: stricterSystem,
                user: userPrompt,
                maxTokens: config.maxTokens,
                temperature: 0.4
            )
            
            if let recipe = try? parseRecipeResponse(raw2, input: input, servings: servings) {
                return recipe
            }
            
            // Fallback to baseline recipe
            return Self.makeFallbackRecipe(from: input.rawText, servings: servings)
            
        } catch {
            // If LLM unavailable, return fallback
            return Self.makeFallbackRecipe(from: input.rawText, servings: servings)
        }
    }
    
    // MARK: - Private Methods
    
    private func buildSystemPrompt(tone: RecipeTone) -> String {
        """
        You are CulinAI, an on-device culinary assistant. Produce concise, safe, step-by-step cooking instructions from ingredients only. You must respond in JSON exactly matching:
        {
          "title": String,
          "servings": Number or null,
          "totalTimeMinutes": Number or null,
          "ingredients": [String],
          "steps": [String]
        }
        Keep ingredients list normalized and steps actionable.
        Tone: \(tone.systemPromptModifier)
        Avoid hallucinating unavailable items. If impossible, return a simple stir-fry baseline.
        """
    }
    
    private func buildUserPrompt(ingredients: String, servings: Int?) -> String {
        let servingsText = servings.map { String($0) } ?? "null"
        return """
        Ingredients: "\(ingredients)"
        Optional servings: \(servingsText)
        Constraints:
        - Use only provided ingredients plus pantry basics (salt, pepper, oil, water).
        - Estimate time and servings if missing.
        - Steps should be 5–10 bullets, each a single action sentence.
        - Title must be appetizing and concise (<= 60 chars).
        Return only JSON. No prose.
        """
    }
    
    private func parseRecipeResponse(_ raw: String, input: IngredientInput, servings: Int?) throws -> Recipe {
        let payload = try JSONValidator.decodeStrict(GeneratedPayload.self, from: raw)
        
        return Recipe(
            id: UUID(),
            title: payload.title,
            servings: payload.servings,
            totalTimeMinutes: payload.totalTimeMinutes,
            ingredients: payload.ingredients,
            steps: payload.steps,
            createdAt: Date()
        )
    }
    
    private static func makeFallbackRecipe(from raw: String, servings: Int?) -> Recipe {
        let items = raw
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        
        return Recipe(
            id: UUID(),
            title: "Quick Stir-Fry",
            servings: servings ?? 2,
            totalTimeMinutes: 20,
            ingredients: items.isEmpty ? ["Mixed vegetables", "Oil", "Salt", "Pepper"] : items,
            steps: [
                "Prep ingredients; slice bite-size.",
                "Heat oil in a pan over medium-high heat.",
                "Stir-fry protein until just cooked; set aside.",
                "Add veggies; cook until crisp-tender.",
                "Return protein; add a splash of water or sauce; toss.",
                "Season with salt and pepper; serve over rice or noodles."
            ],
            createdAt: Date()
        )
    }
    
    /// Run on-device LLM (adapts to available SDK APIs)
    private func runOnDeviceLLM(
        system: String,
        user: String,
        maxTokens: Int,
        temperature: Double
    ) async throws -> String {
        // Attempt to use Apple's on-device Foundation Models if available.
        // Note: Imports must be at file scope; do not import here.
        #if canImport(FoundationModels)
        // TODO: Integrate with Apple's on-device Language Model APIs when available.
        // For now, explicitly signal unavailability so callers use fallback.
        throw GeneratorError.modelUnavailable
        #else
        // For development/simulator: Use a mock response that matches the expected format
        // This allows the app to compile and run even without the actual model
        #if DEBUG
        return mockLLMResponse(ingredients: user, servings: extractServings(from: user))
        #else
        throw GeneratorError.modelUnavailable
        #endif
        #endif
    }
    
    #if DEBUG
    /// Mock LLM response for development/testing
    private func mockLLMResponse(ingredients: String, servings: Int?) -> String {
        // Extract ingredient names from the prompt
        let ingredientList = ingredients
            .components(separatedBy: "Ingredients: \"")[1]
            .components(separatedBy: "\"")[0]
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        
        let recipeTitle = "Pan-Seared " + (ingredientList.first ?? "Delight")
        
        return """
        {
          "title": "\(recipeTitle)",
          "servings": \(servings ?? 2),
          "totalTimeMinutes": 25,
          "ingredients": \(ingredientList.map { "\"\($0)\"" }.joined(separator: ", ").wrapped(in: "[]")),
          "steps": [
            "Prepare all ingredients by washing and chopping as needed.",
            "Heat a large pan over medium-high heat with a drizzle of oil.",
            "Add the main protein or vegetables to the pan.",
            "Cook for 5-7 minutes until golden brown, stirring occasionally.",
            "Add seasonings and any remaining ingredients.",
            "Cook for another 3-5 minutes until everything is well combined.",
            "Taste and adjust seasoning with salt and pepper.",
            "Serve hot and enjoy!"
          ]
        }
        """
    }
    
    private func extractServings(from prompt: String) -> Int? {
        if let servingsLine = prompt.components(separatedBy: "Optional servings: ").last?.components(separatedBy: "\n").first,
           servingsLine != "null",
           let servings = Int(servingsLine) {
            return servings
        }
        return nil
    }
    #endif
    
    // MARK: - Supporting Types
    
    private struct GeneratedPayload: Codable {
        let title: String
        let servings: Int?
        let totalTimeMinutes: Int?
        let ingredients: [String]
        let steps: [String]
    }
}

// Helper extension for string wrapping
private extension String {
    func wrapped(in wrapper: String) -> String {
        let parts = wrapper.split(separator: "[]")
        if parts.count == 2 {
            return String(parts[0]) + self + String(parts[1])
        }
        return wrapper.replacingOccurrences(of: "[]", with: self)
    }
}
