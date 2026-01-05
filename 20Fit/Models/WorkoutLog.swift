//
//  WorkoutLog.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation

struct WorkoutLog: Identifiable, Codable {
    var id: String
    var userProfileId: String
    var templateId: String?
    var date: Date
    var durationMinutes: Int
    var exerciseIdsCompleted: [String]
}

struct WeeklyStats {
    var totalWorkouts: Int
    var totalMinutes: Int
    var streak: Int
    var focusDistribution: [WorkoutFocus: Int]
}

