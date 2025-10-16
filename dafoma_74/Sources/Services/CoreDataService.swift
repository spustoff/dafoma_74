//
//  CoreDataService.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import CoreData
import Foundation

class CoreDataService: ObservableObject {
    static let shared = CoreDataService()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "DataModel")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data error: \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func save() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Save error: \(error)")
            }
        }
    }
    
    // MARK: - Habit Methods
    func createHabit(name: String, icon: String, color: String) -> Habit {
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.name = name
        habit.icon = icon
        habit.color = color
        habit.createdDate = Date()
        habit.isActive = true
        habit.streak = 0
        save()
        return habit
    }
    
    func fetchHabits() -> [Habit] {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Habit.createdDate, ascending: true)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch habits error: \(error)")
            return []
        }
    }
    
    func completeHabit(_ habit: Habit) {
        let completion = HabitCompletion(context: context)
        completion.id = UUID()
        completion.completedDate = Date()
        completion.habit = habit
        
        // Update streak
        if let lastCompletion = habit.completions?.allObjects.last as? HabitCompletion,
           let lastDate = lastCompletion.completedDate,
           Calendar.current.isDate(lastDate, inSameDayAs: Date().addingTimeInterval(-86400)) {
            habit.streak += 1
        } else if !isHabitCompletedToday(habit) {
            habit.streak = 1
        }
        
        save()
    }
    
    func isHabitCompletedToday(_ habit: Habit) -> Bool {
        guard let completions = habit.completions?.allObjects as? [HabitCompletion] else { return false }
        return completions.contains { completion in
            guard let date = completion.completedDate else { return false }
            return Calendar.current.isDate(date, inSameDayAs: Date())
        }
    }
    
    // MARK: - Goal Methods
    func createGoal(title: String, description: String, category: String, priority: String, deadline: Date?) -> Goal {
        let goal = Goal(context: context)
        goal.id = UUID()
        goal.title = title
        goal.goalDescription = description
        goal.category = category
        goal.priority = priority
        goal.deadline = deadline
        goal.createdDate = Date()
        goal.isCompleted = false
        goal.progress = 0.0
        save()
        return goal
    }
    
    func fetchGoals() -> [Goal] {
        let request: NSFetchRequest<Goal> = Goal.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Goal.createdDate, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch goals error: \(error)")
            return []
        }
    }
    
    func updateGoalProgress(_ goal: Goal, progress: Double) {
        goal.progress = min(max(progress, 0.0), 1.0)
        if goal.progress >= 1.0 {
            goal.isCompleted = true
        }
        save()
    }
    
    // MARK: - Mindfulness Methods
    func createMindfulnessSession(title: String, type: String, duration: Int) -> MindfulnessSession {
        let session = MindfulnessSession(context: context)
        session.id = UUID()
        session.title = title
        session.sessionType = type
        session.duration = Int32(duration)
        session.sessionDate = Date()
        save()
        return session
    }
    
    func fetchMindfulnessSessions() -> [MindfulnessSession] {
        let request: NSFetchRequest<MindfulnessSession> = MindfulnessSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MindfulnessSession.sessionDate, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch sessions error: \(error)")
            return []
        }
    }
}
