//
//  MindfulnessViewModel.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation

struct MindfulnessExercise: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let duration: Int // in minutes
    let type: String
    let instructions: [String]
}

class MindfulnessViewModel: ObservableObject {
    @Published var sessions: [MindfulnessSession] = []
    @Published var isSessionActive = false
    @Published var currentSessionTime = 0
    @Published var selectedExercise: MindfulnessExercise?
    
    private let coreDataService = CoreDataService.shared
    private var sessionTimer: Timer?
    
    let exercises: [MindfulnessExercise] = [
        MindfulnessExercise(
            title: "Deep Breathing",
            description: "Focus on your breath to calm your mind and reduce stress",
            duration: 5,
            type: "Breathing",
            instructions: [
                "Find a comfortable seated position",
                "Close your eyes gently",
                "Breathe in slowly through your nose for 4 counts",
                "Hold your breath for 4 counts",
                "Exhale slowly through your mouth for 6 counts",
                "Repeat this cycle throughout the session"
            ]
        ),
        MindfulnessExercise(
            title: "Body Scan",
            description: "Progressive relaxation technique to release tension",
            duration: 10,
            type: "Relaxation",
            instructions: [
                "Lie down comfortably on your back",
                "Close your eyes and take three deep breaths",
                "Start by focusing on your toes",
                "Gradually move your attention up through each part of your body",
                "Notice any tension and consciously relax each area",
                "End by taking three more deep breaths"
            ]
        ),
        MindfulnessExercise(
            title: "Loving Kindness",
            description: "Cultivate compassion and positive emotions",
            duration: 8,
            type: "Compassion",
            instructions: [
                "Sit comfortably with your eyes closed",
                "Begin by sending loving thoughts to yourself",
                "Extend these feelings to someone you love",
                "Include someone neutral in your life",
                "Send kindness to someone you have difficulty with",
                "Finally, extend loving kindness to all beings"
            ]
        ),
        MindfulnessExercise(
            title: "Mindful Walking",
            description: "Bring awareness to the simple act of walking",
            duration: 15,
            type: "Movement",
            instructions: [
                "Find a quiet path or space to walk slowly",
                "Begin walking at a slower pace than usual",
                "Focus on the sensation of your feet touching the ground",
                "Notice the movement of your legs and the rhythm of your steps",
                "If your mind wanders, gently return attention to walking",
                "End by standing still and taking three conscious breaths"
            ]
        )
    ]
    
    init() {
        fetchSessions()
    }
    
    func fetchSessions() {
        sessions = coreDataService.fetchMindfulnessSessions()
    }
    
    func startSession(exercise: MindfulnessExercise) {
        selectedExercise = exercise
        isSessionActive = true
        currentSessionTime = 0
        
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.currentSessionTime += 1
            
            if self.currentSessionTime >= exercise.duration * 60 {
                self.completeSession()
            }
        }
    }
    
    func pauseSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        isSessionActive = false
    }
    
    func resumeSession() {
        guard selectedExercise != nil else { return }
        isSessionActive = true
        
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.currentSessionTime += 1
            
            if let exercise = self.selectedExercise, self.currentSessionTime >= exercise.duration * 60 {
                self.completeSession()
            }
        }
    }
    
    func completeSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        
        if let exercise = selectedExercise {
            _ = coreDataService.createMindfulnessSession(
                title: exercise.title,
                type: exercise.type,
                duration: currentSessionTime / 60
            )
        }
        
        isSessionActive = false
        currentSessionTime = 0
        selectedExercise = nil
        fetchSessions()
    }
    
    func stopSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        isSessionActive = false
        currentSessionTime = 0
        selectedExercise = nil
    }
    
    func getTotalSessionsThisWeek() -> Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        
        return sessions.filter { session in
            guard let date = session.sessionDate else { return false }
            return date >= startOfWeek
        }.count
    }
    
    func getTotalMinutesThisWeek() -> Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        
        return sessions.filter { session in
            guard let date = session.sessionDate else { return false }
            return date >= startOfWeek
        }.reduce(0) { total, session in
            total + Int(session.duration)
        }
    }
    
    func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}
