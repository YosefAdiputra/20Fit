//
//  WorkoutSessionView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct WorkoutSessionView: View {
    let template: WorkoutTemplate
    @StateObject private var viewModel: WorkoutSessionViewModel
    @State private var navigateToCompletion = false
    @State private var showEndWorkoutAlert = false
    @Environment(\.dismiss) var dismiss
    
    init(template: WorkoutTemplate) {
        self.template = template
        _viewModel = StateObject(wrappedValue: WorkoutSessionViewModel(template: template))
    }
    
    var body: some View {
        ZStack {
            Color.tfBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Consolidated Timer with Exercise Info
                if let exercise = viewModel.currentExercise {
                    ConsolidatedTimerCard(
                        exercise: exercise,
                        timeRemaining: viewModel.exerciseTimeRemaining,
                        progress: viewModel.progress,
                        exerciseCounterText: viewModel.exerciseCounterText,
                        isBreak: viewModel.isBreak
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                }
                
                // Exercise Checklist
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.exercises.enumerated()), id: \.element.id) { index, exercise in
                            ExerciseChecklistRow(
                                exercise: exercise,
                                index: index,
                                isCurrent: index == viewModel.currentExerciseIndex,
                                isCompleted: viewModel.completedExercises.contains(index),
                                isBreak: exercise.id.starts(with: "break_")
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Controls
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        if !viewModel.isActive {
                            Button(action: {
                                viewModel.startWorkout()
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "play.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                    Text("Start")
                                        .font(.system(size: 16, weight: .semibold, design: .default))
                                        .tracking(0.2)
                                }
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(14)
                                .shadow(color: Color.tfPrimary.opacity(0.3), radius: 15, x: 0, y: 8)
                            }
                            .buttonStyle(PremiumButtonStyle())
                        } else {
                            if viewModel.isPaused {
                                Button(action: {
                                    viewModel.resumeWorkout()
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 14, weight: .semibold))
                                        Text("Resume")
                                            .font(.system(size: 16, weight: .semibold, design: .default))
                                            .tracking(0.2)
                                    }
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(14)
                                    .shadow(color: Color.tfPrimary.opacity(0.3), radius: 15, x: 0, y: 8)
                                }
                                .buttonStyle(PremiumButtonStyle())
                            } else {
                                Button(action: {
                                    viewModel.pauseWorkout()
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "pause.fill")
                                            .font(.system(size: 14, weight: .semibold))
                                        Text("Pause")
                                            .font(.system(size: 16, weight: .semibold, design: .default))
                                            .tracking(0.2)
                                    }
                                    .foregroundColor(.tfTextPrimary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.tfCard)
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.tfDivider, lineWidth: 1)
                                    )
                                }
                                .buttonStyle(PremiumButtonStyle())
                            }
                            
                            Button(action: {
                                if viewModel.currentExerciseIndex < viewModel.exercises.count - 1 {
                                    viewModel.skipCurrentExercise()
                                } else {
                                    viewModel.completeCurrentExercise()
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 14, weight: .semibold))
                                    Text("Next")
                                        .font(.system(size: 16, weight: .semibold, design: .default))
                                        .tracking(0.2)
                                }
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.tfAccent, Color.tfPrimary]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(14)
                                .shadow(color: Color.tfAccent.opacity(0.3), radius: 15, x: 0, y: 8)
                            }
                            .buttonStyle(PremiumButtonStyle())
                        }
                    }
                    
                    // Subtle End Workout button
                    if viewModel.isActive {
                        Button(action: {
                            showEndWorkoutAlert = true
                        }) {
                            Text("End Workout")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.tfTextTertiary)
                                .padding(.vertical, 8)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .confettiOverlay(show: $viewModel.showConfetti)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                if !viewModel.isActive {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 17, weight: .regular))
                        }
                        .foregroundColor(.tfPrimary)
                    }
                }
            }
        }
        .alert("End Workout?", isPresented: $showEndWorkoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("End", role: .destructive) {
                viewModel.endWorkout()
                // Post notification to switch to Home tab first
                NotificationCenter.default.post(name: .switchToHome, object: nil)
                // Post notification to refresh dashboard
                NotificationCenter.default.post(name: .workoutEnded, object: nil)
                // Dismiss after a short delay to allow tab switch
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    dismiss()
                }
            }
        } message: {
            Text("Are you sure you want to end this workout? Your progress will be saved.")
        }
        .onChange(of: viewModel.isComplete) { _, isComplete in
            if isComplete {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    navigateToCompletion = true
                }
            }
        }
        .navigationDestination(isPresented: $navigateToCompletion) {
            WorkoutCompletionView(template: template, duration: Int(viewModel.elapsedTime / 60))
        }
    }
}

