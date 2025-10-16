//
//  HabitTrackerView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct HabitTrackerView: View {
    @StateObject private var viewModel = HabitViewModel()
    @State private var showingAddHabit = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Habits list
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(viewModel.habits, id: \.objectID) { habit in
                                HabitCard(habit: habit, viewModel: viewModel)
                            }
                            
                            if viewModel.habits.isEmpty {
                                emptyStateView
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView(viewModel: viewModel)
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 15) {
            HStack {
                Text("Habit Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {
                    showingAddHabit = true
                }) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(Color("AppAccent"))
                        .padding(10)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    Circle()
                                        .stroke(.white.opacity(0.2), lineWidth: 1)
                                )
                        )
                }
            }
            
            // Progress overview
            HStack(spacing: 20) {
                VStack {
                    Text("\(viewModel.getCompletedHabitsToday())")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Color("AppAccent"))
                    
                    Text("Completed Today")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Divider()
                    .background(.white.opacity(0.3))
                    .frame(height: 40)
                
                VStack {
                    Text("\(viewModel.getTotalActiveHabits())")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Active Habits")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            Text("No Habits Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Start building positive habits by adding your first one!")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Add Your First Habit") {
                showingAddHabit = true
            }
            .foregroundColor(Color("AppBackground"))
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("AppAccent"))
            )
        }
        .padding(.top, 60)
    }
}

struct HabitCard: View {
    let habit: Habit
    let viewModel: HabitViewModel
    @State private var showingDetails = false
    
    private var isCompletedToday: Bool {
        viewModel.coreDataService.isHabitCompletedToday(habit)
    }
    
    var body: some View {
        GlassmorphismCard {
            VStack(spacing: 15) {
                HStack {
                    // Habit icon and name
                    HStack(spacing: 12) {
                        Image(systemName: habit.icon ?? "circle.fill")
                            .font(.title2)
                            .foregroundColor(Color(habit.color ?? "AppAccent"))
                            .frame(width: 30)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(habit.name ?? "Habit")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text("\(habit.streak) day streak")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    
                    Spacer()
                    
                    // Completion button
                    Button(action: {
                        withAnimation(.spring()) {
                            viewModel.toggleHabitCompletion(habit)
                        }
                    }) {
                        Image(systemName: isCompletedToday ? "checkmark.circle.fill" : "circle")
                            .font(.title2)
                            .foregroundColor(isCompletedToday ? .green : .white.opacity(0.5))
                    }
                }
                
                // Weekly progress
                HStack(spacing: 4) {
                    ForEach(0..<7) { dayOffset in
                        let date = Calendar.current.date(byAdding: .day, value: dayOffset - 6, to: Date()) ?? Date()
                        let isCompleted = isHabitCompleted(on: date)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(isCompleted ? Color.green : Color.white.opacity(0.2))
                            .frame(height: 8)
                    }
                }
            }
        }
        .onTapGesture {
            showingDetails = true
        }
        .sheet(isPresented: $showingDetails) {
            HabitDetailView(habit: habit, viewModel: viewModel)
        }
    }
    
    private func isHabitCompleted(on date: Date) -> Bool {
        guard let completions = habit.completions?.allObjects as? [HabitCompletion] else { return false }
        return completions.contains { completion in
            guard let completionDate = completion.completedDate else { return false }
            return Calendar.current.isDate(completionDate, inSameDayAs: date)
        }
    }
}

struct AddHabitView: View {
    @ObservedObject var viewModel: HabitViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var habitName = ""
    @State private var selectedIcon = "circle.fill"
    @State private var selectedColor = "AppAccent"
    
    private let icons = ["circle.fill", "star.fill", "heart.fill", "leaf.fill", "flame.fill", "drop.fill", "book.fill", "dumbbell.fill", "bed.double.fill", "cup.and.saucer.fill"]
    private let colors = ["AppAccent", "red", "blue", "green", "orange", "purple", "pink", "yellow"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Habit name input
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Habit Name")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        TextField("Enter habit name", text: $habitName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    // Icon selection
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Choose Icon")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 15) {
                            ForEach(icons, id: \.self) { icon in
                                Button(action: {
                                    selectedIcon = icon
                                }) {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundColor(selectedIcon == icon ? Color("AppBackground") : .white)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            Circle()
                                                .fill(selectedIcon == icon ? Color("AppAccent") : .clear)
                                                .overlay(
                                                    Circle()
                                                        .stroke(.white.opacity(0.3), lineWidth: 1)
                                                )
                                        )
                                }
                            }
                        }
                    }
                    
                    // Color selection
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Choose Color")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 15) {
                            ForEach(colors, id: \.self) { color in
                                Button(action: {
                                    selectedColor = color
                                }) {
                                    Circle()
                                        .fill(Color(color))
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Circle()
                                                .stroke(.white, lineWidth: selectedColor == color ? 3 : 0)
                                        )
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Create button
                    Button("Create Habit") {
                        viewModel.addHabit(name: habitName, icon: selectedIcon, color: selectedColor)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(habitName.isEmpty)
                    .foregroundColor(habitName.isEmpty ? .gray : Color("AppBackground"))
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(habitName.isEmpty ? .gray.opacity(0.3) : Color("AppAccent"))
                    )
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
}

struct HabitDetailView: View {
    let habit: Habit
    let viewModel: HabitViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Habit info
                    VStack(spacing: 15) {
                        Image(systemName: habit.icon ?? "circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Color(habit.color ?? "AppAccent"))
                        
                        Text(habit.name ?? "Habit")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("\(habit.streak) day streak")
                            .font(.title2)
                            .foregroundColor(Color("AppAccent"))
                    }
                    
                    // Statistics
                    GlassmorphismCard {
                        VStack(spacing: 15) {
                            Text("Statistics")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            HStack {
                                VStack {
                                    Text("\(habit.completions?.count ?? 0)")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Total Completions")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                
                                Spacer()
                                
                                VStack {
                                    Text("\(habit.streak)")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Text("Current Streak")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Delete button
                    Button("Delete Habit") {
                        viewModel.deleteHabit(habit)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(.red, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Habit Details")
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

#Preview {
    HabitTrackerView()
}
