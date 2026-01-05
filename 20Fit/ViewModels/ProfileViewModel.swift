//
//  ProfileViewModel.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var name: String = ""
    @Published var selectedGoal: FitnessGoal = .generalFitness
    @Published var selectedEquipment: Set<EquipmentType> = []
    @Published var preferredDuration: Int = 20
    @Published var daysPerWeekGoal: Int = 3
    
    private let persistenceService = PersistenceService.shared
    
    init() {
        loadProfile()
    }
    
    func loadProfile() {
        userProfile = persistenceService.loadUserProfile()
        
        if let profile = userProfile {
            name = profile.name
            selectedGoal = profile.goal
            selectedEquipment = Set(profile.equipment)
            preferredDuration = profile.preferredDuration
            daysPerWeekGoal = profile.daysPerWeekGoal
        }
    }
    
    func saveProfile() {
        guard var profile = userProfile else { return }
        
        profile.name = name
        profile.goal = selectedGoal
        profile.equipment = Array(selectedEquipment)
        profile.preferredDuration = preferredDuration
        profile.daysPerWeekGoal = daysPerWeekGoal
        profile.updatedAt = Date()
        
        persistenceService.saveUserProfile(profile)
        userProfile = profile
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
    
    func resetApp() {
        persistenceService.resetAllData()
        userProfile = nil
        loadProfile()
    }
}

