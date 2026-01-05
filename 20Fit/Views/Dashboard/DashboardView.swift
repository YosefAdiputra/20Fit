//
//  DashboardView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var navigateToWorkoutSession = false
    @State private var navigateToWorkoutDetails = false
    @State private var navigateToManualSelection = false
    
    // Listen for workout ended to refresh stats
    @State private var refreshTrigger = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Premium Greeting Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Hi, \(viewModel.userProfile?.name ?? "there")")
                                    .font(.system(size: 34, weight: .bold, design: .default))
                                    .foregroundColor(.tfTextPrimary)
                                    .tracking(-0.5)
                                
                                if let profile = viewModel.userProfile {
                                    Text("Ready for your \(profile.preferredDuration)-minute \(profile.goal.displayName.lowercased()) session?")
                                        .font(.system(size: 16, weight: .regular, design: .default))
                                        .foregroundColor(.tfTextSecondary)
                                        .tracking(0.1)
                                }
                            }
                            
                            Spacer()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    
                    // Quick Start Button
                    QuickStartButton(
                        onTap: {
                            if let workout = viewModel.recommendedWorkout {
                                navigateToWorkoutSession = true
                            } else {
                                navigateToManualSelection = true
                            }
                        }
                    )
                    .padding(.horizontal, 20)
                    
                    // Recommended Workout Card
                    if let workout = viewModel.recommendedWorkout {
                        RecommendedWorkoutCard(
                            workout: workout,
                            onStart: {
                                navigateToWorkoutSession = true
                            },
                            onViewDetails: {
                                navigateToWorkoutDetails = true
                            }
                        )
                        .padding(.horizontal, 20)
                    }
                    
                    // Quick Actions
                    QuickActionsView(
                        onManualSelection: {
                            navigateToManualSelection = true
                        },
                        onChangeFocus: { focus in
                            viewModel.refreshRecommendation(focusOverride: focus)
                        },
                        onAdjustDuration: { duration in
                            viewModel.refreshRecommendation(durationOverride: duration)
                        }
                    )
                    .padding(.horizontal, 20)
                    
                    // Stats Summary
                    if let stats = viewModel.weeklyStats {
                        StatsSummaryCard(stats: stats)
                            .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 20)
            }
            .background(Color.tfBackground)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Dashboard")
                        .font(.system(size: 34, weight: .bold, design: .default))
                        .foregroundColor(.tfTextPrimary)
                }
            }
            .toolbarBackground(Color.tfBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationDestination(isPresented: $navigateToWorkoutSession) {
                if let workout = viewModel.recommendedWorkout {
                    WorkoutSessionView(template: workout)
                        .onDisappear {
                            // Reset navigation state when workout session disappears
                            navigateToWorkoutSession = false
                        }
                }
            }
            .navigationDestination(isPresented: $navigateToWorkoutDetails) {
                if let workout = viewModel.recommendedWorkout {
                    WorkoutDetailsView(template: workout)
                }
            }
            .navigationDestination(isPresented: $navigateToManualSelection) {
                ManualWorkoutSelectionView()
            }
            .onAppear {
                viewModel.loadData()
            }
            .onReceive(NotificationCenter.default.publisher(for: .workoutEnded)) { _ in
                // Refresh dashboard stats when workout ends
                viewModel.loadData()
                // Reset navigation state
                navigateToWorkoutSession = false
            }
        }
    }
}

struct RecommendedWorkoutCard: View {
    let workout: WorkoutTemplate
    let onStart: () -> Void
    let onViewDetails: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("TODAY'S RECOMMENDED")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .foregroundColor(.tfTextTertiary)
                .tracking(1.2)
                .textCase(.uppercase)
            
            Text(workout.name)
                .font(.system(size: 26, weight: .bold, design: .default))
                .foregroundColor(.tfTextPrimary)
                .tracking(-0.3)
                .lineSpacing(4)
            
            HStack(spacing: 8) {
                PremiumPill(text: workout.goal.displayName)
                PremiumPill(text: workout.focus.displayName)
                PremiumPill(text: "\(workout.durationMinutes) min")
            }
            
