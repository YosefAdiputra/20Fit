//
//  OnboardingViewModel.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var name: String = ""
    @Published var selectedGoal: FitnessGoal = .generalFitness
    @Published var selectedEquipment: Set<EquipmentType> = []
    @Published var preferredDuration: Int = 20
    @Published var daysPerWeekGoal: Int = 3
    
    private let persistenceService = PersistenceService.shared
    
    var isComplete: Bool {
        !name.isEmpty && !selectedEquipment.isEmpty
    }
    
    func toggleEquipment(_ equipment: EquipmentType) {
        if equipment == .none {
            selectedEquipment = [.none]
        } else {
            selectedEquipment.remove(.none)
            if selectedEquipment.contains(equipment) {
                selectedEquipment.remove(equipment)
            } else {
                selectedEquipment.insert(equipment)
            }
        }
    }
    
    func completeOnboarding() {
        let profile = UserProfile(
            name: name,
            goal: selectedGoal,
            equipment: Array(selectedEquipment),
            preferredDuration: preferredDuration,
            daysPerWeekGoal: daysPerWeekGoal,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        persistenceService.saveUserProfile(profile)
    }
}

