//
//  SettingsView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @State private var dailyReminderTime = Date()
    @AppStorage("weeklyGoalReview") private var weeklyGoalReview = true
    @AppStorage("mindfulnessReminders") private var mindfulnessReminders = true
    
    @State private var showingDeleteConfirmation = false
    @State private var showingAbout = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Profile section
                        profileSection
                        
                        // Notifications section
                        notificationsSection
                        
                        // App preferences
                        preferencesSection
                        
                        // Account management
                        accountSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
        .alert("Delete Account", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteAccount()
            }
        } message: {
            Text("This action cannot be undone. All your data will be permanently deleted.")
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
    }
    
    private var profileSection: some View {
        GlassmorphismCard {
            VStack(spacing: 20) {
                // Profile picture placeholder
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color("AppAccent"))
                
                VStack(spacing: 5) {
                    Text("Daily Thriver")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("Keep thriving every day!")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
//                
//                Button("Edit Profile") {
//                    // Edit profile action
//                }
//                .foregroundColor(Color("AppAccent"))
//                .padding(.horizontal, 20)
//                .padding(.vertical, 8)
//                .background(
//                    RoundedRectangle(cornerRadius: 15)
//                        .stroke(Color("AppAccent"), lineWidth: 1)
//                )
            }
        }
    }
    
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Notifications")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassmorphismCard {
                VStack(spacing: 20) {
                    SettingsRow(
                        icon: "bell.fill",
                        title: "Enable Notifications",
                        subtitle: "Get reminders and updates"
                    ) {
                        Toggle("", isOn: $notificationsEnabled)
                            .toggleStyle(SwitchToggleStyle(tint: Color("AppAccent")))
                    }
                    
                    if notificationsEnabled {
                        Divider()
                            .background(.white.opacity(0.2))
                        
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Daily Reminder")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                            
                            DatePicker("Time", selection: $dailyReminderTime, displayedComponents: .hourAndMinute)
                                .foregroundColor(.white)
                                .colorScheme(.dark)
                        }
                        
                        Divider()
                            .background(.white.opacity(0.2))
                        
                        SettingsRow(
                            icon: "calendar",
                            title: "Weekly Goal Review",
                            subtitle: "Review your goals every Sunday"
                        ) {
                            Toggle("", isOn: $weeklyGoalReview)
                                .toggleStyle(SwitchToggleStyle(tint: Color("AppAccent")))
                        }
                        
                        SettingsRow(
                            icon: "leaf.fill",
                            title: "Mindfulness Reminders",
                            subtitle: "Gentle reminders to practice mindfulness"
                        ) {
                            Toggle("", isOn: $mindfulnessReminders)
                                .toggleStyle(SwitchToggleStyle(tint: Color("AppAccent")))
                        }
                    }
                }
            }
        }
    }
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Preferences")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassmorphismCard {
                VStack(spacing: 15) {
                    SettingsButton(
                        icon: "paintbrush.fill",
                        title: "App Theme",
                        subtitle: "Customize your experience",
                        showArrow: true
                    ) {
                        // Theme selection
                    }
                    
                    SettingsButton(
                        icon: "chart.bar.fill",
                        title: "Data & Analytics",
                        subtitle: "View your progress statistics",
                        showArrow: true
                    ) {
                        // Analytics view
                    }
                    
                    SettingsButton(
                        icon: "square.and.arrow.up",
                        title: "Export Data",
                        subtitle: "Download your data",
                        showArrow: true
                    ) {
                        // Export data
                    }
                }
            }
        }
    }
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("About")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassmorphismCard {
                VStack(spacing: 15) {
                    SettingsButton(
                        icon: "info.circle.fill",
                        title: "About Daily Thrive",
                        subtitle: "Version 1.0",
                        showArrow: true
                    ) {
                        showingAbout = true
                    }
                    
                    SettingsButton(
                        icon: "questionmark.circle.fill",
                        title: "Help & Support",
                        subtitle: "Get help and contact us",
                        showArrow: true
                    ) {
                        // Help & support
                    }
                    
                    SettingsButton(
                        icon: "doc.text.fill",
                        title: "Privacy Policy",
                        subtitle: "How we protect your data",
                        showArrow: true
                    ) {
                        // Privacy policy
                    }
                    
                    SettingsButton(
                        icon: "star.fill",
                        title: "Rate the App",
                        subtitle: "Share your feedback",
                        showArrow: true
                    ) {
                        // Rate app
                    }
                }
            }
        }
    }
    
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Account")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassmorphismCard {
                VStack(spacing: 15) {
                    SettingsButton(
                        icon: "icloud.fill",
                        title: "Backup & Sync",
                        subtitle: "Keep your data safe",
                        showArrow: true
                    ) {
                        // Backup & sync
                    }
                    
                    SettingsButton(
                        icon: "trash.fill",
                        title: "Delete Account",
                        subtitle: "Permanently delete your account and data",
                        showArrow: false,
                        isDestructive: true
                    ) {
                        showingDeleteConfirmation = true
                    }
                }
            }
        }
    }
    
    private func deleteAccount() {
        // Clear all data
        let coreDataService = CoreDataService.shared
        
        // Delete all habits
        let habits = coreDataService.fetchHabits()
        for habit in habits {
            coreDataService.context.delete(habit)
        }
        
        // Delete all goals
        let goalViewModel = GoalViewModel()
        let goals = goalViewModel.goals
        for goal in goals {
            coreDataService.context.delete(goal)
        }
        
        // Delete all mindfulness sessions
        let mindfulnessViewModel = MindfulnessViewModel()
        let sessions = mindfulnessViewModel.sessions
        for session in sessions {
            coreDataService.context.delete(session)
        }
        
        coreDataService.save()
        
        // Reset user defaults
        UserDefaults.standard.removeObject(forKey: "isOnboardingCompleted")
        UserDefaults.standard.removeObject(forKey: "notificationsEnabled")
        UserDefaults.standard.removeObject(forKey: "dailyReminderTime")
        UserDefaults.standard.removeObject(forKey: "weeklyGoalReview")
        UserDefaults.standard.removeObject(forKey: "mindfulnessReminders")
    }
}

