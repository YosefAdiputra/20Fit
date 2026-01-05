//
//  CalendarView.swift
//  20Fit
//
//  Created by Yosef Adiputra on 11/10/25.
//

import SwiftUI

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()
    @State private var selectedDate: Date = Date()
    @State private var showDetailSheet = false
    
    // Track if we should auto-select today's date
    @State private var shouldSelectToday = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Calendar Grid
                    CalendarGridView(
                        selectedDate: $selectedDate,
                        hasWorkout: { date in
                            viewModel.hasWorkout(on: date)
                        },
                        onDateSelected: { date in
                            selectedDate = date
                            viewModel.selectDate(date)
                            if !viewModel.selectedDateLogs.isEmpty {
                                showDetailSheet = true
                            }
                        }
                    )
                    .padding()
                    
                    // Stats
                    let stats = viewModel.computeStats()
                    StatsView(stats: stats)
                        .padding(.horizontal)
                }
                .padding(.bottom)
            }
            .background(Color.tfBackground)
            .navigationTitle("Calendar")
            .sheet(isPresented: $showDetailSheet) {
                CalendarDetailSheet(
                    date: selectedDate,
                    logs: viewModel.selectedDateLogs,
                    templateService: WorkoutTemplateService.shared
                )
            }
            .onAppear {
                viewModel.loadLogs()
                // If we have workouts today, select today and show details
                if viewModel.hasWorkout(on: Date()) {
                    selectedDate = Date()
                    viewModel.selectDate(Date())
                    if !viewModel.selectedDateLogs.isEmpty {
                        // Small delay to ensure view is ready
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            showDetailSheet = true
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .workoutEnded)) { _ in
                // Reload logs when workout ends
                viewModel.loadLogs()
                // Select today's date and show details
                selectedDate = Date()
                viewModel.selectDate(Date())
                if !viewModel.selectedDateLogs.isEmpty {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showDetailSheet = true
                    }
                }
            }
        }
    }
}

struct CalendarGridView: View {
    @Binding var selectedDate: Date
    let hasWorkout: (Date) -> Bool
    let onDateSelected: (Date) -> Void
    
    @State private var currentMonth: Date = Date()
    
    private let calendar = Calendar.current
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    var daysInMonth: [Date?] {
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let firstDayOfWeek = calendar.component(.weekday, from: startOfMonth)
        
        var days: [Date?] = []
        
        // Add empty days for alignment
        for _ in 1..<firstDayOfWeek {
            days.append(nil)
        }
        
        // Add actual days
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Month Header
            HStack {
                Button(action: {
                    currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.tfPrimary)
                }
                
                Spacer()
                
                Text(dateFormatter.string(from: currentMonth))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.tfTextPrimary)
                
                Spacer()
                
                Button(action: {
                    currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.tfPrimary)
                }
            }
            
            // Weekday Headers
            HStack {
                ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.tfTextTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // Days Grid
            let columns = Array(repeating: GridItem(.flexible()), count: 7)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        CalendarDayView(
                            date: date,
                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                            hasWorkout: hasWorkout(date)
                        ) {
                            selectedDate = date
                            onDateSelected(date)
                        }
                    } else {
                        Color.clear
                            .frame(height: 44)
                    }
                }
            }
        }
        .padding()
        .background(Color.tfCard)
        .cornerRadius(20)
    }
}

struct CalendarDayView: View {
    let date: Date
    let isSelected: Bool
    let hasWorkout: Bool
    let onTap: () -> Void
    
    private let calendar = Calendar.current
    
    var dayNumber: Int {
        calendar.component(.day, from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(dayNumber)")
                    .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? .white : .tfTextPrimary)
                
                if hasWorkout {
                    Circle()
                        .fill(isSelected ? .white : .tfPrimary)
                        .frame(width: 6, height: 6)
                } else {
                    Spacer()
                        .frame(height: 6)
                }
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.tfPrimary : Color.clear)
            .cornerRadius(8)
        }
    }
}

struct StatsView: View {
    let stats: (totalWorkouts: Int, totalMinutes: Int, streak: Int, focusDistribution: [WorkoutFocus: Int])
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("This Month")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.tfTextPrimary)
            
            HStack(spacing: 24) {
                PremiumStatItem(icon: "flame.fill", value: "\(stats.streak)", label: "Day Streak")
                PremiumStatItem(icon: "figure.run", value: "\(stats.totalWorkouts)", label: "Workouts")
                PremiumStatItem(icon: "clock.fill", value: "\(stats.totalMinutes)", label: "Minutes")
            }
            
            if !stats.focusDistribution.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Focus Distribution")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.tfTextPrimary)
                    
                    ForEach(WorkoutFocus.allCases, id: \.self) { focus in
                        if let count = stats.focusDistribution[focus], count > 0 {
                            HStack {
                                Text(focus.displayName)
                                    .font(.system(size: 14))
                                    .foregroundColor(.tfTextSecondary)
                                Spacer()
                                Text("\(count)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.tfPrimary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.tfCard)
        .cornerRadius(20)
    }
}

struct CalendarDetailSheet: View {
    let date: Date
    let logs: [WorkoutLog]
    let templateService: WorkoutTemplateService
    @Environment(\.dismiss) var dismiss
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter
    }()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(dateFormatter.string(from: date))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.tfTextPrimary)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    if logs.isEmpty {
                        Text("No workouts on this day")
                            .font(.system(size: 16))
                            .foregroundColor(.tfTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(logs) { log in
                            if let template = templateService.template(by: log.templateId ?? "") {
                                WorkoutLogCard(log: log, template: template)
                                    .padding(.horizontal)
                            }
                        }
                    }
                }
            }
            .background(Color.tfBackground)
            .navigationTitle("Workout Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct WorkoutLogCard: View {
    let log: WorkoutLog
    let template: WorkoutTemplate
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(template.name)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.tfTextPrimary)
            
            HStack(spacing: 8) {
                PremiumPill(text: template.goal.displayName)
                PremiumPill(text: template.focus.displayName)
                PremiumPill(text: "\(log.durationMinutes) min")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.tfCard)
        .cornerRadius(16)
    }
}