            HStack(spacing: 12) {
                Button(action: onStart) {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Start Now")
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
                    .cornerRadius(12)
                }
                .buttonStyle(PremiumButtonStyle())
                
                Button(action: onViewDetails) {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14, weight: .medium))
                        Text("Details")
                            .font(.system(size: 16, weight: .semibold, design: .default))
                            .tracking(0.2)
                    }
                    .foregroundColor(.tfTextPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.tfCard)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.tfDivider, lineWidth: 1)
                    )
                }
                .buttonStyle(PremiumButtonStyle())
            }
        }
        .padding(24)
        .background(Color.tfCard)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.tfDivider, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 8)
    }
}

struct QuickActionsView: View {
    let onManualSelection: () -> Void
    let onChangeFocus: (WorkoutFocus) -> Void
    let onAdjustDuration: (Int) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("QUICK ACTIONS")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .foregroundColor(.tfTextTertiary)
                .tracking(1.2)
                .textCase(.uppercase)
            
            VStack(spacing: 10) {
                Button(action: onManualSelection) {
                    HStack(spacing: 12) {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.tfPrimary)
                            .frame(width: 24)
                        
                        Text("Choose workout manually")
                            .font(.system(size: 16, weight: .medium, design: .default))
                            .foregroundColor(.tfTextPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.tfTextTertiary)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(Color.tfCard)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.tfDivider, lineWidth: 1)
                    )
                }
                .buttonStyle(PremiumButtonStyle())
                
                Menu {
                    ForEach(WorkoutFocus.allCases, id: \.self) { focus in
                        Button(focus.displayName) {
                            onChangeFocus(focus)
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.tfPrimary)
                            .frame(width: 24)
                        
                        Text("Change focus")
                            .font(.system(size: 16, weight: .medium, design: .default))
                            .foregroundColor(.tfTextPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.tfTextTertiary)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(Color.tfCard)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.tfDivider, lineWidth: 1)
                    )
                }
                
                Menu {
                    ForEach([10, 15, 20, 25, 30], id: \.self) { duration in
                        Button("\(duration) minutes") {
                            onAdjustDuration(duration)
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "clock")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.tfPrimary)
                            .frame(width: 24)
                        
                        Text("Adjust duration")
                            .font(.system(size: 16, weight: .medium, design: .default))
                            .foregroundColor(.tfTextPrimary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.tfTextTertiary)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(Color.tfCard)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.tfDivider, lineWidth: 1)
                    )
                }
            }
        }
    }
}

struct StatsSummaryCard: View {
    let stats: WeeklyStats
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("THIS WEEK")
                .font(.system(size: 11, weight: .semibold, design: .default))
                .foregroundColor(.tfTextTertiary)
                .tracking(1.2)
                .textCase(.uppercase)
            
            HStack(spacing: 20) {
                PremiumStatItem(icon: "flame.fill", value: "\(stats.streak)", label: "Day Streak")
                PremiumStatItem(icon: "figure.run", value: "\(stats.totalWorkouts)", label: "Workouts")
                PremiumStatItem(icon: "clock.fill", value: "\(stats.totalMinutes)", label: "Minutes")
            }
        }
        .padding(24)
        .background(Color.tfCard)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.tfDivider, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 8)
    }
}

struct PremiumStatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .default))
                .foregroundColor(.tfTextPrimary)
                .tracking(-0.5)
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .default))
                .foregroundColor(.tfTextSecondary)
                .tracking(0.3)
        }
        .frame(maxWidth: .infinity)
    }
}

struct PremiumPill: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold, design: .default))
            .foregroundColor(.tfPrimary)
            .tracking(0.2)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.tfPrimary.opacity(0.15))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.tfPrimary.opacity(0.3), lineWidth: 1)
            )
    }
}

struct QuickStartButton: View {
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: "play.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Quick Start")
                        .font(.system(size: 20, weight: .bold, design: .default))
                        .foregroundColor(.white)
                        .tracking(-0.3)
                    Text("Start your recommended workout")
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundColor(.white.opacity(0.9))
                        .tracking(0.1)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 22)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.tfGreen, Color.tfGreenDark]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(18)
            .shadow(color: Color.tfGreen.opacity(0.5), radius: 25, x: 0, y: 12)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(QuickStartButtonStyle())
    }
}

struct QuickStartButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

