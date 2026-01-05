//
//  MainTabView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI
import UIKit

// Notification for ending workout
extension Notification.Name {
    static let workoutEnded = Notification.Name("workoutEnded")
    static let switchToCalendar = Notification.Name("switchToCalendar")
    static let switchToHome = Notification.Name("switchToHome")
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
                .tag(1)
            
            ManualWorkoutSelectionView()
                .tabItem {
                    Label("Workout", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(3)
        }
        .tint(.tfPrimary)
        .onAppear {
            // Premium tab bar styling
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color.tfBackground)
            appearance.shadowColor = UIColor.black.withAlphaComponent(0.3)
            
            // Selected tab item
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.tfPrimary)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color.tfPrimary)
            ]
            
            // Unselected tab items
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.tfTextTertiary)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor(Color.tfTextTertiary)
            ]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToCalendar)) { _ in
            // Switch to Calendar tab with animation
            withAnimation {
                selectedTab = 1
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToHome)) { _ in
            // Switch to Home tab with animation
            withAnimation {
                selectedTab = 0
            }
        }
    }
}

