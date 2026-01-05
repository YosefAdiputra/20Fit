//
//  WorkoutSessionViewModel.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class WorkoutSessionViewModel: ObservableObject {
    @Published var template: WorkoutTemplate
    @Published var exercises: [Exercise] = []
    @Published var currentExerciseIndex: Int = 0
    @Published var completedExercises: Set<Int> = []
    @Published var isActive: Bool = false
    @Published var isPaused: Bool = false
    @Published var elapsedTime: TimeInterval = 0
    @Published var exerciseTimeRemaining: TimeInterval = 0
    @Published var showConfetti: Bool = false
    
    private let templateService = WorkoutTemplateService.shared
    private let persistenceService = PersistenceService.shared
    nonisolated(unsafe) private var timer: Timer?
    nonisolated(unsafe) private var exerciseTimer: Timer?
    private var startTime: Date?
    
    var currentExercise: Exercise? {
        guard currentExerciseIndex < exercises.count else { return nil }
        return exercises[currentExerciseIndex]
    }
    
    var progress: Double {
        guard !exercises.isEmpty else { return 0 }
        // Only count non-break exercises for progress
        let nonBreakExercises = exercises.filter { !$0.id.starts(with: "break_") }
        let completedNonBreak = completedExercises.filter { index in
            index < exercises.count && !exercises[index].id.starts(with: "break_")
        }
        guard !nonBreakExercises.isEmpty else { return 0 }
        return Double(completedNonBreak.count) / Double(nonBreakExercises.count)
    }
    
    var isComplete: Bool {
        // Workout is complete when all non-break exercises are done
        let nonBreakExercises = exercises.filter { !$0.id.starts(with: "break_") }
        let completedNonBreak = completedExercises.filter { index in
            index < exercises.count && !exercises[index].id.starts(with: "break_")
        }
        return completedNonBreak.count == nonBreakExercises.count
    }
    
    init(template: WorkoutTemplate) {
        self.template = template
        loadExercises()
    }
    
    private func loadExercises() {
        let workoutExercises = templateService.exercises(for: template)
        
        // Insert breaks between exercises (but not before the first or after the last)
        var exercisesWithBreaks: [Exercise] = []
        for (index, exercise) in workoutExercises.enumerated() {
            exercisesWithBreaks.append(exercise)
            
            // Add a break after each exercise except the last one
            if index < workoutExercises.count - 1 {
                exercisesWithBreaks.append(createBreakExercise())
            }
        }
        
        exercises = exercisesWithBreaks
        if let firstExercise = exercises.first {
            exerciseTimeRemaining = TimeInterval(firstExercise.durationSeconds ?? 60)
        }
    }
    
    private func createBreakExercise() -> Exercise {
        Exercise(
            id: "break_\(UUID().uuidString)",
            name: "Rest",
            category: .full,
            muscleGroup: .fullBody,
            equipmentRequired: nil,
            durationSeconds: 10, // 10 second break
            reps: nil,
            description: "Take a short break before the next exercise.",
            mediaName: nil
        )
    }
    
    var isBreak: Bool {
        guard let exercise = currentExercise else { return false }
        return exercise.id.starts(with: "break_")
    }
    
    var exerciseCounterText: String {
        let nonBreakExercises = exercises.filter { !$0.id.starts(with: "break_") }
        let currentNonBreakIndex = exercises.prefix(currentExerciseIndex + 1).filter { !$0.id.starts(with: "break_") }.count
        if isBreak {
            return "Rest • Exercise \(currentNonBreakIndex) of \(nonBreakExercises.count)"
        } else {
            return "Exercise \(currentNonBreakIndex) of \(nonBreakExercises.count)"
        }
    }
    
    func startWorkout() {
        isActive = true
        isPaused = false
        startTime = Date()
        
        startMainTimer()
        startExerciseTimer()
    }
    
    func pauseWorkout() {
        isPaused = true
        timer?.invalidate()
        exerciseTimer?.invalidate()
    }
    
    func resumeWorkout() {
        isPaused = false
        startMainTimer()
        startExerciseTimer()
    }
    
    func completeCurrentExercise() {
        completedExercises.insert(currentExerciseIndex)
        
        if currentExerciseIndex < exercises.count - 1 {
            moveToNextExercise()
        } else {
            finishWorkout()
        }
    }
    
    func skipCurrentExercise() {
        if currentExerciseIndex < exercises.count - 1 {
            moveToNextExercise()
        } else {
            finishWorkout()
        }
    }
    
    func endWorkout() {
        // End workout early - don't show confetti, just finish
        timer?.invalidate()
        exerciseTimer?.invalidate()
        
        // Log the workout with partial completion
        if let userProfile = persistenceService.loadUserProfile() {
            let completedExerciseIds = exercises.enumerated()
                .filter { completedExercises.contains($0.offset) && !$0.element.id.starts(with: "break_") }
                .map { $0.element.id }
            
            let log = WorkoutLog(
                id: UUID().uuidString,
                userProfileId: userProfile.id,
                templateId: template.id,
                date: Date(),
                durationMinutes: Int(elapsedTime / 60),
                exerciseIdsCompleted: completedExerciseIds
            )
            persistenceService.addWorkoutLog(log)
        }
        
        // Mark as complete to trigger navigation
        // Set all remaining non-break exercises as completed for UI purposes
        for (index, exercise) in exercises.enumerated() {
            if !exercise.id.starts(with: "break_") && !completedExercises.contains(index) {
                completedExercises.insert(index)
            }
        }
    }
    
    private func moveToNextExercise() {
        currentExerciseIndex += 1
        if let exercise = currentExercise {
            exerciseTimeRemaining = TimeInterval(exercise.durationSeconds ?? 60)
            startExerciseTimer()
        }
    }
    
    private func startMainTimer() {
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                guard let startTime = self.startTime else { return }
                self.elapsedTime = Date().timeIntervalSince(startTime)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }
    
    private func startExerciseTimer() {
        exerciseTimer?.invalidate()
        
        guard let exercise = currentExercise, let duration = exercise.durationSeconds else {
            return
        }
        
        exerciseTimeRemaining = TimeInterval(duration)
        
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                if self.exerciseTimeRemaining > 0 {
                    self.exerciseTimeRemaining -= 1
                } else {
                    self.exerciseTimer?.invalidate()
                    // Auto-advance if time-based exercise completes (including breaks)
                    if !self.completedExercises.contains(self.currentExerciseIndex) {
                        // For breaks, mark as completed and move on
                        if self.isBreak {
                            self.completedExercises.insert(self.currentExerciseIndex)
                            if self.currentExerciseIndex < self.exercises.count - 1 {
                                self.moveToNextExercise()
                            } else {
                                self.finishWorkout()
                            }
                        } else {
                            self.completeCurrentExercise()
                        }
                    }
                }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        exerciseTimer = timer
    }
    
    private func finishWorkout() {
        timer?.invalidate()
        exerciseTimer?.invalidate()
        
        showConfetti = true
        
        // Log the workout - only include non-break exercises
        if let userProfile = persistenceService.loadUserProfile() {
            let completedExerciseIds = exercises.enumerated()
                .filter { completedExercises.contains($0.offset) && !$0.element.id.starts(with: "break_") }
                .map { $0.element.id }
            
            let log = WorkoutLog(
                id: UUID().uuidString,
                userProfileId: userProfile.id,
                templateId: template.id,
                date: Date(),
                durationMinutes: Int(elapsedTime / 60),
                exerciseIdsCompleted: completedExerciseIds
            )
            persistenceService.addWorkoutLog(log)
        }
        
        // Hide confetti after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.showConfetti = false
        }
    }
    
    deinit {
        timer?.invalidate()
        exerciseTimer?.invalidate()
    }
}