struct SettingsRow<Content: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    let content: Content
    
    init(icon: String, title: String, subtitle: String, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color("AppAccent"))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            content
        }
    }
}

struct SettingsButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let showArrow: Bool
    let isDestructive: Bool
    let action: () -> Void
    
    init(icon: String, title: String, subtitle: String, showArrow: Bool = true, isDestructive: Bool = false, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.showArrow = showArrow
        self.isDestructive = isDestructive
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(isDestructive ? .red : Color("AppAccent"))
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(isDestructive ? .red : .white)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                if showArrow {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // App icon and name
                        VStack(spacing: 20) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 80))
                                .foregroundColor(Color("AppAccent"))
                            
                            Text("Daily Thrive")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text("Version 1.0")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        // Description
                        GlassmorphismCard {
                            VStack(alignment: .leading, spacing: 15) {
                                Text("About Daily Thrive")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("Daily Thrive is a lifestyle app designed to enhance daily productivity and self-improvement through innovative features and a stunning glassmorphism design. The app offers unique tools to help users find balance in their everyday life by focusing on habits, mindfulness, and goal tracking.")
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.9))
                                    .lineSpacing(4)
                            }
                        }
                        
                        // Features
                        GlassmorphismCard {
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Features")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                VStack(alignment: .leading, spacing: 10) {
                                    FeatureRow(icon: "checkmark.circle.fill", title: "Habit Tracker", description: "Build and maintain positive habits")
                                    FeatureRow(icon: "leaf.fill", title: "Mindfulness", description: "Guided exercises for mental well-being")
                                    FeatureRow(icon: "target", title: "Goal Setting", description: "Set and achieve personal goals")
                                    FeatureRow(icon: "sun.max.fill", title: "Daily Inspiration", description: "Motivational quotes and insights")
                                }
                            }
                        }
                        
                        // Credits
                        GlassmorphismCard {
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Credits")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("Developed with ❤️ using SwiftUI and CoreData. Following Apple's Human Interface Guidelines for the best user experience.")
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.9))
                                    .lineSpacing(4)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color("AppAccent"))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

#Preview {
    SettingsView()
}
