//
//  Exercise.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

struct Exercise: Identifiable, Codable {
    var id: String
    var name: String
    var category: ExerciseCategory
    var muscleGroup: MuscleGroup
    var equipmentRequired: EquipmentType?
    var durationSeconds: Int? // for time-based
    var reps: Int? // for rep-based
    var description: String
    var mediaName: String? // local asset name or URL string
}

enum ExerciseCategory: String, Codable, CaseIterable {
    case upper
    case lower
    case full
    case cardio
    
    var displayName: String {
        switch self {
        case .upper: return "Upper Body"
        case .lower: return "Lower Body"
        case .full: return "Full Body"
        case .cardio: return "Cardio"
        }
    }
}

enum MuscleGroup: String, Codable, CaseIterable {
    case chest
    case back
    case shoulders
    case arms
    case legs
    case glutes
    case core
    case fullBody
    
    var displayName: String {
        switch self {
        case .chest: return "Chest"
        case .back: return "Back"
        case .shoulders: return "Shoulders"
        case .arms: return "Arms"
        case .legs: return "Legs"
        case .glutes: return "Glutes"
        case .core: return "Core"
        case .fullBody: return "Full Body"
        }
    }
}

