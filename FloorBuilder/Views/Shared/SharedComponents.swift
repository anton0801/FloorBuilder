import SwiftUI

// MARK: - Text Field
struct FBTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var icon: String = ""
    var errorMessage: String = ""
    var keyboardType: UIKeyboardType = .default
    
    init(title: String, placeholder: String, text: Binding<String>, icon: String = "", errorMessage: String = "", keyboardType: UIKeyboardType = .default) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self.icon = icon
        self.errorMessage = errorMessage
        self.keyboardType = keyboardType
    }
    
    @Environment(\.colorScheme) var colorScheme
    @FocusState private var focused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(FBFont.subheadline())
                .foregroundColor(.fbTextSecondary)
            
            HStack(spacing: 12) {
                if !icon.isEmpty {
                    Image(systemName: icon)
                        .font(.system(size: 15))
                        .foregroundColor(focused ? .fbAccent : .fbTextMuted)
                        .frame(width: 20)
                        .animation(.quick, value: focused)
                }
                
                TextField(placeholder, text: $text)
                    .font(FBFont.body())
                    .foregroundColor(.fbTextPrimary)
                    .keyboardType(keyboardType)
                    .autocapitalization(.none)
                    .disableAutocorrection(keyboardType == .emailAddress)
                    .focused($focused)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(colorScheme == .dark ? Color.fbSurfaceDark : Color.fbSurface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        !errorMessage.isEmpty ? Color.fbDanger :
                        focused ? Color.fbAccent : Color.fbTextMuted.opacity(0.2),
                        lineWidth: !errorMessage.isEmpty || focused ? 1.5 : 1
                    )
            )
            .animation(.quick, value: focused)
            
            if !errorMessage.isEmpty {
                Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                    .font(FBFont.caption())
                    .foregroundColor(.fbDanger)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.quick, value: errorMessage)
    }
}

// MARK: - Secure Field
struct FBSecureField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var errorMessage: String = ""
    
    @Environment(\.colorScheme) var colorScheme
    @State private var isVisible = false
    @FocusState private var focused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(FBFont.subheadline())
                .foregroundColor(.fbTextSecondary)
            
            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 15))
                    .foregroundColor(focused ? .fbAccent : .fbTextMuted)
                    .frame(width: 20)
                
                Group {
                    if isVisible {
                        TextField(placeholder, text: $text)
                    } else {
                        SecureField(placeholder, text: $text)
                    }
                }
                .font(FBFont.body())
                .foregroundColor(.fbTextPrimary)
                .focused($focused)
                
                Button(action: { isVisible.toggle() }) {
                    Image(systemName: isVisible ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.fbTextMuted)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(colorScheme == .dark ? Color.fbSurfaceDark : Color.fbSurface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        !errorMessage.isEmpty ? Color.fbDanger :
                        focused ? Color.fbAccent : Color.fbTextMuted.opacity(0.2),
                        lineWidth: !errorMessage.isEmpty || focused ? 1.5 : 1
                    )
            )
            
            if !errorMessage.isEmpty {
                Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                    .font(FBFont.caption())
                    .foregroundColor(.fbDanger)
            }
        }
    }
}

// MARK: - Primary Button
struct FBPrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isLoading: Bool = false
    var style: ButtonStyle = .accent
    
    @State private var isPressed = false
    
    enum ButtonStyle { case accent, primary, danger }
    
    var gradient: LinearGradient {
        switch style {
        case .accent:  return LinearGradient.accentGradient
        case .primary: return LinearGradient.primaryGradient
        case .danger:  return LinearGradient(colors: [.fbDanger, Color(hex: "#C0392B")], startPoint: .leading, endPoint: .trailing)
        }
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isPressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.springy) { isPressed = false }
                action()
            }
        }) {
            ZStack {
                if isLoading {
                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    HStack(spacing: 8) {
                        if let icon = icon {
                            Image(systemName: icon)
                                .font(.system(size: 15, weight: .semibold))
                        }
                        Text(title)
                            .font(FBFont.headline())
                    }
                    .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(gradient)
            .cornerRadius(14)
            .fbShadow(opacity: 0.12)
        }
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .disabled(isLoading)
    }
}

// MARK: - Section Header
struct FBSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            Text(title)
                .font(FBFont.headline())
                .foregroundColor(.fbTextPrimary)
            Spacer()
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(FBFont.subheadline())
                        .foregroundColor(.fbSecondary)
                }
            }
        }
    }
}

// MARK: - Progress Bar
struct FBProgressBar: View {
    let progress: Double
    var height: CGFloat = 8
    var color: Color = .fbAccent
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height/2)
                    .fill(color.opacity(0.15))
                    .frame(height: height)
                
                RoundedRectangle(cornerRadius: height/2)
                    .fill(color)
                    .frame(width: geo.size.width * CGFloat(min(1, max(0, progress))), height: height)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Priority Badge
struct FBPriorityBadge: View {
    let priority: Task.Priority
    
    var body: some View {
        Text(priority.rawValue)
            .font(FBFont.caption2())
            .foregroundColor(priority.rawValue.priorityColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(priority.rawValue.priorityColor.opacity(0.12))
            .cornerRadius(6)
    }
}

// MARK: - Status Badge
struct FBStatusBadge: View {
    let status: FloorStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.system(size: 9))
            Text(status.rawValue)
                .font(FBFont.caption2())
        }
        .foregroundColor(status.color)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(status.color.opacity(0.12))
        .cornerRadius(6)
    }
}

// MARK: - Empty State
struct FBEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.fbTextMuted)
            
            VStack(spacing: 6) {
                Text(title)
                    .font(FBFont.headline())
                    .foregroundColor(.fbTextPrimary)
                Text(subtitle)
                    .font(FBFont.callout())
                    .foregroundColor(.fbTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(FBFont.subheadline())
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(LinearGradient.accentGradient)
                        .cornerRadius(10)
                }
                .padding(.top, 4)
            }
        }
        .padding(32)
    }
}

// MARK: - Stat Card
struct FBStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 17))
                        .foregroundColor(color)
                }
                Spacer()
            }
            
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(.fbTextPrimary)
            
            Text(title)
                .font(FBFont.caption())
                .foregroundColor(.fbTextSecondary)
        }
        .padding(16)
        .fbCard()
    }
}

// MARK: - Confirmation Toast
struct FBToast: View {
    let message: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.fbSuccess)
            Text(message)
                .font(FBFont.callout())
                .foregroundColor(.fbTextPrimary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(SwiftUI.Material.regular)
        .cornerRadius(20)
        .fbShadow(radius: 12, opacity: 0.1)
    }
}

// MARK: - NavBar Style
struct FBNavigationBarStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
    }
}

// MARK: - Text Area
struct FBTextArea: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var minHeight: CGFloat = 80
    
    @Environment(\.colorScheme) var colorScheme
    @FocusState private var focused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(FBFont.subheadline())
                .foregroundColor(.fbTextSecondary)
            
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(FBFont.body())
                        .foregroundColor(.fbTextMuted)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                }
                TextEditor(text: $text)
                    .font(FBFont.body())
                    .foregroundColor(.fbTextPrimary)
                    .focused($focused)
                    .frame(minHeight: minHeight)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
            }
            .background(colorScheme == .dark ? Color.fbSurfaceDark : Color.fbSurface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(focused ? Color.fbAccent : Color.fbTextMuted.opacity(0.2), lineWidth: focused ? 1.5 : 1)
            )
            .animation(.quick, value: focused)
        }
    }
}
