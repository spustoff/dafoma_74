//
//  MindfulnessView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct MindfulnessView: View {
    @StateObject private var viewModel = MindfulnessViewModel()
    @State private var selectedExercise: MindfulnessExercise?
    @State private var showingSessionView = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Content
                    ScrollView {
                        VStack(spacing: 25) {
                            // Weekly stats
                            weeklyStatsView
                            
                            // Exercises
                            exercisesSection
                            
                            // Recent sessions
                            recentSessionsSection
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedExercise) { exercise in
                MindfulnessSessionView(exercise: exercise, viewModel: viewModel)
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 15) {
            HStack {
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "leaf.fill")
                    .font(.title2)
                    .foregroundColor(Color("AppAccent"))
            }
            
            Text("Find peace in the present moment")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var weeklyStatsView: some View {
        GlassmorphismCard {
            VStack(spacing: 15) {
                Text("This Week")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack(spacing: 30) {
                    VStack {
                        Text("\(viewModel.getTotalSessionsThisWeek())")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(Color("AppAccent"))
                        
                        Text("Sessions")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    VStack {
                        Text("\(viewModel.getTotalMinutesThisWeek())")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Minutes")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    private var exercisesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Exercises")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                ForEach(viewModel.exercises) { exercise in
                    ExerciseCard(exercise: exercise) {
                        selectedExercise = exercise
                    }
                }
            }
        }
    }
    
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recent Sessions")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            if viewModel.sessions.isEmpty {
                GlassmorphismCard {
                    VStack(spacing: 15) {
                        Image(systemName: "leaf.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.3))
                        
                        Text("No sessions yet")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("Start your first mindfulness session above!")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 20)
                }
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(Array(viewModel.sessions.prefix(5)), id: \.objectID) { session in
                        SessionRow(session: session)
                    }
                }
            }
        }
    }
}

struct ExerciseCard: View {
    let exercise: MindfulnessExercise
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            GlassmorphismCard {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: iconForType(exercise.type))
                            .font(.title2)
                            .foregroundColor(colorForType(exercise.type))
                        
                        Spacer()
                        
                        Text("\(exercise.duration) min")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.white.opacity(0.1))
                            )
                    }
                    
                    Text(exercise.title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    
                    Text(exercise.description)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func iconForType(_ type: String) -> String {
        switch type {
        case "Breathing":
            return "wind"
        case "Relaxation":
            return "bed.double.fill"
        case "Compassion":
            return "heart.fill"
        case "Movement":
            return "figure.walk"
        default:
            return "leaf.fill"
        }
    }
    
    private func colorForType(_ type: String) -> Color {
        switch type {
        case "Breathing":
            return .blue
        case "Relaxation":
            return .purple
        case "Compassion":
            return .pink
        case "Movement":
            return .green
        default:
            return Color("AppAccent")
        }
    }
}

struct SessionRow: View {
    let session: MindfulnessSession
    
    var body: some View {
        GlassmorphismCard {
            HStack(spacing: 12) {
                Image(systemName: "leaf.fill")
                    .font(.title3)
                    .foregroundColor(Color("AppAccent"))
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.title ?? "Mindfulness Session")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                    
                    Text("\(session.duration) minutes • \(timeAgoString(from: session.sessionDate))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
            }
        }
    }
    
    private func timeAgoString(from date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct MindfulnessSessionView: View {
    let exercise: MindfulnessExercise
    @ObservedObject var viewModel: MindfulnessViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingInstructions = true
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                if showingInstructions {
                    instructionsView
                } else {
                    sessionView
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private var instructionsView: some View {
        VStack(spacing: 30) {
            // Header
            VStack(spacing: 15) {
                Image(systemName: iconForType(exercise.type))
                    .font(.system(size: 60))
                    .foregroundColor(colorForType(exercise.type))
                
                Text(exercise.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(exercise.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            // Instructions
            GlassmorphismCard {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Instructions")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { index, instruction in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(Color("AppAccent"))
                                .frame(width: 20, height: 20)
                                .background(
                                    Circle()
                                        .fill(.white.opacity(0.1))
                                )
                            
                            Text(instruction)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            
            Spacer()
            
            // Start button
            VStack(spacing: 15) {
                Button("Start Session") {
                    showingInstructions = false
                    viewModel.startSession(exercise: exercise)
                }
                .foregroundColor(Color("AppBackground"))
                .font(.headline)
                .padding(.horizontal, 40)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color("AppAccent"))
                )
                
                Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 40)
    }
    
    private var sessionView: some View {
        VStack(spacing: 50) {
            Spacer()
            
            // Timer display
            VStack(spacing: 20) {
                Text(exercise.title)
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
                
                Text(viewModel.formatTime(viewModel.currentSessionTime))
                    .font(.system(size: 60, weight: .thin, design: .monospaced))
                    .foregroundColor(.white)
                
                Text("of \(exercise.duration) minutes")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            // Progress circle
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.2), lineWidth: 8)
                    .frame(width: 200, height: 200)
                
                Circle()
                    .trim(from: 0, to: CGFloat(viewModel.currentSessionTime) / CGFloat(exercise.duration * 60))
                    .stroke(Color("AppAccent"), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: viewModel.currentSessionTime)
            }
            
            Spacer()
            
            // Controls
            HStack(spacing: 40) {
                Button(action: {
                    viewModel.stopSession()
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "stop.fill")
                        .font(.title)
                        .foregroundColor(.red)
                        .frame(width: 60, height: 60)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                        )
                }
                
                Button(action: {
                    if viewModel.isSessionActive {
                        viewModel.pauseSession()
                    } else {
                        viewModel.resumeSession()
                    }
                }) {
                    Image(systemName: viewModel.isSessionActive ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(
                            Circle()
                                .fill(Color("AppAccent"))
                        )
                }
            }
        }
        .padding(.horizontal, 20)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            viewModel.pauseSession()
        }
    }
    
    private func iconForType(_ type: String) -> String {
        switch type {
        case "Breathing":
            return "wind"
        case "Relaxation":
            return "bed.double.fill"
        case "Compassion":
            return "heart.fill"
        case "Movement":
            return "figure.walk"
        default:
            return "leaf.fill"
        }
    }
    
    private func colorForType(_ type: String) -> Color {
        switch type {
        case "Breathing":
            return .blue
        case "Relaxation":
            return .purple
        case "Compassion":
            return .pink
        case "Movement":
            return .green
        default:
            return Color("AppAccent")
        }
    }
}

#Preview {
    MindfulnessView()
}
