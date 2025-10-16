//
//  GoalsView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct GoalsView: View {
    @StateObject private var viewModel = GoalViewModel()
    @State private var showingAddGoal = false
    @State private var selectedFilter: GoalFilter = .all
    
    enum GoalFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case completed = "Completed"
        case highPriority = "High Priority"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Filter tabs
                    filterTabs
                    
                    // Goals list
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(filteredGoals, id: \.objectID) { goal in
                                GoalCard(goal: goal, viewModel: viewModel)
                            }
                            
                            if filteredGoals.isEmpty {
                                emptyStateView
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddGoal) {
                AddGoalView(viewModel: viewModel)
            }
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("Goals")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: {
                showingAddGoal = true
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
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 15) {
                ForEach(GoalFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        selectedFilter = filter
                    }) {
                        Text(filter.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(selectedFilter == filter ? Color("AppBackground") : .white.opacity(0.7))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedFilter == filter ? Color("AppAccent") : .clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.white.opacity(0.3), lineWidth: selectedFilter == filter ? 0 : 1)
                                    )
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 15)
    }
    
    private var filteredGoals: [Goal] {
        switch selectedFilter {
        case .all:
            return viewModel.goals
        case .active:
            return viewModel.getActiveGoals()
        case .completed:
            return viewModel.getCompletedGoals()
        case .highPriority:
            return viewModel.getGoalsByPriority("High")
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "target")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            Text("No Goals Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Set your first goal and start your journey towards success!")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Add Your First Goal") {
                showingAddGoal = true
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

struct GoalCard: View {
    let goal: Goal
    let viewModel: GoalViewModel
    @State private var showingDetails = false
    
    var body: some View {
        GlassmorphismCard {
            VStack(spacing: 15) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.title ?? "Goal")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        if let category = goal.category, !category.isEmpty {
                            Text(category)
                                .font(.caption)
                                .foregroundColor(Color("AppAccent"))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color("AppAccent").opacity(0.2))
                                )
                        }
                    }
                    
                    Spacer()
                    
                    // Priority indicator
                    if let priority = goal.priority {
                        Image(systemName: "flag.fill")
                            .foregroundColor(priorityColor(priority))
                            .font(.caption)
                    }
                }
                
                // Description
                if let description = goal.goalDescription, !description.isEmpty {
                    Text(description)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(2)
                }
                
                // Progress bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Progress")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        Text("\(Int(goal.progress * 100))%")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    
                    ProgressView(value: goal.progress)
                        .progressViewStyle(LinearProgressViewStyle(tint: Color("AppAccent")))
                        .scaleEffect(y: 2)
                }
                
                // Deadline
                if let deadline = goal.deadline {
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.white.opacity(0.6))
                            .font(.caption)
                        
                        Text("Due \(deadline, style: .date)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                        
                        if goal.isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
        .onTapGesture {
            showingDetails = true
        }
        .sheet(isPresented: $showingDetails) {
            GoalDetailView(goal: goal, viewModel: viewModel)
        }
    }
    
    private func priorityColor(_ priority: String) -> Color {
        switch priority.lowercased() {
        case "high":
            return .red
        case "medium":
            return .orange
        case "low":
            return .green
        default:
            return .gray
        }
    }
}

struct AddGoalView: View {
    @ObservedObject var viewModel: GoalViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title = ""
    @State private var description = ""
    @State private var category = ""
    @State private var priority = "Medium"
    @State private var hasDeadline = false
    @State private var deadline = Date()
    
    private let priorities = ["Low", "Medium", "High"]
    private let categories = ["Personal", "Career", "Health", "Education", "Finance", "Relationships"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Title input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Goal Title")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            TextField("Enter goal title", text: $title)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        // Description input
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Description")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            TextField("Describe your goal", text: $description)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .lineLimit(6)
                        }
                        
