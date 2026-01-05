//
//  WorkoutDetailsView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct WorkoutDetailsView: View {
    let template: WorkoutTemplate
    @State private var navigateToSession = false
    
    private let templateService = WorkoutTemplateService.shared
    
    var exercises: [Exercise] {
        templateService.exercises(for: template)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        Text(template.name)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.tfTextPrimary)
                        
                        HStack(spacing: 8) {
                            PremiumPill(text: template.goal.displayName)
                            PremiumPill(text: template.focus.displayName)
                            PremiumPill(text: "\(template.durationMinutes) min")
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // Exercises List
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Exercises")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.tfTextPrimary)
                            .padding(.horizontal)
                        
                        ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                            ExerciseDetailRow(exercise: exercise, index: index + 1)
                                .padding(.horizontal)
                        }
                    }
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            navigateToSession = true
                        }) {
                            Text("Start Workout")
                                .font(Font.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.tfPrimary)
                                .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .background(Color.tfBackground)
            .navigationTitle("Workout Details")
            .navigationDestination(isPresented: $navigateToSession) {
                WorkoutSessionView(template: template)
            }
        }
    }
}

struct ExerciseDetailRow: View {
    let exercise: Exercise
    let index: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Index
            Text("\(index)")
                .font(Font.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Color.tfPrimary)
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.tfTextPrimary)
                
                Text(exercise.description)
                    .font(.system(size: 14))
                    .foregroundColor(.tfTextSecondary)
                
                HStack(spacing: 8) {
                    if let duration = exercise.durationSeconds {
                        Label("\(duration)s", systemImage: "clock")
                            .font(.system(size: 12))
                            .foregroundColor(.tfTextTertiary)
                    }
                    if let reps = exercise.reps {
                        Label("\(reps) reps", systemImage: "repeat")
                            .font(.system(size: 12))
                            .foregroundColor(.tfTextTertiary)
                    }
                    if let equipment = exercise.equipmentRequired {
                        Label(equipment.displayName, systemImage: "dumbbell")
                            .font(.system(size: 12))
                            .foregroundColor(.tfTextTertiary)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color.tfCard)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.tfDivider, lineWidth: 1)
        )
    }
}

