//
//  WorkoutRecommendationService.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

class WorkoutRecommendationService {
    static let shared = WorkoutRecommendationService()
    
    private let templateService = WorkoutTemplateService.shared
    
    private init() {}
    
    func recommendWorkout(
        for userProfile: UserProfile,
        focusOverride: WorkoutFocus? = nil,
        durationOverride: Int? = nil
    ) -> WorkoutTemplate? {
        let targetDuration = durationOverride ?? userProfile.preferredDuration
        let targetFocus = focusOverride
        
        var candidates = templateService.allTemplates()
        
        // Filter by goal
        candidates = candidates.filter { $0.goal == userProfile.goal }
        
        // Filter by duration (exact match first)
        var durationMatches = candidates.filter { $0.durationMinutes == targetDuration }
        
        // Filter by focus if specified
        if let focus = targetFocus {
            durationMatches = durationMatches.filter { $0.focus == focus }
        }
        
        // Filter by equipment availability
        durationMatches = durationMatches.filter { template in
            let exercises = templateService.exercises(for: template)
            return exercises.allSatisfy { exercise in
                guard let required = exercise.equipmentRequired else { return true }
                return userProfile.equipment.contains(required) || userProfile.equipment.contains(.none)
            }
        }
        
        // If we have matches, return one
        if !durationMatches.isEmpty {
            return durationMatches.randomElement()
        }
        
        // Relax duration constraint (±5 minutes)
        var relaxedCandidates = candidates.filter { abs($0.durationMinutes - targetDuration) <= 5 }
        
        if let focus = targetFocus {
            relaxedCandidates = relaxedCandidates.filter { $0.focus == focus }
        }
        
        relaxedCandidates = relaxedCandidates.filter { template in
            let exercises = templateService.exercises(for: template)
            return exercises.allSatisfy { exercise in
                guard let required = exercise.equipmentRequired else { return true }
                return userProfile.equipment.contains(required) || userProfile.equipment.contains(.none)
            }
        }
        
        if !relaxedCandidates.isEmpty {
            return relaxedCandidates.randomElement()
        }
        
        // Fallback to generalFitness templates
        var fallbackCandidates = templateService.allTemplates().filter { $0.goal == .generalFitness }
        
        fallbackCandidates = fallbackCandidates.filter { template in
            let exercises = templateService.exercises(for: template)
            return exercises.allSatisfy { exercise in
                guard let required = exercise.equipmentRequired else { return true }
                return userProfile.equipment.contains(required) || userProfile.equipment.contains(.none)
            }
        }
        
        return fallbackCandidates.randomElement()
    }
}

