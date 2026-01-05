//
//  CalendarViewModel.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CalendarViewModel: ObservableObject {
    @Published var logs: [WorkoutLog] = []
    @Published var selectedDate: Date?
    @Published var selectedDateLogs: [WorkoutLog] = []
    
    private let persistenceService = PersistenceService.shared
    private let templateService = WorkoutTemplateService.shared
    
    init() {
        loadLogs()
    }
    
    func loadLogs() {
        logs = persistenceService.loadWorkoutLogs()
    }
    
    func logs(for date: Date) -> [WorkoutLog] {
        let calendar = Calendar.current
        return logs.filter { log in
            calendar.isDate(log.date, inSameDayAs: date)
        }
    }
    
    func hasWorkout(on date: Date) -> Bool {
        !logs(for: date).isEmpty
    }
    
    func selectDate(_ date: Date) {
        selectedDate = date
        selectedDateLogs = logs(for: date)
    }
    
    func template(for log: WorkoutLog) -> WorkoutTemplate? {
        guard let templateId = log.templateId else { return nil }
        return templateService.template(by: templateId)
    }
    
    func computeStats() -> (totalWorkouts: Int, totalMinutes: Int, streak: Int, focusDistribution: [WorkoutFocus: Int]) {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        
        let monthLogs = logs.filter { $0.date >= startOfMonth }
        
        let totalWorkouts = monthLogs.count
        let totalMinutes = monthLogs.reduce(0) { $0 + $1.durationMinutes }
        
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
        var focusDistribution: [WorkoutFocus: Int] = [:]
        
        for log in monthLogs {
            if let templateId = log.templateId,
               let template = templateService.template(by: templateId) {
                focusDistribution[template.focus, default: 0] += 1
            }
        }
        
        return (totalWorkouts, totalMinutes, streak, focusDistribution)
    }
}

