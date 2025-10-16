//
//  DashboardView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var habitViewModel = HabitViewModel()
    @StateObject private var goalViewModel = GoalViewModel()
    @StateObject private var mindfulnessViewModel = MindfulnessViewModel()
    @StateObject private var inspirationService = InspirationService.shared
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Header
                        headerView
                        
                        // Daily inspiration
                        inspirationCard
                        
                        // Stats overview
                        statsOverview
                        
                        // Quick actions
                        quickActions
                        
                        // Recent activity
                        recentActivity
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            habitViewModel.fetchHabits()
            goalViewModel.fetchGoals()
            mindfulnessViewModel.fetchSessions()
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(greetingText)
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.8))
                
                Text("Ready to thrive today?")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "person.circle.fill")
                    .font(.title)
                    .foregroundColor(Color("AppAccent"))
            }
        }
    }
    
    private var inspirationCard: some View {
        GlassmorphismCard {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Image(systemName: "quote.bubble.fill")
                        .foregroundColor(Color("AppAccent"))
                    
                    Text("Daily Inspiration")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                
                let inspiration = inspirationService.getDailyInspiration()
                
                Text("\"\(inspiration.quote)\"")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .font(.system(.body, design: .default).italic())
                    .lineSpacing(4)
                
                Text("— \(inspiration.author)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
    
    private var statsOverview: some View {
        HStack(spacing: 15) {
            // Habits completed today
            StatCard(
                title: "Habits Today",
                value: "\(habitViewModel.getCompletedHabitsToday())/\(habitViewModel.getTotalActiveHabits())",
                icon: "checkmark.circle.fill",
                color: .green
            )
            
            // Active goals
            StatCard(
                title: "Active Goals",
                value: "\(goalViewModel.getActiveGoals().count)",
                icon: "target",
                color: .blue
            )
            
            // Mindfulness this week
            StatCard(
                title: "Sessions",
                value: "\(mindfulnessViewModel.getTotalSessionsThisWeek())",
                icon: "leaf.fill",
                color: Color("AppAccent")
            )
        }
    }
    
    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Quick Actions")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                QuickActionCard(
                    title: "Add Habit",
                    icon: "plus.circle.fill",
                    color: .green
                ) {
                    // Add habit action
                }
                
                QuickActionCard(
                    title: "Start Meditation",
                    icon: "leaf.fill",
                    color: Color("AppAccent")
                ) {
                    // Start meditation action
                }
                
                QuickActionCard(
                    title: "New Goal",
                    icon: "target",
                    color: .blue
                ) {
                    // New goal action
                }
                
                QuickActionCard(
                    title: "View Progress",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .orange
                ) {
                    // View progress action
                }
            }
        }
    }
    
    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recent Activity")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassmorphismCard {
                VStack(spacing: 12) {
                    if let recentSession = mindfulnessViewModel.sessions.first {
                        ActivityRow(
                            icon: "leaf.fill",
                            title: "Completed \(recentSession.title ?? "Mindfulness")",
                            subtitle: timeAgoString(from: recentSession.sessionDate),
                            color: Color("AppAccent")
                        )
                    }
                    
                    if let recentGoal = goalViewModel.goals.first(where: { !$0.isCompleted }) {
                        ActivityRow(
                            icon: "target",
                            title: recentGoal.title ?? "Goal",
                            subtitle: "Progress: \(Int(recentGoal.progress * 100))%",
                            color: .blue
                        )
                    }
                    
                    if habitViewModel.getCompletedHabitsToday() > 0 {
                        ActivityRow(
                            icon: "checkmark.circle.fill",
                            title: "Completed \(habitViewModel.getCompletedHabitsToday()) habits today",
                            subtitle: "Keep up the great work!",
                            color: .green
                        )
                    }
                    
                    if mindfulnessViewModel.sessions.isEmpty && goalViewModel.goals.isEmpty && habitViewModel.habits.isEmpty {
                        Text("No recent activity")
                            .foregroundColor(.white.opacity(0.6))
                            .font(.body)
                            .padding(.vertical, 20)
                    }
                }
            }
        }
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good morning"
        case 12..<17:
            return "Good afternoon"
        case 17..<22:
            return "Good evening"
        default:
            return "Good night"
        }
    }
    
    private func timeAgoString(from date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct GlassmorphismCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            )
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        GlassmorphismCard {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
    }
}

struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            GlassmorphismCard {
                VStack(spacing: 10) {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                    
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ActivityRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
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
        }
    }
}

#Preview {
    DashboardView()
}
