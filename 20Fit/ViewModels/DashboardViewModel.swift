//
//  DashboardViewModel.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var recommendedWorkout: WorkoutTemplate?
    @Published var weeklyStats: WeeklyStats?
    
    private let persistenceService = PersistenceService.shared
    private let recommendationService = WorkoutRecommendationService.shared
    
    init() {
        loadData()
    }
    
    func loadData() {
        userProfile = persistenceService.loadUserProfile()
        
        if let profile = userProfile {
            recommendedWorkout = recommendationService.recommendWorkout(for: profile)
        }
        
        updateWeeklyStats()
    }
    
    func updateWeeklyStats() {
        let logs = persistenceService.loadWorkoutLogs()
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) ?? now
        
        let weekLogs = logs.filter { $0.date >= startOfWeek }
        
        let totalWorkouts = weekLogs.count
        let totalMinutes = weekLogs.reduce(0) { $0 + $1.durationMinutes }
        
        // Calculate streak
        let sortedLogs = logs.sorted { $0.date > $1.date }
        var streak = 0
        var currentDate = calendar.startOfDay(for: now)
        
        for log in sortedLogs {
            let logDate = calendar.startOfDay(for: log.date)
            if logDate == currentDate {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else if logDate < currentDate {
                break
            }
        }
        
        // Focus distribution
        let templateService = WorkoutTemplateService.shared
        var focusDistribution: [WorkoutFocus: Int] = [:]
        
        for log in weekLogs {
            if let templateId = log.templateId,
               let template = templateService.template(by: templateId) {
                focusDistribution[template.focus, default: 0] += 1
            }
        }
        
        weeklyStats = WeeklyStats(
            totalWorkouts: totalWorkouts,
            totalMinutes: totalMinutes,
            streak: streak,
            focusDistribution: focusDistribution
        )
    }
    
    func refreshRecommendation(focusOverride: WorkoutFocus? = nil, durationOverride: Int? = nil) {
        guard let profile = userProfile else { return }
        recommendedWorkout = recommendationService.recommendWorkout(
            for: profile,
            focusOverride: focusOverride,
            durationOverride: durationOverride
        )
    }
}

