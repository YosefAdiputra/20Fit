//
//  UserProfile.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

struct UserProfile: Identifiable, Codable {
    var id: String = UUID().uuidString
    var name: String
    var goal: FitnessGoal
    var equipment: [EquipmentType]
    var preferredDuration: Int // in minutes
    var daysPerWeekGoal: Int
    var createdAt: Date
    var updatedAt: Date
}

enum FitnessGoal: String, Codable, CaseIterable {
    case bodybuilding
    case vo2max
    case generalFitness
    
    var displayName: String {
        switch self {
        case .bodybuilding: return "Bodybuilding"
        case .vo2max: return "VO₂max"
        case .generalFitness: return "General Fitness"
        }
    }
}

enum EquipmentType: String, Codable, CaseIterable {
    case treadmill
    case dumbbells
    case kettlebells
    case mat
    case none
    
    var displayName: String {
        switch self {
        case .treadmill: return "Treadmill"
        case .dumbbells: return "Dumbbells"
        case .kettlebells: return "Kettlebells"
        case .mat: return "Mat"
        case .none: return "None"
        }
    }
}

