import SwiftUI

// MARK: - Welcome View
struct WelcomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var showLogin = false
    @State private var showSignUp = false
    @State private var logoVisible = false
    @State private var buttonsVisible = false
    
    var body: some View {
        ZStack {
            LinearGradient.heroGradient.ignoresSafeArea()
            
            // Decorative shapes
            Circle()
                .fill(Color.fbAccent.opacity(0.08))
                .frame(width: 400, height: 400)
                .offset(x: 150, y: -200)
            
            Circle()
                .fill(Color.fbSecondary.opacity(0.1))
                .frame(width: 300, height: 300)
                .offset(x: -150, y: 200)
            
            VStack(spacing: 0) {
                Spacer()
                
                // Logo area
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(Color.fbAccent.opacity(0.15))
                            .frame(width: 120, height: 120)
                        Image(systemName: "building.2.crop.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(LinearGradient.accentGradient)
                    }
                    .scaleEffect(logoVisible ? 1 : 0.5)
                    .opacity(logoVisible ? 1 : 0)
                    
                    VStack(spacing: 8) {
                        Text("Floor Builder")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Track building progress floor by floor")
                            .font(FBFont.body())
                            .foregroundColor(Color.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    .opacity(logoVisible ? 1 : 0)
                    .offset(y: logoVisible ? 0 : 20)
                }
                
                Spacer()
                
                // Auth buttons
                VStack(spacing: 16) {
                    Button(action: { showLogin = true }) {
                        Text("Log In")
                            .font(FBFont.headline())
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(LinearGradient.primaryGradient)
                            .cornerRadius(16)
                            .fbShadow(opacity: 0.2)
                    }
                    
                    Button(action: { showSignUp = true }) {
                        Text("Create Account")
                            .font(FBFont.headline())
                            .foregroundColor(.fbAccent)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.fbAccent.opacity(0.12))
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.fbAccent.opacity(0.4), lineWidth: 1.5))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 50)
                .opacity(buttonsVisible ? 1 : 0)
                .offset(y: buttonsVisible ? 0 : 30)
            }
        }
        .sheet(isPresented: $showLogin) { LoginView() }
        .sheet(isPresented: $showSignUp) { SignUpView() }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2)) {
                logoVisible = true
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.6)) {
                buttonsVisible = true
            }
        }
    }
}

// MARK: - Sign Up View
struct SignUpView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var nameError = ""
    @State private var emailError = ""
    @State private var passwordError = ""
    @State private var isLoading = false
    @State private var buttonScale: CGFloat = 1.0
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient.primaryGradient)
                                    .frame(width: 80, height: 80)
                                Image(systemName: "person.fill.badge.plus")
                                    .font(.system(size: 36))
                                    .foregroundColor(.white)
                            }
                            Text("Create Account")
                                .font(FBFont.title())
                                .foregroundColor(.fbTextPrimary)
                            Text("Join Floor Builder to manage your construction projects")
                                .font(FBFont.callout())
                                .foregroundColor(.fbTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 32)
                        
                        // Form
                        VStack(spacing: 20) {
                            FBTextField(title: "Full Name", placeholder: "John Builder", text: $name,
                                        icon: "person.fill", errorMessage: nameError)
                            
                            FBTextField(title: "Email", placeholder: "john@example.com", text: $email,
                                        icon: "envelope.fill", errorMessage: emailError,
                                        keyboardType: .emailAddress)
                            
                            FBSecureField(title: "Password", placeholder: "Min. 6 characters", text: $password,
                                          errorMessage: passwordError)
                        }
                        .padding(.horizontal, 24)
                        
                        // Sign Up Button
                        Button(action: handleSignUp) {
                            ZStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Create Account")
                                        .font(FBFont.headline())
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(LinearGradient.accentGradient)
                            .cornerRadius(16)
                            .fbShadow(opacity: 0.15)
                        }
                        .scaleEffect(buttonScale)
                        .padding(.horizontal, 24)
                        .disabled(isLoading)
                    }
                }
            }
            .navigationTitle("Sign Up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.fbSecondary)
                }
            }
        }
    }
    
    func handleSignUp() {
        nameError = ""
        emailError = ""
        passwordError = ""
        
        var hasError = false
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            nameError = "Name is required"
            hasError = true
        }
        if !email.contains("@") || !email.contains(".") {
            emailError = "Enter a valid email address"
            hasError = true
        }
        if password.count < 6 {
            passwordError = "Password must be at least 6 characters"
            hasError = true
        }
        
        guard !hasError else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            buttonScale = 0.95
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.springy) { buttonScale = 1.0 }
        }
        
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            isLoading = false
            appState.login(name: name.trimmingCharacters(in: .whitespaces), email: email.lowercased())
            presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Login View
struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    @State private var email = ""
    @State private var password = ""
    @State private var emailError = ""
    @State private var passwordError = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient.primaryGradient)
                                    .frame(width: 80, height: 80)
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 34))
                                    .foregroundColor(.white)
                            }
                            Text("Welcome Back")
                                .font(FBFont.title())
                                .foregroundColor(.fbTextPrimary)
                            Text("Log in to continue managing your projects")
                                .font(FBFont.callout())
                                .foregroundColor(.fbTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 32)
                        
                        VStack(spacing: 20) {
                            FBTextField(title: "Email", placeholder: "your@email.com", text: $email,
                                        icon: "envelope.fill", errorMessage: emailError,
                                        keyboardType: .emailAddress)
                            
                            FBSecureField(title: "Password", placeholder: "Your password", text: $password,
                                          errorMessage: passwordError)
                        }
                        .padding(.horizontal, 24)
                        
                        Button(action: handleLogin) {
                            ZStack {
                                if isLoading {
                                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Log In")
                                        .font(FBFont.headline())
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(LinearGradient.primaryGradient)
                            .cornerRadius(16)
                            .fbShadow(opacity: 0.15)
                        }
                        .padding(.horizontal, 24)
                        .disabled(isLoading)
                    }
                }
            }
            .navigationTitle("Log In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.fbSecondary)
                }
            }
        }
    }
    
    func handleLogin() {
        emailError = ""
        passwordError = ""
        
        var hasError = false
        if email.trimmingCharacters(in: .whitespaces).isEmpty {
            emailError = "Email is required"
            hasError = true
        }
        if password.isEmpty {
            passwordError = "Password is required"
            hasError = true
        }
        guard !hasError else { return }
        
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            isLoading = false
            let name = email.components(separatedBy: "@").first?.capitalized ?? "User"
            appState.login(name: name, email: email.lowercased())
            presentationMode.wrappedValue.dismiss()
        }
    }
}
