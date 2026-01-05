//
//  WorkoutTemplate.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

struct WorkoutTemplate: Identifiable, Codable {
    var id: String
    var name: String
    var goal: FitnessGoal
    var durationMinutes: Int
    var focus: WorkoutFocus
    var exerciseIds: [String] // references into Exercise database
}

enum WorkoutFocus: String, Codable, CaseIterable {
    case upper
    case lower
    case full
    case mixed
    
    var displayName: String {
        switch self {
        case .upper: return "Upper Body"
        case .lower: return "Lower Body"
        case .full: return "Full Body"
        case .mixed: return "Mixed"
        }
    }
}

