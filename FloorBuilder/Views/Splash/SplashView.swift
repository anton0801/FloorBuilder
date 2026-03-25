import SwiftUI

@main
struct FloorBuilderApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(appState.colorSchemePreference)
        }
    }
}

// MARK: - Root View
struct RootView: View {
    @EnvironmentObject var appState: AppState
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else if !appState.hasCompletedOnboarding {
                OnboardingContainerView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            } else if !appState.isLoggedIn {
                WelcomeView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            } else {
                MainTabView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.springy, value: showSplash)
        .animation(.springy, value: appState.isLoggedIn)
        .animation(.springy, value: appState.hasCompletedOnboarding)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                withAnimation(.springy) { showSplash = false }
            }
        }
    }
}

// MARK: - Splash Screen
struct SplashView: View {
    @State private var logoScale: CGFloat = 0.3
    @State private var logoOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var particlesVisible = false
    @State private var ringScale: CGFloat = 0.5
    @State private var ringOpacity: Double = 0.8
    @State private var floorLayers: [Bool] = Array(repeating: false, count: 6)
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient.heroGradient
                .ignoresSafeArea()
            
            // Animated particles
            if particlesVisible {
                ForEach(0..<12, id: \.self) { i in
                    ParticleView(index: i)
                }
            }
            
            // Pulsing ring
            Circle()
                .stroke(Color.fbAccent.opacity(0.3), lineWidth: 1.5)
                .frame(width: 200, height: 200)
                .scaleEffect(ringScale)
                .opacity(ringOpacity)
                .animation(
                    Animation.easeOut(duration: 2.0).repeatForever(autoreverses: false),
                    value: ringScale
                )
            
            Circle()
                .stroke(Color.fbAccent.opacity(0.15), lineWidth: 1)
                .frame(width: 280, height: 280)
                .scaleEffect(ringScale * 1.3)
                .opacity(ringOpacity * 0.5)
                .animation(
                    Animation.easeOut(duration: 2.0).delay(0.3).repeatForever(autoreverses: false),
                    value: ringScale
                )
            
            VStack(spacing: 24) {
                // Building Tower Logo
                ZStack(alignment: .bottom) {
                    VStack(spacing: 3) {
                        ForEach(0..<6, id: \.self) { i in
                            BuildingFloorLayer(index: i, visible: floorLayers[i])
                        }
                    }
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)
                
                VStack(spacing: 8) {
                    Text("Floor Builder")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(titleOpacity)
                    
                    Text("Track building progress floor by floor")
                        .font(FBFont.callout())
                        .foregroundColor(Color.white.opacity(0.7))
                        .opacity(subtitleOpacity)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    func startAnimation() {
        withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.3)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        // Animate floors sequentially
        for i in 0..<6 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5 + Double(5-i) * 0.12) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    floorLayers[i] = true
                }
            }
        }
        
        withAnimation(.easeInOut(duration: 0.6).delay(0.8)) {
            titleOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 0.6).delay(1.1)) {
            subtitleOpacity = 1.0
            particlesVisible = true
        }
        
        withAnimation(Animation.easeOut(duration: 2.0).repeatForever(autoreverses: false).delay(1.2)) {
            ringScale = 1.8
            ringOpacity = 0
        }
    }
}

struct BuildingFloorLayer: View {
    let index: Int
    let visible: Bool
    
    var floorWidth: CGFloat {
        CGFloat(110 - index * 8)
    }
    
    var floorColor: Color {
        let colors: [Color] = [.floorCompleted, .floorCompleted, .floorInProgress, .floorInProgress, .floorPending, .floorRoof]
        return colors[min(index, colors.count - 1)]
    }
    
    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(floorColor.opacity(0.9))
            .frame(width: floorWidth, height: 18)
            .overlay(
                // Windows
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.4))
                            .frame(width: 8, height: 8)
                    }
                }
            )
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 20)
    }
}

struct ParticleView: View {
    let index: Int
    @State private var offset: CGSize = .zero
    @State private var opacity: Double = 0
    
    var body: some View {
        Circle()
            .fill(Color.fbAccent)
            .frame(width: CGFloat.random(in: 3...7))
            .offset(offset)
            .opacity(opacity)
            .onAppear {
                let angle = Double(index) * (360.0 / 12.0)
                let radius = CGFloat.random(in: 120...200)
                let x = cos(angle * .pi / 180) * radius
                let y = sin(angle * .pi / 180) * radius
                withAnimation(Animation.easeInOut(duration: Double.random(in: 1.5...3.0))
                    .repeatForever(autoreverses: true)
                    .delay(Double(index) * 0.1)) {
                    offset = CGSize(width: x, height: y)
                    opacity = Double.random(in: 0.4...0.9)
                }
            }
    }
}
