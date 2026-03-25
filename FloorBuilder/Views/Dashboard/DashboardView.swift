import SwiftUI

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(0)
            
            ProjectsView()
                .tabItem {
                    Label("Projects", systemImage: "folder.fill")
                }
                .tag(1)
            
            NavigationView {
                if let project = appState.activeProject {
                    BuildingOverviewView(project: project)
                } else {
                    VStack {
                        FBEmptyState(icon: "building.2", title: "No Active Project", subtitle: "Create a project to see building overview")
                    }
                    .navigationTitle("Building")
                }
            }
            .tabItem {
                Label("Building", systemImage: "building.2.fill")
            }
            .tag(2)
            .navigationViewStyle(StackNavigationViewStyle())
            
            ReportsView()
                .tabItem {
                    Label("Reports", systemImage: "chart.bar.fill")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .accentColor(.fbAccent)
    }
}

// MARK: - Dashboard View
struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @State private var showNotifications = false
    @State private var contentVisible = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Hero Header
                        DashboardHeroCard()
                            .opacity(contentVisible ? 1 : 0)
                            .offset(y: contentVisible ? 0 : 20)
                        
                        // Stats Row
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            FBStatCard(title: "Total Projects", value: "\(appState.projects.count)",
                                       icon: "folder.fill", color: .fbSecondary)
                            FBStatCard(title: "Completed Floors", value: "\(appState.totalCompletedFloors)",
                                       icon: "checkmark.circle.fill", color: .fbSuccess)
                            FBStatCard(title: "Open Tasks", value: "\(appState.projects.flatMap { $0.floors }.flatMap { $0.tasks }.filter { !$0.isCompleted }.count)",
                                       icon: "clock.fill", color: .fbWarning)
                            FBStatCard(title: "Open Issues", value: "\(appState.totalOpenIssues)",
                                       icon: "exclamationmark.triangle.fill", color: .fbDanger)
                        }
                        .padding(.horizontal, 20)
                        .opacity(contentVisible ? 1 : 0)
                        .offset(y: contentVisible ? 0 : 20)
                        
                        // Active Project
                        if let project = appState.activeProject {
                            ActiveProjectCard(project: project)
                                .padding(.horizontal, 20)
                                .opacity(contentVisible ? 1 : 0)
                        }
                        
                        // Recent Activities
                        if !appState.activities.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                FBSectionHeader(title: "Recent Activity")
                                    .padding(.horizontal, 20)
                                
                                VStack(spacing: 0) {
                                    ForEach(appState.activities.prefix(5)) { activity in
                                        ActivityRow(activity: activity)
                                    }
                                }
                                .fbCard()
                                .padding(.horizontal, 20)
                            }
                            .opacity(contentVisible ? 1 : 0)
                        }
                        
                        // Upcoming Deadlines
                        let upcomingTasks = appState.projects
                            .flatMap { $0.floors }
                            .flatMap { $0.tasks }
                            .filter { !$0.isCompleted && $0.deadline > Date() }
                            .sorted { $0.deadline < $1.deadline }
                            .prefix(3)
                        
                        if !upcomingTasks.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                FBSectionHeader(title: "Upcoming Deadlines")
                                    .padding(.horizontal, 20)
                                
                                VStack(spacing: 10) {
                                    ForEach(upcomingTasks) { task in
                                        UpcomingTaskRow(task: task)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                            .opacity(contentVisible ? 1 : 0)
                        }
                        
                        Color.clear.frame(height: 20)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Good \(timeOfDay())")
                            .font(FBFont.caption())
                            .foregroundColor(.fbTextSecondary)
                        Text(appState.currentUser?.name ?? "Builder")
                            .font(FBFont.headline())
                            .foregroundColor(.fbTextPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: NotificationsView()) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.fbPrimary)
                            Circle()
                                .fill(Color.fbDanger)
                                .frame(width: 8, height: 8)
                                .offset(x: 4, y: -4)
                        }
                    }
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                    contentVisible = true
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func timeOfDay() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Morning"
        case 12..<17: return "Afternoon"
        default: return "Evening"
        }
    }
}

