//
//  OnboardingView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @State private var navigateToDashboard = false
    
    var body: some View {
        TabView(selection: $viewModel.currentStep) {
            BasicInfoStep(viewModel: viewModel)
                .tag(0)
            
            GoalSelectionStep(viewModel: viewModel)
                .tag(1)
            
            EquipmentSelectionStep(viewModel: viewModel)
                .tag(2)
            
            DurationSelectionStep(viewModel: viewModel)
                .tag(3)
            
            FrequencySelectionStep(viewModel: viewModel)
                .tag(4)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $navigateToDashboard) {
            MainTabView()
        }
    }
}

struct BasicInfoStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: 48) {
                VStack(spacing: 16) {
                    Text("Let's get started")
                        .font(.system(size: 36, weight: .bold, design: .default))
                        .foregroundColor(.tfTextPrimary)
                        .tracking(-0.5)
                        .padding(.top, 20)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        Text("What's your name?")
                            .font(.system(size: 18, weight: .semibold, design: .default))
                            .foregroundColor(.tfTextSecondary)
                            .tracking(0.2)
                        
                        TextField("Enter your name", text: $viewModel.name)
                            .font(.system(size: 18, weight: .regular, design: .default))
                            .foregroundColor(.tfTextPrimary)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 16)
                            .background(Color.tfCard)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.tfDivider, lineWidth: 1)
                            )
                            .tint(.tfPrimary)
                    }
                    .padding(.horizontal, 32)
                }
                
                Spacer()
                
                Button(action: {
                    if !viewModel.name.isEmpty {
                        viewModel.currentStep = 1
                    }
                }) {
                    HStack(spacing: 10) {
                        Text("Next")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .tracking(0.3)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: viewModel.name.isEmpty ? [Color.gray, Color.gray] : [Color.tfPrimary, Color.tfAccent]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(14)
                    .shadow(color: viewModel.name.isEmpty ? Color.clear : Color.tfPrimary.opacity(0.3), radius: 20, x: 0, y: 10)
                }
                .disabled(viewModel.name.isEmpty)
                .buttonStyle(PremiumButtonStyle())
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.tfBackground)
    }
}

struct GoalSelectionStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: 48) {
                VStack(spacing: 20) {
                    Text("What's your fitness goal?")
                        .font(.system(size: 36, weight: .bold, design: .default))
                        .foregroundColor(.tfTextPrimary)
                        .tracking(-0.5)
                        .padding(.top, 20)
                    
                    VStack(spacing: 12) {
                        ForEach(FitnessGoal.allCases, id: \.self) { goal in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    viewModel.selectedGoal = goal
                                }
                            }) {
                                HStack(spacing: 16) {
                                    Text(goal.displayName)
                                        .font(.system(size: 18, weight: .semibold, design: .default))
                                        .foregroundColor(.tfTextPrimary)
                                        .tracking(0.2)
                                    Spacer()
                                    if viewModel.selectedGoal == goal {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundStyle(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    } else {
                                        Circle()
                                            .stroke(Color.tfDivider, lineWidth: 2)
                                            .frame(width: 22, height: 22)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 18)
                                .background(viewModel.selectedGoal == goal ? Color.tfCard : Color.tfCard.opacity(0.5))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(viewModel.selectedGoal == goal ? Color.tfPrimary.opacity(0.5) : Color.tfDivider, lineWidth: viewModel.selectedGoal == goal ? 2 : 1)
                                )
                            }
                            .buttonStyle(PremiumButtonStyle())
                        }
                    }
                    .padding(.horizontal, 32)
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.currentStep = 0
                    }) {
                        Text("Back")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundColor(.tfTextPrimary)
                            .tracking(0.3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.tfCard)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.tfDivider, lineWidth: 1)
                            )
                    }
                    .buttonStyle(PremiumButtonStyle())
                    
                    Button(action: {
                        viewModel.currentStep = 2
                    }) {
                        HStack(spacing: 10) {
                            Text("Next")
                                .font(.system(size: 17, weight: .semibold, design: .default))
                                .tracking(0.3)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: Color.tfPrimary.opacity(0.3), radius: 20, x: 0, y: 10)
                    }
                    .buttonStyle(PremiumButtonStyle())
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.tfBackground)
    }
}

