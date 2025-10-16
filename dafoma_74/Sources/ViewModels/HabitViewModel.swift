//
//  HabitViewModel.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation
import CoreData

class HabitViewModel: ObservableObject {
    @Published var habits: [Habit] = []
    let coreDataService = CoreDataService.shared
    
    init() {
        fetchHabits()
    }
    
    func fetchHabits() {
        habits = coreDataService.fetchHabits()
    }
    
    func addHabit(name: String, icon: String, color: String) {
        _ = coreDataService.createHabit(name: name, icon: icon, color: color)
        fetchHabits()
    }
    
    func toggleHabitCompletion(_ habit: Habit) {
        if coreDataService.isHabitCompletedToday(habit) {
            // Remove today's completion
            if let completions = habit.completions?.allObjects as? [HabitCompletion],
               let todayCompletion = completions.first(where: { completion in
                   guard let date = completion.completedDate else { return false }
                   return Calendar.current.isDate(date, inSameDayAs: Date())
               }) {
                coreDataService.context.delete(todayCompletion)
                habit.streak = max(0, habit.streak - 1)
                coreDataService.save()
            }
        } else {
            coreDataService.completeHabit(habit)
        }
        fetchHabits()
    }
    
    func deleteHabit(_ habit: Habit) {
        coreDataService.context.delete(habit)
        coreDataService.save()
        fetchHabits()
    }
    
    func getCompletedHabitsToday() -> Int {
        return habits.filter { coreDataService.isHabitCompletedToday($0) }.count
    }
    
    func getTotalActiveHabits() -> Int {
        return habits.filter { $0.isActive }.count
    }
}
