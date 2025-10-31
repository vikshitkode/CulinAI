//
//  FileHelpers.swift
//  CulinAI
//
//  File system utilities
//

import Foundation

enum FileHelpers {
    enum FileError: LocalizedError {
        case directoryNotFound
        case fileNotFound
        case writeFailure(Error)
        case readFailure(Error)
        
        var errorDescription: String? {
            switch self {
            case .directoryNotFound:
                return "Document directory not found"
            case .fileNotFound:
                return "File not found"
            case .writeFailure(let error):
                return "Failed to write file: \(error.localizedDescription)"
            case .readFailure(let error):
                return "Failed to read file: \(error.localizedDescription)"
            }
        }
    }
    
    /// Get the document directory URL
    static func documentDirectory() throws -> URL {
        guard let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw FileError.directoryNotFound
        }
        return url
    }
    
    /// Get a file URL in the document directory
    static func fileURL(named filename: String) throws -> URL {
        try documentDirectory().appendingPathComponent(filename)
    }
    
    /// Write data to a file
    static func write(_ data: Data, to filename: String) throws {
        let url = try fileURL(named: filename)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw FileError.writeFailure(error)
        }
    }
    
    /// Read data from a file
    static func read(from filename: String) throws -> Data {
        let url = try fileURL(named: filename)
        do {
            return try Data(contentsOf: url)
        } catch {
            throw FileError.readFailure(error)
        }
    }
    
    /// Check if a file exists
    static func fileExists(named filename: String) -> Bool {
        guard let url = try? fileURL(named: filename) else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }
    
    /// Delete a file
    static func delete(filename: String) throws {
        let url = try fileURL(named: filename)
        try FileManager.default.removeItem(at: url)
    }
}

