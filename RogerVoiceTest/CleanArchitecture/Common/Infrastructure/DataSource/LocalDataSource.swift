//
//  LocalDataSource.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 25/10/2024.
//

import Foundation
import RogerVoicePersistency
import RogerVoiceFoundation

public enum LocalDataSourceKey: String {
    case favoritePlaces
}

/// Implementation of LocalDataSourceProtocol using PersistencyManager
/// This class encapsulates PersistencyManager and provides a clean interface
/// to the Domain layer while keeping infrastructure details hidden
public final class LocalDataSource: LocalDataSourceProtocol {

    // MARK: - Properties

    public let key: LocalDataSourceKey

    // MARK: - Initialization

    public init(key: LocalDataSourceKey) {
        self.key = key
    }

    // MARK: - LocalDataSourceProtocol

    public func read<T: Codable & Hashable>() throws -> Set<T> {
        do {
            let persistencyType = mapKeyToPersistencyType()
            let result: Set<T> = try PersistencyManager.objectPersistency(type: persistencyType, action: .read)
            return result
        } catch {
            #if DEBUG
                LogManager.log("Failed to read from key: \(key), error: \(error)", type: .error, category: .persistency)
            #endif
            throw LocalDataSourceError.decodingFailed
        }
    }

    public func write<T: Codable & Hashable>(object: T) throws -> Set<T> {
        do {
            let persistencyType = mapKeyToPersistencyType()
            let result: Set<T> = try PersistencyManager.objectPersistency(object, type: persistencyType, action: .write)
            return result
        } catch {
            #if DEBUG
                LogManager.log("Failed to write to key: \(key), error: \(error)", type: .error, category: .persistency)
            #endif
            throw LocalDataSourceError.encodingFailed
        }
    }

    public func delete<T: Codable & Hashable>(object: T) throws -> Set<T> {
        do {
            let persistencyType = mapKeyToPersistencyType()
            let result: Set<T> = try PersistencyManager.objectPersistency(object, type: persistencyType, action: .delete)
            return result
        } catch {
            #if DEBUG
                LogManager.log("Failed to delete from key: \(key), error: \(error)", type: .error, category: .persistency)
            #endif
            throw LocalDataSourceError.operationFailed("Delete operation failed")
        }
    }

    // MARK: - Private Helpers

    /// Maps a string key to a PersistencyType
    /// This allows the Domain layer to use simple string keys
    /// while the Infrastructure layer handles the PersistencyType enum
    private func mapKeyToPersistencyType() -> PersistencyType {
        switch key {
            case .favoritePlaces:
                return .places
        }
    }
}
