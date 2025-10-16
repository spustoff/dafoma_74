//
//  MainTabView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("Dashboard")
                }
                .tag(0)
            
            HabitTrackerView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "checkmark.circle.fill" : "checkmark.circle")
                    Text("Habits")
                }
                .tag(1)
            
            MindfulnessView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "leaf.fill" : "leaf")
                    Text("Mindfulness")
                }
                .tag(2)
            
            GoalsView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "target" : "target")
                    Text("Goals")
                }
                .tag(3)
            
            InspirationView()
                .tabItem {
                    Image(systemName: selectedTab == 4 ? "sun.max.fill" : "sun.max")
                    Text("Inspiration")
                }
                .tag(4)
            
            SettingsView()
                .tabItem {
                    Image(systemName: selectedTab == 5 ? "gearshape.fill" : "gearshape")
                    Text("Settings")
                }
                .tag(5)
        }
        .accentColor(Color("AppAccent"))
        .preferredColorScheme(.dark)
        .onAppear {
            // Customize tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.backgroundColor = UIColor(Color("AppBackground").opacity(0.8))
            
            // Normal state
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.6)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.white.withAlphaComponent(0.6)
            ]
            
            // Selected state
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color("AppAccent"))
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color("AppAccent"))
            ]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    MainTabView()
}
