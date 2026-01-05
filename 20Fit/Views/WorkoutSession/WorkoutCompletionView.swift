//
//  WorkoutCompletionView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct WorkoutCompletionView: View {
    let template: WorkoutTemplate
    let duration: Int
    @Environment(\.dismiss) var dismiss
    
    private let templateService = WorkoutTemplateService.shared
    
    var exercises: [Exercise] {
        templateService.exercises(for: template)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()
                
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                    
                    Text("Nice work!")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.tfTextPrimary)
                    
                    Text("You just completed a \(duration)-minute \(template.focus.displayName.lowercased()) workout.")
                        .font(.system(size: 18))
                        .foregroundColor(.tfTextSecondary)
                        .multilineTextAlignment(.center)
                }
                
                // Summary
                VStack(spacing: 16) {
                    SummaryRow(label: "Date", value: Date().formatted(date: .abbreviated, time: .shortened))
                    SummaryRow(label: "Exercises", value: "\(exercises.count)")
                    SummaryRow(label: "Duration", value: "\(duration) min")
                    SummaryRow(label: "Focus", value: template.focus.displayName)
                }
                .padding()
                .background(Color.tfCard)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.tfDivider, lineWidth: 1)
                )
                .padding(.horizontal)
                
                Spacer()
                
                Button(action: {
                    // Post notification to switch to Home tab
                    NotificationCenter.default.post(name: .switchToHome, object: nil)
                    // Post notification to refresh dashboard
                    NotificationCenter.default.post(name: .workoutEnded, object: nil)
                    // Dismiss after a short delay to allow tab switch
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        dismiss()
                    }
                }) {
                    Text("Done")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.tfPrimary)
                        .cornerRadius(16)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(Color.tfBackground)
            .navigationBarBackButtonHidden(true)
        }
    }
}

struct SummaryRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.tfTextSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.tfTextPrimary)
        }
    }
}

