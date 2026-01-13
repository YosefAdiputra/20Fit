# 20Fit

A modern iOS fitness app built with SwiftUI that provides personalized workout recommendations and tracks your fitness journey.

## Overview

20Fit is a comprehensive fitness application designed to help users achieve their fitness goals through personalized workout recommendations, progress tracking, and an intuitive user interface. The app adapts to your fitness goals, available equipment, and preferred workout duration.

## Features

### 🏋️ Workout Management
- **Personalized Recommendations**: AI-powered workout suggestions based on your profile, goals, and equipment
- **Workout Templates**: Pre-built workout templates for various fitness goals (Bodybuilding, VO₂max, General Fitness)
- **Manual Workout Selection**: Choose from a curated list of exercises and create custom workouts
- **Workout Session Tracking**: Real-time workout tracking with exercise completion and rest timers

### 📊 Progress Tracking
- **Calendar View**: Visual calendar to track your workout history
- **Weekly Statistics**: Track your workout streak, total workouts, and total minutes
- **Workout Logs**: Detailed logs of completed workouts with exercise details

### 🎯 User Profiles
- **Customizable Goals**: Set your fitness goal (Bodybuilding, VO₂max, or General Fitness)
- **Equipment Selection**: Specify available equipment (Treadmill, Dumbbells, Mat, or None)
- **Duration Preferences**: Set your preferred workout duration (10-30 minutes)
- **Weekly Goals**: Configure your target days per week

### 🎨 Premium UI/UX
- **Modern Design**: Beautiful, premium interface with custom color themes
- **Smooth Animations**: Polished interactions and transitions
- **Dark Mode Support**: Optimized for both light and dark appearances

## Project Structure

```
20Fit/
├── Models/
│   ├── Exercise.swift          # Exercise data model
│   ├── UserProfile.swift       # User profile and preferences
│   ├── WorkoutLog.swift        # Workout completion logs
│   └── WorkoutTemplate.swift   # Workout template structure
├── Services/
│   ├── PersistenceService.swift           # Data persistence layer
│   ├── WorkoutRecommendationService.swift # Workout recommendation logic
│   └── WorkoutTemplateService.swift      # Workout template management
├── ViewModels/
│   ├── CalendarViewModel.swift      # Calendar view logic
│   ├── DashboardViewModel.swift    # Dashboard state management
│   ├── OnboardingViewModel.swift   # Onboarding flow
│   ├── ProfileViewModel.swift      # Profile management
│   └── WorkoutSessionViewModel.swift # Workout session state
├── Views/
│   ├── Calendar/              # Calendar view components
│   ├── Dashboard/             # Dashboard and quick actions
│   ├── Onboarding/            # User onboarding flow
│   ├── Profile/               # Profile settings
│   ├── Shared/                # Reusable UI components
│   ├── Welcome/               # Welcome screen
│   └── WorkoutSession/        # Workout execution views
└── Assets.xcassets/           # App icons and color assets
```

## Requirements

- iOS 15.0 or later
- Xcode 14.0 or later
- Swift 5.7 or later

## Getting Started

### Prerequisites

1. Install [Xcode](https://developer.apple.com/xcode/) from the App Store
2. Ensure you have an Apple Developer account (for device testing)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/20Fit.git
cd 20Fit
```

2. Open the project in Xcode:
```bash
open 20Fit.xcodeproj
```

3. Build and run the project:
   - Select your target device or simulator
   - Press `Cmd + R` or click the Run button

## Usage

### First Launch

1. **Onboarding**: Complete the onboarding flow to set up your profile
   - Enter your name
   - Select your fitness goal
   - Choose available equipment
   - Set preferred workout duration
   - Set your weekly workout goal

2. **Dashboard**: View your recommended workout and quick stats

3. **Start Working Out**: 
   - Tap "Quick Start" for your recommended workout
   - Or manually select a workout from the Workout tab

### Main Features

- **Dashboard Tab**: View recommendations, stats, and quick actions
- **Calendar Tab**: See your workout history and track your progress
- **Workout Tab**: Browse and manually select workouts
- **Profile Tab**: Manage your profile and preferences

## Data Models

### Exercise
- Exercise name, category, and muscle group
- Equipment requirements
- Duration or rep-based tracking
- Exercise descriptions and media

### Workout Template
- Template name and goal alignment
- Duration and focus area (Upper, Lower, Full, Mixed)
- Exercise composition

### User Profile
- Personal information and fitness goals
- Equipment availability
- Workout preferences (duration, frequency)

## Architecture

The app follows the **MVVM (Model-View-ViewModel)** architecture pattern:

- **Models**: Data structures and business logic
- **Views**: SwiftUI views for UI presentation
- **ViewModels**: State management and business logic coordination
- **Services**: Reusable services for data persistence and business logic

## Customization

### Color Theme

The app uses a custom color scheme defined in `Color+Theme.swift`:
- `tfPrimary`: Primary brand color
- `tfAccent`: Accent color for highlights
- `tfBackground`: Background color
- `tfCard`: Card background color

### Workout Templates

Workout templates are stored in `templates.json` and can be customized to add new workout routines.

### Exercises

Exercise database is stored in `exercises.json` and can be extended with new exercises.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

Created by Yosef Adiputra

## Acknowledgments

- Built with SwiftUI
- Designed for iOS with modern UI/UX principles