                        // Category selection
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Category")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 10) {
                                ForEach(categories, id: \.self) { cat in
                                    Button(action: {
                                        category = cat
                                    }) {
                                        Text(cat)
                                            .font(.subheadline)
                                            .foregroundColor(category == cat ? Color("AppBackground") : .white.opacity(0.8))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                RoundedRectangle(cornerRadius: 15)
                                                    .fill(category == cat ? Color("AppAccent") : .clear)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 15)
                                                            .stroke(.white.opacity(0.3), lineWidth: 1)
                                                    )
                                            )
                                    }
                                }
                            }
                        }
                        
                        // Priority selection
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Priority")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            HStack(spacing: 15) {
                                ForEach(priorities, id: \.self) { pri in
                                    Button(action: {
                                        priority = pri
                                    }) {
                                        HStack {
                                            Image(systemName: "flag.fill")
                                                .foregroundColor(priorityColor(pri))
                                            
                                            Text(pri)
                                                .foregroundColor(priority == pri ? Color("AppBackground") : .white.opacity(0.8))
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 20)
                                                .fill(priority == pri ? Color("AppAccent") : .clear)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .stroke(.white.opacity(0.3), lineWidth: 1)
                                                )
                                        )
                                    }
                                }
                            }
                        }
                        
                        // Deadline toggle and picker
                        VStack(alignment: .leading, spacing: 15) {
                            Toggle("Set Deadline", isOn: $hasDeadline)
                                .foregroundColor(.white)
                                .toggleStyle(SwitchToggleStyle(tint: Color("AppAccent")))
                            
                            if hasDeadline {
                                DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                                    .foregroundColor(.white)
                                    .colorScheme(.dark)
                            }
                        }
                        
                        Spacer(minLength: 30)
                        
                        // Create button
                        Button("Create Goal") {
                            viewModel.addGoal(
                                title: title,
                                description: description,
                                category: category,
                                priority: priority,
                                deadline: hasDeadline ? deadline : nil
                            )
                            presentationMode.wrappedValue.dismiss()
                        }
                        .disabled(title.isEmpty)
                        .foregroundColor(title.isEmpty ? .gray : Color("AppBackground"))
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(title.isEmpty ? .gray.opacity(0.3) : Color("AppAccent"))
                        )
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white)
            )
        }
    }
    
    private func priorityColor(_ priority: String) -> Color {
        switch priority.lowercased() {
        case "high":
            return .red
        case "medium":
            return .orange
        case "low":
            return .green
        default:
            return .gray
        }
    }
}

struct GoalDetailView: View {
    let goal: Goal
    let viewModel: GoalViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var newProgress: Double
    @State private var showingProgressSlider = false
    
    init(goal: Goal, viewModel: GoalViewModel) {
        self.goal = goal
        self.viewModel = viewModel
        self._newProgress = State(initialValue: goal.progress)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Goal info
                        VStack(spacing: 15) {
                            Image(systemName: "target")
                                .font(.system(size: 60))
                                .foregroundColor(Color("AppAccent"))
                            
                            Text(goal.title ?? "Goal")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                            
                            if let description = goal.goalDescription, !description.isEmpty {
                                Text(description)
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.8))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 20)
                            }
                        }
                        
                        // Progress section
                        GlassmorphismCard {
                            VStack(spacing: 20) {
                                HStack {
                                    Text("Progress")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Text("\(Int(goal.progress * 100))%")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(Color("AppAccent"))
                                }
                                
                                ProgressView(value: goal.progress)
                                    .progressViewStyle(LinearProgressViewStyle(tint: Color("AppAccent")))
                                    .scaleEffect(y: 3)
                                
                                Button(showingProgressSlider ? "Save Progress" : "Update Progress") {
                                    if showingProgressSlider {
                                        viewModel.updateGoalProgress(goal, progress: newProgress)
                                        showingProgressSlider = false
                                    } else {
                                        showingProgressSlider = true
                                    }
                                }
                                .foregroundColor(Color("AppAccent"))
                                
                                if showingProgressSlider {
                                    VStack(spacing: 10) {
                                        Slider(value: $newProgress, in: 0...1)
                                            .accentColor(Color("AppAccent"))
                                        
                                        Text("\(Int(newProgress * 100))%")
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                }
                            }
                        }
                        
                        // Goal details
                        GlassmorphismCard {
                            VStack(spacing: 15) {
                                Text("Details")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                if let category = goal.category, !category.isEmpty {
                                    DetailRow(title: "Category", value: category)
                                }
                                
                                if let priority = goal.priority {
                                    DetailRow(title: "Priority", value: priority)
                                }
                                
                                if let deadline = goal.deadline {
                                    DetailRow(title: "Deadline", value: DateFormatter.mediumDate.string(from: deadline))
                                }
                                
                                if let createdDate = goal.createdDate {
                                    DetailRow(title: "Created", value: DateFormatter.mediumDate.string(from: createdDate))
                                }
                            }
                        }
                        
                        // Delete button
                        Button("Delete Goal") {
                            viewModel.deleteGoal(goal)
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
            }
            .navigationTitle("Goal Details")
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

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.white)
        }
    }
}

extension DateFormatter {
    static let mediumDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()
}

#Preview {
    GoalsView()
}
