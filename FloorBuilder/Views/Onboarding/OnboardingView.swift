import SwiftUI

struct OnboardingContainerView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    
    let pages = OnboardingPage.allPages
    
    var body: some View {
        ZStack {
            // Page content
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPageView(page: pages[index], isActive: currentPage == index)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .animation(.springy, value: currentPage)
            
            // Bottom controls
            VStack {
                Spacer()
                VStack(spacing: 24) {
                    // Dot indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { i in
                            Capsule()
                                .fill(currentPage == i ? Color.fbAccent : Color.fbTextMuted.opacity(0.4))
                                .frame(width: currentPage == i ? 24 : 8, height: 8)
                                .animation(.springy, value: currentPage)
                        }
                    }
                    
                    HStack(spacing: 16) {
                        // Skip button
                        Button(action: {
                            withAnimation(.springy) {
                                appState.hasCompletedOnboarding = true
                            }
                        }) {
                            Text("Skip")
                                .font(FBFont.callout())
                                .foregroundColor(.fbTextSecondary)
                                .frame(width: 90, height: 52)
                                .background(Color.fbTextMuted.opacity(0.1))
                                .cornerRadius(14)
                        }
                        
                        // Next / Get Started button
                        Button(action: {
                            if currentPage < pages.count - 1 {
                                withAnimation(.springy) { currentPage += 1 }
                            } else {
                                withAnimation(.springy) {
                                    appState.hasCompletedOnboarding = true
                                }
                            }
                        }) {
                            HStack(spacing: 8) {
                                Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                                    .font(FBFont.headline())
                                Image(systemName: currentPage == pages.count - 1 ? "checkmark" : "arrow.right")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(LinearGradient.accentGradient)
                            .cornerRadius(14)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .ignoresSafeArea()
    }
}

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let gradientColors: [Color]
    let iconName: String
    let accentColor: Color
    
    static let allPages: [OnboardingPage] = [
        OnboardingPage(
            title: "Track Construction\nby Floors",
            subtitle: "Visualize your building floor by floor. Monitor every level's progress in real time.",
            gradientColors: [Color(hex: "#0D1F33"), Color(hex: "#1B3A5C")],
            iconName: "building.2.fill",
            accentColor: .fbAccent
        ),
        OnboardingPage(
            title: "Manage Tasks &\nMaterials",
            subtitle: "Assign tasks, track deadlines, and keep materials organized for each floor.",
            gradientColors: [Color(hex: "#1B3A5C"), Color(hex: "#2D6A9F")],
            iconName: "checklist",
            accentColor: .fbAccentWarm
        ),
        OnboardingPage(
            title: "Control Building\nProgress",
            subtitle: "Get full reports, photo timelines, and team management — all in one place.",
            gradientColors: [Color(hex: "#2D6A9F"), Color(hex: "#1B3A5C")],
            iconName: "chart.bar.fill",
            accentColor: .fbSuccess
        )
    ]
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool
    
    @State private var illustrationScale: CGFloat = 0.7
    @State private var illustrationOpacity: Double = 0
    @State private var titleOffset: CGFloat = 30
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var floatingOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            LinearGradient(colors: page.gradientColors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            // Background decorative circles
            Circle()
                .fill(page.accentColor.opacity(0.07))
                .frame(width: 350, height: 350)
                .offset(x: 100, y: -150)
            
            Circle()
                .fill(page.accentColor.opacity(0.05))
                .frame(width: 200, height: 200)
                .offset(x: -120, y: 100)
            
            VStack(spacing: 0) {
                Spacer()
                
                // Illustration
                ZStack {
                    Circle()
                        .fill(page.accentColor.opacity(0.12))
                        .frame(width: 220, height: 220)
                    
                    Circle()
                        .fill(page.accentColor.opacity(0.08))
                        .frame(width: 170, height: 170)
                    
                    OnboardingIllustration(page: page, accentColor: page.accentColor)
                        .offset(y: floatingOffset)
                }
                .scaleEffect(illustrationScale)
                .opacity(illustrationOpacity)
                .padding(.bottom, 50)
                
                VStack(spacing: 16) {
                    Text(page.title)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .offset(y: titleOffset)
                        .opacity(titleOpacity)
                    
                    Text(page.subtitle)
                        .font(FBFont.body())
                        .foregroundColor(Color.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .opacity(subtitleOpacity)
                }
                .padding(.horizontal, 24)
                
                Spacer(minLength: 160)
            }
        }
        .onChange(of: isActive) { active in
            if active { animateIn() }
        }
        .onAppear {
            if isActive { animateIn() }
        }
    }
    
    func animateIn() {
        illustrationScale = 0.7
        illustrationOpacity = 0
        titleOffset = 30
        titleOpacity = 0
        subtitleOpacity = 0
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
            illustrationScale = 1.0
            illustrationOpacity = 1.0
        }
        withAnimation(Animation.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            floatingOffset = -10
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
            titleOffset = 0
            titleOpacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
            subtitleOpacity = 1.0
        }
    }
}

struct OnboardingIllustration: View {
    let page: OnboardingPage
    let accentColor: Color
    
    var body: some View {
        switch page.iconName {
        case "building.2.fill":
            BuildingIllustration(accentColor: accentColor)
        case "checklist":
            TasksIllustration(accentColor: accentColor)
        default:
            ReportsIllustration(accentColor: accentColor)
        }
    }
}

struct BuildingIllustration: View {
    let accentColor: Color
    @State private var animate = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 4) {
                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(i == 0 ? accentColor : Color.white.opacity(0.2 + Double(4-i) * 0.15))
                        .frame(width: CGFloat(80 - i * 8), height: 20)
                        .overlay(
                            HStack(spacing: 4) {
                                ForEach(0..<3, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Color.white.opacity(0.5))
                                        .frame(width: 6, height: 6)
                                }
                            }
                        )
                        .offset(y: animate ? 0 : CGFloat(i) * 5)
                        .opacity(animate ? 1 : 0.3)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(i) * 0.1), value: animate)
                }
            }
        }
        .onAppear { animate = true }
    }
}

struct TasksIllustration: View {
    let accentColor: Color
    @State private var checkedItems: [Bool] = [true, true, false, false]
    
    var body: some View {
        VStack(spacing: 10) {
            ForEach(0..<4, id: \.self) { i in
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(checkedItems[i] ? accentColor : Color.white.opacity(0.15))
                            .frame(width: 24, height: 24)
                        if checkedItems[i] {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(checkedItems[i] ? 0.25 : 0.1))
                        .frame(width: CGFloat.random(in: 60...90), height: 10)
                }
                .frame(width: 130, alignment: .leading)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.springy) { checkedItems[2] = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation(.springy) { checkedItems[3] = true }
            }
        }
    }
}

struct ReportsIllustration: View {
    let accentColor: Color
    @State private var barHeights: [CGFloat] = [0, 0, 0, 0]
    let targets: [CGFloat] = [60, 85, 45, 70]
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(0..<4, id: \.self) { i in
                RoundedRectangle(cornerRadius: 6)
                    .fill(i == 1 ? accentColor : Color.white.opacity(0.3 + Double(i) * 0.1))
                    .frame(width: 22, height: barHeights[i])
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(Double(i) * 0.1), value: barHeights[i])
            }
        }
        .frame(height: 90, alignment: .bottom)
        .onAppear {
            for i in 0..<4 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2 + Double(i) * 0.1) {
                    barHeights[i] = targets[i]
                }
            }
        }
    }
}
