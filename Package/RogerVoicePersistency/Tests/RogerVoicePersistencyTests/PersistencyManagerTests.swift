//
//  PersistencyManagerTests.swift
//  RogerVoicePersistency
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import Testing
import Foundation
@testable import RogerVoicePersistency

struct PersistencyManagerTests {
    
    @MainActor
    @Test
    func persistTest() throws {
        let objectToPersist: String = "place"
        
        UserDefaults.flushAll()
        
        let readPlaces: Set<String> = try PersistencyManager.objectPersistency(type: .places, action: .read)
        
        #expect(readPlaces.isEmpty)
        
        let persistedObjects: Set<String> = try PersistencyManager.objectPersistency(objectToPersist, type: .places, action: .write)
        #expect(persistedObjects.count == 1)
        #expect(persistedObjects.contains(objectToPersist))
        
        UserDefaults.flushAll()
        
        let readFlushedPlaces: Set<String> = try PersistencyManager.objectPersistency(type: .places, action: .read)
        
        #expect(readFlushedPlaces.isEmpty)
    }
    
    @MainActor
    @Test
    func unicityPersistencyTest() throws {
        let objectToPersist: String = "place"
        
        UserDefaults.flushAll()
        
        let readPlaces: Set<String> = try PersistencyManager.objectPersistency(type: .places, action: .read)
        #expect(readPlaces.isEmpty)
        
        let firstPersistedObjects: Set<String> = try PersistencyManager.objectPersistency(objectToPersist, type: .places, action: .write)
        #expect(firstPersistedObjects.count == 1)
        #expect(firstPersistedObjects.contains(objectToPersist))
        
        let secondPersistedObjects: Set<String> = try PersistencyManager.objectPersistency(objectToPersist, type: .places, action: .write)
        #expect(secondPersistedObjects.count == 1)
        #expect(secondPersistedObjects.contains(objectToPersist))
        
        UserDefaults.flushAll()
        
        let readFlushedPlaces: Set<String> = try PersistencyManager.objectPersistency(type: .places, action: .read)
        #expect(readFlushedPlaces.isEmpty)
    }
    
    @MainActor
    @Test
    func multipleObjectPersistencyTest() throws {
        let firstObjectToPersist: String = "first place"
        let secondObjectToPersist: String = "second place"
        
        UserDefaults.flushAll()
        
        let readPlaces: Set<String> = try PersistencyManager.objectPersistency(type: .places, action: .read)
        #expect(readPlaces.isEmpty)
        
        let firstPersistedObjects: Set<String> = try PersistencyManager.objectPersistency(firstObjectToPersist, type: .places, action: .write)
        #expect(firstPersistedObjects.count == 1)
        #expect(firstPersistedObjects.contains(firstObjectToPersist))
        
        let secondPersistedObjects: Set<String> = try PersistencyManager.objectPersistency(secondObjectToPersist, type: .places, action: .write)
        #expect(secondPersistedObjects.count == 2)
        #expect(secondPersistedObjects.contains(secondObjectToPersist))
        
        UserDefaults.flushAll()
        
        let readFlushedPlaces: Set<String> = try PersistencyManager.objectPersistency(type: .places, action: .read)
        #expect(readFlushedPlaces.isEmpty)
    }
}
