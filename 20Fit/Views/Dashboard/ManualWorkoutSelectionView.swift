//
//  ManualWorkoutSelectionView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct ManualWorkoutSelectionView: View {
    @State private var selectedDuration: Int = 20
    @State private var selectedFocus: WorkoutFocus? = nil
    @State private var selectedGoal: FitnessGoal? = nil
    @State private var navigateToWorkoutDetails = false
    @State private var selectedTemplate: WorkoutTemplate?
    
    private let templateService = WorkoutTemplateService.shared
    private let persistenceService = PersistenceService.shared
    
    var filteredTemplates: [WorkoutTemplate] {
        var templates = templateService.allTemplates()
        
        if let focus = selectedFocus {
            templates = templates.filter { $0.focus == focus }
        }
        
        if let goal = selectedGoal {
            templates = templates.filter { $0.goal == goal }
        }
        
        templates = templates.filter { abs($0.durationMinutes - selectedDuration) <= 5 }
        
        // Filter by user equipment
        if let userProfile = persistenceService.loadUserProfile() {
            templates = templates.filter { template in
                let exercises = templateService.exercises(for: template)
                return exercises.allSatisfy { exercise in
                    guard let required = exercise.equipmentRequired else { return true }
                    return userProfile.equipment.contains(required) || userProfile.equipment.contains(.none)
                }
            }
        }
        
        return templates
    }
    
    var availableTemplates: [WorkoutTemplate] {
        templateService.allTemplates()
    }
    
    var quickStartTemplate: WorkoutTemplate? {
        filteredTemplates.first ?? availableTemplates.first
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Quick Start Button - always show if any templates exist
                if let template = quickStartTemplate {
                    Button(action: {
                        selectedTemplate = template
                        navigateToWorkoutDetails = true
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 24, weight: .semibold))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Quick Start")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                Text(filteredTemplates.isEmpty ? "Start available workout" : "Start first workout")
                                    .font(.system(size: 14, weight: .medium))
                                    .opacity(0.9)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 24, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfGreen, Color.tfGreenDark]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(20)
                        .shadow(color: Color.tfGreen.opacity(0.4), radius: 15, x: 0, y: 8)
                        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                        .opacity(filteredTemplates.isEmpty ? 0.8 : 1.0)
                    }
                    .buttonStyle(QuickStartButtonStyle())
                    .padding(.horizontal)
                }
                
                // Filters
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Duration")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.tfTextSecondary)
                        Picker("Duration", selection: $selectedDuration) {
                            ForEach([10, 15, 20, 25, 30], id: \.self) { duration in
                                Text("\(duration) min").tag(duration)
                            }
                        }
                        .pickerStyle(.segmented)
                        .tint(.tfPrimary)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Focus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.tfTextSecondary)
                        Picker("Focus", selection: $selectedFocus) {
                            Text("All").tag(nil as WorkoutFocus?)
                            ForEach(WorkoutFocus.allCases, id: \.self) { focus in
                                Text(focus.displayName).tag(focus as WorkoutFocus?)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.tfPrimary)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Goal")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.tfTextSecondary)
                        Picker("Goal", selection: $selectedGoal) {
                            Text("All").tag(nil as FitnessGoal?)
                            ForEach(FitnessGoal.allCases, id: \.self) { goal in
                                Text(goal.displayName).tag(goal as FitnessGoal?)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.tfPrimary)
                    }
                }
                .padding()
                .background(Color.tfCard)
                .cornerRadius(16)
                
                // Templates List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredTemplates) { template in
                            WorkoutTemplateRow(template: template) {
                                selectedTemplate = template
                                navigateToWorkoutDetails = true
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding()
            .background(Color.tfBackground)
            .navigationTitle("Choose Workout")
            .navigationDestination(isPresented: $navigateToWorkoutDetails) {
                if let template = selectedTemplate {
                    WorkoutDetailsView(template: template)
                }
            }
        }
    }
}

struct WorkoutTemplateRow: View {
    let template: WorkoutTemplate
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                Text(template.name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.tfTextPrimary)
                
                HStack(spacing: 8) {
                    PremiumPill(text: template.goal.displayName)
                    PremiumPill(text: template.focus.displayName)
                    PremiumPill(text: "\(template.durationMinutes) min")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.tfCard)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.tfDivider, lineWidth: 1)
            )
        }
        .buttonStyle(PremiumButtonStyle())
    }
}

