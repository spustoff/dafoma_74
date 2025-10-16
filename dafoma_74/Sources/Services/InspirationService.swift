//
//  InspirationService.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import Foundation

struct Inspiration: Identifiable, Codable {
    let id = UUID()
    let quote: String
    let author: String
    let category: String
}

class InspirationService: ObservableObject {
    static let shared = InspirationService()
    
    private let inspirations: [Inspiration] = [
        Inspiration(quote: "The way to get started is to quit talking and begin doing.", author: "Walt Disney", category: "Action"),
        Inspiration(quote: "The pessimist sees difficulty in every opportunity. The optimist sees opportunity in every difficulty.", author: "Winston Churchill", category: "Mindset"),
        Inspiration(quote: "Don't let yesterday take up too much of today.", author: "Will Rogers", category: "Present"),
        Inspiration(quote: "You learn more from failure than from success. Don't let it stop you. Failure builds character.", author: "Unknown", category: "Growth"),
        Inspiration(quote: "It's not whether you get knocked down, it's whether you get up.", author: "Vince Lombardi", category: "Resilience"),
        Inspiration(quote: "If you are working on something that you really care about, you don't have to be pushed. The vision pulls you.", author: "Steve Jobs", category: "Passion"),
        Inspiration(quote: "People who are crazy enough to think they can change the world, are the ones who do.", author: "Rob Siltanen", category: "Innovation"),
        Inspiration(quote: "Failure will never overtake me if my determination to succeed is strong enough.", author: "Og Mandino", category: "Determination"),
        Inspiration(quote: "Entrepreneurs are great at dealing with uncertainty and also very good at minimizing risk. That's the classic entrepreneur.", author: "Mohnish Pabrai", category: "Entrepreneurship"),
        Inspiration(quote: "We may encounter many defeats but we must not be defeated.", author: "Maya Angelou", category: "Perseverance"),
        Inspiration(quote: "Knowing is not enough; we must apply. Wishing is not enough; we must do.", author: "Johann Wolfgang Von Goethe", category: "Action"),
        Inspiration(quote: "Imagine your life is perfect in every respect; what would it look like?", author: "Brian Tracy", category: "Vision"),
        Inspiration(quote: "We generate fears while we sit. We overcome them by action.", author: "Dr. Henry Link", category: "Courage"),
        Inspiration(quote: "What seems impossible today will one day become your warm-up.", author: "Unknown", category: "Progress"),
        Inspiration(quote: "Turn your wounds into wisdom.", author: "Oprah Winfrey", category: "Wisdom"),
        Inspiration(quote: "The only person you are destined to become is the person you decide to be.", author: "Ralph Waldo Emerson", category: "Self-Development"),
        Inspiration(quote: "Success is not final, failure is not fatal: it is the courage to continue that counts.", author: "Winston Churchill", category: "Courage"),
        Inspiration(quote: "The future belongs to those who believe in the beauty of their dreams.", author: "Eleanor Roosevelt", category: "Dreams"),
        Inspiration(quote: "It is during our darkest moments that we must focus to see the light.", author: "Aristotle", category: "Hope"),
        Inspiration(quote: "Believe you can and you're halfway there.", author: "Theodore Roosevelt", category: "Belief")
    ]
    
    func getDailyInspiration() -> Inspiration {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % inspirations.count
        return inspirations[index]
    }
    
    func getRandomInspiration() -> Inspiration {
        return inspirations.randomElement() ?? inspirations[0]
    }
    
    func getInspirationsByCategory(_ category: String) -> [Inspiration] {
        return inspirations.filter { $0.category == category }
    }
    
    func getAllCategories() -> [String] {
        return Array(Set(inspirations.map { $0.category })).sorted()
    }
}