struct ConsolidatedTimerCard: View {
    let exercise: Exercise
    let timeRemaining: TimeInterval
    let progress: Double
    let exerciseCounterText: String
    let isBreak: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            // Exercise Name and Icon
            HStack(spacing: 12) {
                if isBreak {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.tfGreen)
                }
                
                Text(exercise.name)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(isBreak ? .tfGreen : .tfTextPrimary)
                    .lineLimit(1)
            }
            
            // Exercise Description
            Text(exercise.description)
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundColor(.tfTextSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            // Countdown Timer
            if exercise.durationSeconds != nil {
                Text("\(Int(timeRemaining))s")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: isBreak ? [Color.tfGreen, Color.tfGreenDark] : [Color.tfPrimary, Color.tfAccent]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .tracking(-2)
            } else if let reps = exercise.reps {
                Text("\(reps) reps")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Equipment (if needed)
            if let equipment = exercise.equipmentRequired {
                Label(equipment.displayName, systemImage: "dumbbell")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.tfTextTertiary)
            }
            
            // Progress Bar
            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 6)
                .background(Color.tfDivider)
                .cornerRadius(3)
            
            // Exercise Counter
            Text(exerciseCounterText)
                .font(.system(size: 13, weight: .medium, design: .default))
                .foregroundColor(.tfTextSecondary)
                .tracking(0.3)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(isBreak ? Color.tfGreen.opacity(0.1) : Color.tfCard)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(isBreak ? Color.tfGreen.opacity(0.3) : Color.tfDivider, lineWidth: 1)
        )
        .shadow(color: isBreak ? Color.tfGreen.opacity(0.2) : Color.black.opacity(0.3), radius: 20, x: 0, y: 8)
    }
}

struct ExerciseChecklistRow: View {
    let exercise: Exercise
    let index: Int
    let isCurrent: Bool
    let isCompleted: Bool
    let isBreak: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            if isBreak {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : (isCurrent ? "pause.circle.fill" : "pause.circle"))
                    .foregroundColor(isCompleted ? .green : (isCurrent ? .tfGreen : .gray))
                    .font(.system(size: 20))
            } else {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : (isCurrent ? "circle.fill" : "circle"))
                    .foregroundColor(isCompleted ? .green : (isCurrent ? .tfPrimary : .gray))
                    .font(.system(size: 20))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.system(size: 16, weight: isCurrent ? .semibold : .regular))
                    .foregroundColor(isCurrent ? (isBreak ? .tfGreen : .tfPrimary) : .tfTextPrimary)
                
                if let duration = exercise.durationSeconds {
                    Text("\(duration)s")
                        .font(.system(size: 12))
                        .foregroundColor(.tfTextTertiary)
                } else if let reps = exercise.reps {
                    Text("\(reps) reps")
                        .font(.system(size: 12))
                        .foregroundColor(.tfTextTertiary)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(isCurrent ? (isBreak ? Color.tfGreen.opacity(0.1) : Color.tfPrimary.opacity(0.1)) : Color.tfCard)
        .cornerRadius(12)
    }
}

