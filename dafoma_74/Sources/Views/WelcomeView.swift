//
//  WelcomeView.swift
//  Daily Thrive
//
//  Created by Вячеслав on 10/15/25.
//

import SwiftUI

struct WelcomeView: View {
    @Binding var showOnboarding: Bool
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 50) {
                Spacer()
                
                // App logo/icon
                VStack(spacing: 20) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 100))
                        .foregroundColor(Color("AppAccent"))
                        .shadow(color: Color("AppAccent").opacity(0.3), radius: 30, x: 0, y: 15)
                    
                    Text("Daily Thrive")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                // Tagline
                VStack(spacing: 15) {
                    Text("Transform Your Life")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("Build habits, find peace, achieve goals, and get inspired every day")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .lineSpacing(4)
                }
                
                Spacer()
                
                // Get Started button
                Button(action: {
                    showOnboarding = true
                }) {
                    HStack {
                        Text("Get Started")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Image(systemName: "arrow.right")
                            .font(.headline)
                    }
                    .foregroundColor(Color("AppBackground"))
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color("AppAccent"))
                            .shadow(color: Color("AppAccent").opacity(0.3), radius: 15, x: 0, y: 8)
                    )
                }
                .padding(.bottom, 60)
            }
        }
    }
}

#Preview {
    WelcomeView(showOnboarding: .constant(false))
}