// MARK: - Dashboard Hero Card
struct DashboardHeroCard: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            LinearGradient.heroGradient
            
            // Decorative pattern
            Circle()
                .fill(Color.fbAccent.opacity(0.08))
                .frame(width: 200, height: 200)
                .offset(x: 120, y: -60)
            
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Overall Progress")
                            .font(FBFont.caption())
                            .foregroundColor(Color.white.opacity(0.7))
                        Text("\(Int(appState.overallProgress * 100))%")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.15), lineWidth: 6)
                            .frame(width: 70, height: 70)
                        Circle()
                            .trim(from: 0, to: appState.overallProgress)
                            .stroke(Color.fbAccent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(-90))
                            .animation(.spring(response: 0.8, dampingFraction: 0.8), value: appState.overallProgress)
                        Text("\(Int(appState.overallProgress * 100))%")
                            .font(FBFont.caption2())
                            .foregroundColor(.white)
                    }
                }
                
                FBProgressBar(progress: appState.overallProgress, height: 6, color: .fbAccent)
                
                HStack(spacing: 20) {
                    Label("\(appState.projects.count) Projects", systemImage: "folder")
                        .font(FBFont.caption())
                        .foregroundColor(Color.white.opacity(0.7))
                    Label("\(appState.totalCompletedTasks) Done", systemImage: "checkmark")
                        .font(FBFont.caption())
                        .foregroundColor(Color.white.opacity(0.7))
                }
            }
            .padding(20)
        }
        .cornerRadius(20)
        .padding(.horizontal, 20)
        .fbShadow(radius: 16, opacity: 0.2)
    }
}

// MARK: - Active Project Card
struct ActiveProjectCard: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Active Project")
                        .font(FBFont.caption())
                        .foregroundColor(.fbTextSecondary)
                    Text(project.name)
                        .font(FBFont.title3())
                        .foregroundColor(.fbTextPrimary)
                }
                Spacer()
                Label(project.buildingType, systemImage: "building.2.fill")
                    .font(FBFont.caption())
                    .foregroundColor(.fbSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.fbSecondary.opacity(0.1))
                    .cornerRadius(8)
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(project.floors.count)")
                        .font(FBFont.title2())
                        .foregroundColor(.fbPrimary)
                    Text("Floors")
                        .font(FBFont.caption())
                        .foregroundColor(.fbTextSecondary)
                }
                Divider().frame(height: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(project.openTasksCount)")
                        .font(FBFont.title2())
                        .foregroundColor(.fbWarning)
                    Text("Open Tasks")
                        .font(FBFont.caption())
                        .foregroundColor(.fbTextSecondary)
                }
                Divider().frame(height: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Int(project.progress * 100))%")
                        .font(FBFont.title2())
                        .foregroundColor(.fbSuccess)
                    Text("Complete")
                        .font(FBFont.caption())
                        .foregroundColor(.fbTextSecondary)
                }
            }
            
            FBProgressBar(progress: project.progress, color: .fbSuccess)
        }
        .padding(18)
        .fbCard()
    }
}

// MARK: - Activity Row
struct ActivityRow: View {
    let activity: Activity
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(activity.type.color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: activity.type.icon)
                    .font(.system(size: 14))
                    .foregroundColor(activity.type.color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.description)
                    .font(FBFont.callout())
                    .foregroundColor(.fbTextPrimary)
                Text(activity.timestamp.timeAgoString())
                    .font(FBFont.caption())
                    .foregroundColor(.fbTextSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        Divider().padding(.leading, 66)
    }
}

// MARK: - Upcoming Task Row
struct UpcomingTaskRow: View {
    let task: Task
    
    var daysLeft: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: task.deadline).day ?? 0
    }
    
    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 3)
                .fill(task.priority.rawValue.priorityColor)
                .frame(width: 4, height: 44)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(FBFont.callout())
                    .foregroundColor(.fbTextPrimary)
                Text(task.roomName)
                    .font(FBFont.caption())
                    .foregroundColor(.fbTextSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(daysLeft == 0 ? "Today" : "\(daysLeft)d")
                    .font(FBFont.subheadline())
                    .foregroundColor(daysLeft <= 2 ? .fbDanger : .fbTextSecondary)
                Text("left")
                    .font(FBFont.caption())
                    .foregroundColor(.fbTextMuted)
            }
        }
        .padding(14)
        .fbCard(cornerRadius: 12)
    }
}

// Date extension
extension Date {
    func timeAgoString() -> String {
        let seconds = Int(-timeIntervalSinceNow)
        if seconds < 60 { return "Just now" }
        if seconds < 3600 { return "\(seconds/60)m ago" }
        if seconds < 86400 { return "\(seconds/3600)h ago" }
        return "\(seconds/86400)d ago"
    }
}
