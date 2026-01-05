//
//  ProfileView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showResetAlert = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if viewModel.userProfile != nil {
                        // Profile Info
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Profile")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.tfTextPrimary)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Name")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.tfTextSecondary)
                                TextField("Enter your name", text: $viewModel.name)
                                    .foregroundColor(.tfTextPrimary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 12)
                                    .background(Color.tfCard)
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.tfDivider, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Fitness Goal")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.tfTextSecondary)
                                Picker("Goal", selection: $viewModel.selectedGoal) {
                                    ForEach(FitnessGoal.allCases, id: \.self) { goal in
                                        Text(goal.displayName).tag(goal)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.tfPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 12)
                                .background(Color.tfCard)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.tfPrimary, lineWidth: 1)
                                )
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Equipment")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.tfTextSecondary)
                                VStack(spacing: 8) {
                                    ForEach(EquipmentType.allCases, id: \.self) { equipment in
                                        Button(action: {
                                            viewModel.toggleEquipment(equipment)
                                        }) {
                                            HStack {
                                                Text(equipment.displayName)
                                                    .font(.system(size: 16))
                                                    .foregroundColor(viewModel.selectedEquipment.contains(equipment) ? .tfTextPrimary : .tfTextSecondary)
                                                Spacer()
                                                if viewModel.selectedEquipment.contains(equipment) {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 14, weight: .semibold))
                                                        .foregroundColor(.tfPrimary)
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 14)
                                            .background(Color.tfCard)
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(viewModel.selectedEquipment.contains(equipment) ? Color.tfPrimary.opacity(0.5) : Color.tfDivider, lineWidth: 1)
                                            )
                                        }
                                        .buttonStyle(PremiumButtonStyle())
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Preferred Duration")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.tfTextSecondary)
                                Picker("Duration", selection: $viewModel.preferredDuration) {
                                    ForEach([10, 15, 20, 25, 30], id: \.self) { duration in
                                        Text("\(duration) min").tag(duration)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.tfPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 12)
                                .background(Color.tfCard)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.tfPrimary, lineWidth: 1)
                                )
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Days Per Week Goal")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.tfTextSecondary)
                                Stepper(value: $viewModel.daysPerWeekGoal, in: 1...7) {
                                    Text("\(viewModel.daysPerWeekGoal) days")
                                        .font(.system(size: 16))
                                        .foregroundColor(.tfTextPrimary)
                                }
                                .tint(.tfPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 12)
                                .background(Color.tfCard)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.tfDivider, lineWidth: 1)
                                )
                            }
                        }
                        .padding()
                        .background(Color.tfCard)
                        .cornerRadius(20)
                        
                        // Save Button
                        Button(action: {
                            viewModel.saveProfile()
                        }) {
                            Text("Save Changes")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.tfPrimary)
                                .cornerRadius(16)
                        }
                        .padding(.horizontal)
                        
                        // Reset Button
                        Button(action: {
                            showResetAlert = true
                        }) {
                            Text("Reset App")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.tfCard)
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                        .alert("Reset App", isPresented: $showResetAlert) {
                            Button("Cancel", role: .cancel) { }
                            Button("Reset", role: .destructive) {
                                viewModel.resetApp()
                            }
                        } message: {
                            Text("This will delete all your data including profile and workout logs. This action cannot be undone.")
                        }
                    } else {
                        Text("No profile found")
                            .font(.system(size: 18))
                            .foregroundColor(.tfTextSecondary)
                            .padding()
                    }
                }
                .padding()
            }
            .background(Color.tfBackground)
            .navigationTitle("Profile")
            .onAppear {
                viewModel.loadProfile()
            }
        }
    }
}

