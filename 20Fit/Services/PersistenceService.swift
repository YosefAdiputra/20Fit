//
//  PersistenceService.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

class PersistenceService {
    static let shared = PersistenceService()
    
    private let userDefaults = UserDefaults.standard
    private let fileManager = FileManager.default
    
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {}
    
    // MARK: - UserProfile
    
    func loadUserProfile() -> UserProfile? {
        guard let data = userDefaults.data(forKey: "userProfile"),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            return nil
        }
        return profile
    }
    
    func saveUserProfile(_ profile: UserProfile) {
        var updatedProfile = profile
        updatedProfile.updatedAt = Date()
        
        if let data = try? JSONEncoder().encode(updatedProfile) {
            userDefaults.set(data, forKey: "userProfile")
        }
    }
    
    // MARK: - Exercises
    
    func loadExercises() -> [Exercise] {
        // First try to load from bundle (seed data)
        if let url = Bundle.main.url(forResource: "exercises", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let exercises = try? JSONDecoder().decode([Exercise].self, from: data) {
            return exercises
        }
        
        // Fallback: return empty array
        return []
    }
    
    // MARK: - Workout Templates
    
    func loadWorkoutTemplates() -> [WorkoutTemplate] {
        // First try to load from bundle (seed data)
        if let url = Bundle.main.url(forResource: "templates", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let templates = try? JSONDecoder().decode([WorkoutTemplate].self, from: data) {
            return templates
        }
        
        // Fallback: return empty array
        return []
    }
    
    // MARK: - Workout Logs
    
    func loadWorkoutLogs() -> [WorkoutLog] {
        let logsURL = documentsDirectory.appendingPathComponent("workoutLogs.json")
        
        guard let data = try? Data(contentsOf: logsURL),
              let logs = try? JSONDecoder().decode([WorkoutLog].self, from: data) else {
            return []
        }
        
        return logs
    }
    
    func saveWorkoutLogs(_ logs: [WorkoutLog]) {
        let logsURL = documentsDirectory.appendingPathComponent("workoutLogs.json")
        
        if let data = try? JSONEncoder().encode(logs) {
            try? data.write(to: logsURL)
        }
    }
    
    func addWorkoutLog(_ log: WorkoutLog) {
        var logs = loadWorkoutLogs()
        logs.append(log)
        saveWorkoutLogs(logs)
    }
    
    // MARK: - Reset
    
    func resetAllData() {
        userDefaults.removeObject(forKey: "userProfile")
        let logsURL = documentsDirectory.appendingPathComponent("workoutLogs.json")
        try? fileManager.removeItem(at: logsURL)
    }
}

