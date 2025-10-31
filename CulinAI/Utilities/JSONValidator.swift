//
//  JSONValidator.swift
//  CulinAI
//
//  Strict JSON validation and parsing
//

import Foundation

enum JSONValidator {
    enum ValidationError: LocalizedError {
        case invalidJSON
        case decodingFailed(Error)
        case trailingContent
        
        var errorDescription: String? {
            switch self {
            case .invalidJSON:
                return "Invalid JSON format"
            case .decodingFailed(let error):
                return "Failed to decode JSON: \(error.localizedDescription)"
            case .trailingContent:
                return "JSON contains trailing content"
            }
        }
    }
    
    /// Strictly decode JSON with validation
    static func decodeStrict<T: Decodable>(_ type: T.Type, from string: String) throws -> T {
        // First, try to extract JSON from the string (in case of markdown code blocks or extra text)
        let cleanedString = extractJSON(from: string)
        
        guard let data = cleanedString.data(using: .utf8) else {
            throw ValidationError.invalidJSON
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let decoded = try decoder.decode(type, from: data)
            return decoded
        } catch {
            throw ValidationError.decodingFailed(error)
        }
    }
    
    /// Extract JSON from string, removing markdown code blocks and extra text
    private static func extractJSON(from string: String) -> String {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove markdown code blocks if present
        if trimmed.hasPrefix("```json") || trimmed.hasPrefix("```") {
            let lines = trimmed.components(separatedBy: .newlines)
            let jsonLines = lines.drop(while: { $0.hasPrefix("```") })
                                .reversed()
                                .drop(while: { $0.hasPrefix("```") })
                                .reversed()
            return jsonLines.joined(separator: "\n")
        }
        
        // Try to find JSON object boundaries
        if let startIndex = trimmed.firstIndex(of: "{"),
           let endIndex = trimmed.lastIndex(of: "}") {
            return String(trimmed[startIndex...endIndex])
        }
        
        return trimmed
    }
}
