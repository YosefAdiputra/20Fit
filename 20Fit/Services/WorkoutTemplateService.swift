//
//  WorkoutTemplateService.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

class WorkoutTemplateService {
    static let shared = WorkoutTemplateService()
    
    private let persistenceService = PersistenceService.shared
    private var exercises: [Exercise] = []
    private var templates: [WorkoutTemplate] = []
    
    private init() {
        loadData()
    }
    
    private func loadData() {
        exercises = persistenceService.loadExercises()
        templates = persistenceService.loadWorkoutTemplates()
    }
    
    // MARK: - Exercises
    
    func allExercises() -> [Exercise] {
        return exercises
    }
    
    func exercise(by id: String) -> Exercise? {
        return exercises.first { $0.id == id }
    }
    
    func exercises(for category: ExerciseCategory) -> [Exercise] {
        return exercises.filter { $0.category == category }
    }
    
    func exercises(for equipment: [EquipmentType]) -> [Exercise] {
        return exercises.filter { exercise in
            guard let required = exercise.equipmentRequired else { return true }
            return equipment.contains(required) || equipment.contains(.none)
        }
    }
    
    // MARK: - Templates
    
    func allTemplates() -> [WorkoutTemplate] {
        return templates
    }
    
    func template(by id: String) -> WorkoutTemplate? {
        return templates.first { $0.id == id }
    }
    
    func exercises(for template: WorkoutTemplate) -> [Exercise] {
        return template.exerciseIds.compactMap { exerciseId in
            exercises.first { $0.id == exerciseId }
        }
    }
    
    // MARK: - Exercise Swapping
    
    func swapExercise(in template: WorkoutTemplate, at index: Int, with replacement: Exercise) -> WorkoutTemplate? {
        guard index < template.exerciseIds.count else { return nil }
        
        let currentExerciseId = template.exerciseIds[index]
        guard let currentExercise = exercise(by: currentExerciseId) else { return nil }
        
        // Validate replacement matches constraints
        guard replacement.category == currentExercise.category else { return nil }
        guard replacement.equipmentRequired == currentExercise.equipmentRequired else { return nil }
        
        var updatedTemplate = template
        updatedTemplate.exerciseIds[index] = replacement.id
        
        return updatedTemplate
    }
    
    func availableReplacements(for exercise: Exercise, in userEquipment: [EquipmentType]) -> [Exercise] {
        return exercises.filter { candidate in
            candidate.id != exercise.id &&
            candidate.category == exercise.category &&
            (candidate.equipmentRequired == nil || userEquipment.contains(candidate.equipmentRequired ?? .none))
        }
    }
}