struct EquipmentSelectionStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: 48) {
                VStack(spacing: 20) {
                    Text("What equipment do you have?")
                        .font(.system(size: 36, weight: .bold, design: .default))
                        .foregroundColor(.tfTextPrimary)
                        .tracking(-0.5)
                        .padding(.top, 20)
                    
                    VStack(spacing: 12) {
                        ForEach(EquipmentType.allCases, id: \.self) { equipment in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    viewModel.toggleEquipment(equipment)
                                }
                            }) {
                                HStack(spacing: 16) {
                                    Text(equipment.displayName)
                                        .font(.system(size: 18, weight: .semibold, design: .default))
                                        .foregroundColor(.tfTextPrimary)
                                        .tracking(0.2)
                                    Spacer()
                                    if viewModel.selectedEquipment.contains(equipment) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundStyle(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    } else {
                                        Circle()
                                            .stroke(Color.tfDivider, lineWidth: 2)
                                            .frame(width: 22, height: 22)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 18)
                                .background(viewModel.selectedEquipment.contains(equipment) ? Color.tfCard : Color.tfCard.opacity(0.5))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(viewModel.selectedEquipment.contains(equipment) ? Color.tfPrimary.opacity(0.5) : Color.tfDivider, lineWidth: viewModel.selectedEquipment.contains(equipment) ? 2 : 1)
                                )
                            }
                            .buttonStyle(PremiumButtonStyle())
                        }
                    }
                    .padding(.horizontal, 32)
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.currentStep = 1
                    }) {
                        Text("Back")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundColor(.tfTextPrimary)
                            .tracking(0.3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.tfCard)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.tfDivider, lineWidth: 1)
                            )
                    }
                    .buttonStyle(PremiumButtonStyle())
                    
                    Button(action: {
                        if !viewModel.selectedEquipment.isEmpty {
                            viewModel.currentStep = 3
                        }
                    }) {
                        HStack(spacing: 10) {
                            Text("Next")
                                .font(.system(size: 17, weight: .semibold, design: .default))
                                .tracking(0.3)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: viewModel.selectedEquipment.isEmpty ? [Color.gray, Color.gray] : [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: viewModel.selectedEquipment.isEmpty ? Color.clear : Color.tfPrimary.opacity(0.3), radius: 20, x: 0, y: 10)
                    }
                    .disabled(viewModel.selectedEquipment.isEmpty)
                    .buttonStyle(PremiumButtonStyle())
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.tfBackground)
    }
}

struct DurationSelectionStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    let durations = [10, 15, 20, 25, 30]
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: 48) {
                VStack(spacing: 20) {
                    Text("Preferred workout duration?")
                        .font(.system(size: 36, weight: .bold, design: .default))
                        .foregroundColor(.tfTextPrimary)
                        .tracking(-0.5)
                        .padding(.top, 20)
                    
                    VStack(spacing: 12) {
                        ForEach(durations, id: \.self) { duration in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    viewModel.preferredDuration = duration
                                }
                            }) {
                                HStack(spacing: 16) {
                                    Text("\(duration) minutes")
                                        .font(.system(size: 18, weight: .semibold, design: .default))
                                        .foregroundColor(.tfTextPrimary)
                                        .tracking(0.2)
                                    Spacer()
                                    if viewModel.preferredDuration == duration {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 22, weight: .semibold))
                                            .foregroundStyle(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    } else {
                                        Circle()
                                            .stroke(Color.tfDivider, lineWidth: 2)
                                            .frame(width: 22, height: 22)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 18)
                                .background(viewModel.preferredDuration == duration ? Color.tfCard : Color.tfCard.opacity(0.5))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(viewModel.preferredDuration == duration ? Color.tfPrimary.opacity(0.5) : Color.tfDivider, lineWidth: viewModel.preferredDuration == duration ? 2 : 1)
                                )
                            }
                            .buttonStyle(PremiumButtonStyle())
                        }
                    }
                    .padding(.horizontal, 32)
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.currentStep = 2
                    }) {
                        Text("Back")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundColor(.tfTextPrimary)
                            .tracking(0.3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.tfCard)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.tfDivider, lineWidth: 1)
                            )
                    }
                    .buttonStyle(PremiumButtonStyle())
                    
                    Button(action: {
                        viewModel.currentStep = 4
                    }) {
                        HStack(spacing: 10) {
                            Text("Next")
                                .font(.system(size: 17, weight: .semibold, design: .default))
                                .tracking(0.3)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: Color.tfPrimary.opacity(0.3), radius: 20, x: 0, y: 10)
                    }
                    .buttonStyle(PremiumButtonStyle())
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.tfBackground)
    }
}

struct FrequencySelectionStep: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var navigateToDashboard = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: 48) {
                VStack(spacing: 20) {
                    Text("How many days per week?")
                        .font(.system(size: 36, weight: .bold, design: .default))
                        .foregroundColor(.tfTextPrimary)
                        .tracking(-0.5)
                        .padding(.top, 20)
                    
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            HStack {
                                Text("Days per week")
                                    .font(.system(size: 18, weight: .semibold, design: .default))
                                    .foregroundColor(.tfTextPrimary)
                                    .tracking(0.2)
                                Spacer()
                                Text("\(viewModel.daysPerWeekGoal)")
                                    .font(.system(size: 32, weight: .bold, design: .default))
                                    .foregroundStyle(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .tracking(-0.5)
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 18)
                            .background(Color.tfCard)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.tfDivider, lineWidth: 1)
                            )
                            
                            Stepper("", value: $viewModel.daysPerWeekGoal, in: 1...7)
                                .labelsHidden()
                                .tint(.tfPrimary)
                        }
                        .padding(.horizontal, 32)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.currentStep = 3
                    }) {
                        Text("Back")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                            .foregroundColor(.tfTextPrimary)
                            .tracking(0.3)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.tfCard)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.tfDivider, lineWidth: 1)
                            )
                    }
                    .buttonStyle(PremiumButtonStyle())
                    
                    Button(action: {
                        viewModel.completeOnboarding()
                        navigateToDashboard = true
                    }) {
                        HStack(spacing: 10) {
                            Text("Complete")
                                .font(.system(size: 17, weight: .semibold, design: .default))
                                .tracking(0.3)
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.tfPrimary, Color.tfAccent]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: Color.tfPrimary.opacity(0.3), radius: 20, x: 0, y: 10)
                    }
                    .buttonStyle(PremiumButtonStyle())
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.tfBackground)
        .navigationDestination(isPresented: $navigateToDashboard) {
            MainTabView()
        }
    }
}

