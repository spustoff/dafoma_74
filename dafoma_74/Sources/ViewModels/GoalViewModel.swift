//
//  GoalViewModel.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation

class GoalViewModel: ObservableObject {
    @Published var goals: [Goal] = []
    private let coreDataService = CoreDataService.shared
    
    init() {
        fetchGoals()
    }
    
    func fetchGoals() {
        goals = coreDataService.fetchGoals()
    }
    
    func addGoal(title: String, description: String, category: String, priority: String, deadline: Date?) {
        _ = coreDataService.createGoal(title: title, description: description, category: category, priority: priority, deadline: deadline)
        fetchGoals()
    }
    
    func updateGoalProgress(_ goal: Goal, progress: Double) {
        coreDataService.updateGoalProgress(goal, progress: progress)
        fetchGoals()
    }
    
    func deleteGoal(_ goal: Goal) {
        coreDataService.context.delete(goal)
        coreDataService.save()
        fetchGoals()
    }
    
    func getActiveGoals() -> [Goal] {
        return goals.filter { !$0.isCompleted }
    }
    
    func getCompletedGoals() -> [Goal] {
        return goals.filter { $0.isCompleted }
    }
    
    func getGoalsByPriority(_ priority: String) -> [Goal] {
        return goals.filter { $0.priority == priority && !$0.isCompleted }
    }
}
