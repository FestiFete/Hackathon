//
//  LocalDataSourceProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation

/// Protocol defining local data storage operations
/// This abstraction allows the Domain layer to interact with local storage
/// without knowing the implementation details (UserDefaults, CoreData, etc.)
public protocol LocalDataSourceProtocol {
    /// Set the key we want to act with
    var key: LocalDataSourceKey { get }

    /// Reads objects of a specific type from local storage
    /// - Parameter key: The storage key to read from
    /// - Returns: A set of decoded objects
    /// - Throws: LocalDataSourceError if reading or decoding fails
    func read<T: Codable & Hashable>() throws -> Set<T>

    /// Writes an object to local storage
    /// - Parameters:
    ///   - object: The object to store
    ///   - key: The storage key to write to
    /// - Returns: The updated set of objects after writing
    /// - Throws: LocalDataSourceError if encoding or writing fails
    func write<T: Codable & Hashable>(object: T) throws -> Set<T>

    /// Deletes an object from local storage
    /// - Parameters:
    ///   - object: The object to delete
    ///   - key: The storage key to delete from
    /// - Returns: The updated set of objects after deletion
    /// - Throws: LocalDataSourceError if reading, encoding or writing fails
    func delete<T: Codable & Hashable>(object: T) throws -> Set<T>
}

/// Errors that can occur during local data operations
public enum LocalDataSourceError: Error, Equatable {
    case encodingFailed
    case decodingFailed
    case notFound
    case operationFailed(String)
}
