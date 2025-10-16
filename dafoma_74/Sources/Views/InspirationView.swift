//
//  InspirationView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct InspirationView: View {
    @StateObject private var inspirationService = InspirationService.shared
    @State private var selectedCategory: String = "All"
    @State private var currentInspiration: Inspiration
    @State private var showingAllQuotes = false
    
    init() {
        let service = InspirationService.shared
        _currentInspiration = State(initialValue: service.getDailyInspiration())
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    ScrollView {
                        VStack(spacing: 25) {
                            // Daily inspiration card
                            dailyInspirationCard
                            
                            // Categories
                            categoriesSection
                            
                            // Quick inspiration button
                            quickInspirationButton
                            
                            // All quotes button
                            allQuotesButton
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAllQuotes) {
                AllQuotesView()
            }
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("Daily Inspiration")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Fuel your journey with wisdom")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
            
            Image(systemName: "sun.max.fill")
                .font(.title2)
                .foregroundColor(Color("AppAccent"))
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var dailyInspirationCard: some View {
        GlassmorphismCard {
            VStack(spacing: 20) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(Color("AppAccent"))
                    
                    Text("Today's Inspiration")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            currentInspiration = inspirationService.getRandomInspiration()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(Color("AppAccent"))
                    }
                }
                
                VStack(spacing: 15) {
                    Text("\"\(currentInspiration.quote)\"")
                        .font(.title3)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .font(.system(.body, design: .default).italic())
                        .lineSpacing(4)
                    
                    Text("— \(currentInspiration.author)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    
                    // Category tag
                    HStack {
                        Spacer()
                        
                        Text(currentInspiration.category)
                            .font(.caption)
                            .foregroundColor(Color("AppAccent"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("AppAccent").opacity(0.2))
                            )
                    }
                }
            }
        }
    }
    
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Explore by Category")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            let categories = inspirationService.getAllCategories()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                ForEach(categories, id: \.self) { category in
                    CategoryCard(category: category) {
                        let categoryQuotes = inspirationService.getInspirationsByCategory(category)
                        if let randomQuote = categoryQuotes.randomElement() {
                            withAnimation(.spring()) {
                                currentInspiration = randomQuote
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var quickInspirationButton: some View {
        Button(action: {
            withAnimation(.spring()) {
                currentInspiration = inspirationService.getRandomInspiration()
            }
        }) {
            GlassmorphismCard {
                HStack {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundColor(Color("AppAccent"))
                    
                    Text("Get Random Inspiration")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var allQuotesButton: some View {
        Button(action: {
            showingAllQuotes = true
        }) {
            GlassmorphismCard {
                HStack {
                    Image(systemName: "list.bullet")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("Browse All Quotes")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CategoryCard: View {
    let category: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            GlassmorphismCard {
                VStack(spacing: 12) {
                    Image(systemName: iconForCategory(category))
                        .font(.title2)
                        .foregroundColor(colorForCategory(category))
                    
                    Text(category)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func iconForCategory(_ category: String) -> String {
        switch category.lowercased() {
        case "action":
            return "bolt.fill"
        case "mindset":
            return "brain.head.profile"
        case "present":
            return "clock.fill"
        case "growth":
            return "chart.line.uptrend.xyaxis"
        case "resilience":
            return "shield.fill"
        case "passion":
            return "heart.fill"
        case "innovation":
            return "lightbulb.fill"
        case "determination":
            return "target"
        case "entrepreneurship":
            return "briefcase.fill"
        case "perseverance":
            return "mountain.2.fill"
        case "courage":
            return "flame.fill"
        case "vision":
            return "eye.fill"
        case "progress":
            return "arrow.up.right"
        case "wisdom":
            return "book.fill"
        case "self-development":
            return "person.fill"
        case "dreams":
            return "moon.stars.fill"
        case "hope":
            return "sun.max.fill"
        case "belief":
            return "star.fill"
        default:
            return "quote.bubble.fill"
        }
    }
    
    private func colorForCategory(_ category: String) -> Color {
        switch category.lowercased() {
        case "action":
            return .orange
        case "mindset":
            return .purple
        case "present":
            return .blue
        case "growth":
            return .green
        case "resilience":
            return .red
        case "passion":
            return .pink
        case "innovation":
            return Color("AppAccent")
        case "determination":
            return .indigo
        case "entrepreneurship":
            return .brown
        case "perseverance":
            return .gray
        case "courage":
            return .orange
        case "vision":
            return .cyan
        case "progress":
            return .mint
        case "wisdom":
            return .yellow
        case "self-development":
            return .teal
        case "dreams":
            return .purple
        case "hope":
            return Color("AppAccent")
        case "belief":
            return .yellow
        default:
            return .white
        }
    }
}

struct AllQuotesView: View {
    @StateObject private var inspirationService = InspirationService.shared
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedCategory = "All"
    @State private var searchText = ""
    
    private var allInspirations: [Inspiration] {
        let service = InspirationService.shared
        var inspirations: [Inspiration] = []
        
        for category in service.getAllCategories() {
            inspirations.append(contentsOf: service.getInspirationsByCategory(category))
        }
        
        return inspirations
    }
    
    private var filteredInspirations: [Inspiration] {
        var filtered = allInspirations
        
        if selectedCategory != "All" {
            filtered = inspirationService.getInspirationsByCategory(selectedCategory)
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { inspiration in
                inspiration.quote.localizedCaseInsensitiveContains(searchText) ||
                inspiration.author.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("AppBackground")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search bar
                    SearchBar(text: $searchText)
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    
                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            let categories = ["All"] + inspirationService.getAllCategories()
                            ForEach(categories, id: \.self) { category in
                                Button(action: {
                                    selectedCategory = category
                                }) {
                                    Text(category)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(selectedCategory == category ? Color("AppBackground") : .white.opacity(0.7))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(
                                            RoundedRectangle(cornerRadius: 20)
                                                .fill(selectedCategory == category ? Color("AppAccent") : .clear)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .stroke(.white.opacity(0.3), lineWidth: selectedCategory == category ? 0 : 1)
                                                )
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.vertical, 15)
                    
                    // Quotes list
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(filteredInspirations) { inspiration in
                                QuoteCard(inspiration: inspiration)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationTitle("All Quotes")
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

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.6))
            
            TextField("Search quotes or authors...", text: $text)
                .foregroundColor(.white)
                .accentColor(Color("AppAccent"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct QuoteCard: View {
    let inspiration: Inspiration
    
    var body: some View {
        GlassmorphismCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("\"\(inspiration.quote)\"")
                    .font(.body)
                    .foregroundColor(.white)
                    .font(.system(.body, design: .default).italic())
                    .lineSpacing(4)
                
                HStack {
                    Text("— \(inspiration.author)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    Text(inspiration.category)
                        .font(.caption)
                        .foregroundColor(Color("AppAccent"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color("AppAccent").opacity(0.2))
                        )
                }
            }
        }
    }
}

#Preview {
    InspirationView()
}
