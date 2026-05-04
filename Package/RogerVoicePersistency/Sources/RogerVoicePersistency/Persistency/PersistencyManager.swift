//
//  PersistencyManager.swift
//  RogerVoicePersistency
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import RogerVoiceFoundation

public protocol Persistable {
    static func persist<T: Codable & Hashable>(object: T, type: PersistencyType, action: PersistencyAction) throws -> Set<T>
    static func persistedObjects<T: Codable & Hashable >(from persistencyType: PersistencyType) throws -> Set<T>
    static func objectPersistency<T: Codable & Hashable>(_ object: T?, type: PersistencyType, action: PersistencyAction) throws -> Set<T>
}

public struct PersistencyManager {
    static let userDefaultPersistencyQueue = DispatchQueue(label: "RogerVoice.UserDefaults.Persistency.Queue", attributes: .concurrent)
}

extension PersistencyManager: Persistable {
    
    public static func persist<T: Codable & Hashable>(object: T,
                                                      type: PersistencyType,
                                                      action: PersistencyAction) throws -> Set<T> {
        // Get the persisted list of objects
        var persistedArray: Set<T> = try PersistencyManager.persistedObjects(from: type)
        
        // Edit with the object the user just finished
        switch action {
            case .write:
                guard persistedArray.insert(object).inserted == false else { break }
                #if DEBUG
                    LogManager.log("Attempt with action: \(action), on object: \(object) with type: \(type.userDefaultsItem.key), failed due to: \(PersistencyError.alreadyPersisted)", type: .debug, category: .persistency)
                #endif
            case .delete:
                guard persistedArray.remove(object) == nil else { break }
                #if DEBUG
                    LogManager.log("Attempt with action: \(action), on object: \(object) with type: \(type.userDefaultsItem.key), failed due to: \(PersistencyError.notPersisted)", type: .debug, category: .persistency)
                #endif
            default:
                #if DEBUG
                    LogManager.log("Attempt with action: \(action), on object: \(object) with type: \(type.userDefaultsItem.key), failed due to: \(PersistencyError.notPersisted)", type: .debug, category: .persistency)
                #endif
                throw PersistencyError.notManaged
        }
        
        // Encode the ride array to be able to store it in UserDefaults
        guard let encodedObjectToPersist = try? JSONEncoder().encode(persistedArray) else {
            throw PersistencyError.encode
        }
        
        // Store the ride array
        type.userDefaultsItem.update(with: encodedObjectToPersist)
        #if DEBUG
            switch action {
                case .delete:
                LogManager.log("Did delete object with type: \(type.userDefaultsItem.key), object: \(object)", type: .debug, category: .persistency)
            
                case.write:
                LogManager.log("Did persist object with type: \(type.userDefaultsItem.key), object: \(object)", type: .debug, category: .persistency)
            
                default:
                LogManager.log("Case not managed with type: \(type.userDefaultsItem.key), object: \(object)", type: .debug, category: .persistency)
            
            }
        #endif
        
        return persistedArray
    }
    
    public static func persistedObjects<T: Codable & Hashable >(from persistencyType: PersistencyType) throws -> Set<T> {
        let persistedData: Data? = persistencyType.userDefaultsItem.value()
        guard let persistedData else {
            return Set<T>()
        }
        
        guard let persistedOjects = try? JSONDecoder().decode(Set<T>.self, from: persistedData) else {
            #if DEBUG
                LogManager.log("Unable to decode persisted object data: \(persistedData), with type: \(persistencyType)", type: .debug, category: .persistency)
            #endif
            
            throw PersistencyError.decode
        }
        
        guard !persistedOjects.isEmpty else {
            #if DEBUG
                LogManager.log("Did not retreive any persisted object with type: \(persistencyType)", type: .debug, category: .persistency)
            #endif
            
            return persistedOjects
        }
        
        #if DEBUG
            LogManager.log("Did retreive object: \(persistedOjects) with type: \(persistencyType)", type: .debug, category: .persistency)
        #endif
        
        return persistedOjects
    }

    public static func objectPersistency<T: Codable & Hashable>(_ object: T? = nil, type: PersistencyType, action: PersistencyAction) throws -> Set<T> {
        try userDefaultPersistencyQueue.sync {
            switch (action, object) {
                case (.read, _):
                    return try PersistencyManager.persistedObjects(from: type)
                case (_, .some(let object)):
                    return try PersistencyManager.persist(object: object, type: type, action: action)
                default:
                    return Set<T>()
            }
        }
    }
}
