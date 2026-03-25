import SwiftUI

// MARK: - Projects List
struct ProjectsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showCreateProject = false
    @State private var searchText = ""
    @State private var showDeleteAlert = false
    @State private var indexToDelete: IndexSet?
    
    var filteredProjects: [Project] {
        if searchText.isEmpty { return appState.projects }
        return appState.projects.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                if appState.projects.isEmpty {
                    FBEmptyState(
                        icon: "folder.badge.plus",
                        title: "No Projects Yet",
                        subtitle: "Create your first construction project to get started.",
                        actionTitle: "+ New Project",
                        action: { showCreateProject = true }
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 14) {
                            // Search Bar
                            HStack(spacing: 12) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.fbTextMuted)
                                TextField("Search projects...", text: $searchText)
                                    .font(FBFont.body())
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color.fbSurface)
                            .cornerRadius(12)
                            .fbShadow(radius: 4, y: 2)
                            .padding(.horizontal, 20)
                            
                            ForEach(filteredProjects) { project in
                                NavigationLink(destination: ProjectDetailView(project: project)) {
                                    ProjectCard(project: project)
                                        .padding(.horizontal, 20)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            Color.clear.frame(height: 20)
                        }
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("Projects")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showCreateProject = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.fbAccent)
                    }
                }
            }
            .sheet(isPresented: $showCreateProject) {
                CreateProjectView()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Project Card
struct ProjectCard: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        if appState.activeProject?.id == project.id {
                            Text("ACTIVE")
                                .font(FBFont.caption2())
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.fbAccent)
                                .cornerRadius(4)
                        }
                        Text(project.buildingType)
                            .font(FBFont.caption())
                            .foregroundColor(.fbTextSecondary)
                    }
                    Text(project.name)
                        .font(FBFont.headline())
                        .foregroundColor(.fbTextPrimary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color.fbTextMuted.opacity(0.2), lineWidth: 3)
                        .frame(width: 48, height: 48)
                    Circle()
                        .trim(from: 0, to: project.progress)
                        .stroke(
                            project.progress >= 1 ? Color.fbSuccess : Color.fbAccent,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 48, height: 48)
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(project.progress * 100))%")
                        .font(FBFont.caption2())
                        .foregroundColor(.fbTextPrimary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 14)
            
            Divider().padding(.horizontal, 18)
            
            // Stats Row
            HStack {
                ProjectStat(value: "\(project.floors.count)", label: "Floors", icon: "building.2.fill", color: .fbSecondary)
                Divider().frame(height: 30)
                ProjectStat(value: "\(project.openTasksCount)", label: "Tasks", icon: "checklist", color: .fbWarning)
                Divider().frame(height: 30)
                ProjectStat(value: "\(project.teamMembers.count)", label: "Members", icon: "person.2.fill", color: .fbSuccess)
                Divider().frame(height: 30)
                ProjectStat(value: project.startDate.formattedShort(), label: "Started", icon: "calendar", color: .fbInfo)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
        }
        .fbCard()
    }
}

struct ProjectStat: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(color)
            Text(value)
                .font(FBFont.callout())
                .foregroundColor(.fbTextPrimary)
            Text(label)
                .font(FBFont.caption2())
                .foregroundColor(.fbTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Create Project View
struct CreateProjectView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var buildingType = "Residential"
    @State private var floorsNumber = 3
    @State private var startDate = Date()
    @State private var nameError = ""
    @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header illustration
                        ZStack {
                            LinearGradient.primaryGradient
                            VStack(spacing: 8) {
                                Image(systemName: "building.2.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(.fbAccent)
                                Text("New Project")
                                    .font(FBFont.title2())
                                    .foregroundColor(.white)
                            }
                            .padding(.vertical, 30)
                        }
                        .cornerRadius(20)
                        .padding(.horizontal, 20)
                        
                        VStack(spacing: 20) {
                            FBTextField(title: "Project Name", placeholder: "e.g. Ocean View Residence",
                                        text: $name, icon: "pencil", errorMessage: nameError)
                            
                            // Building Type Picker
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Building Type")
                                    .font(FBFont.subheadline())
                                    .foregroundColor(.fbTextSecondary)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(Project.buildingTypes, id: \.self) { type in
                                            Button(action: { withAnimation(.quick) { buildingType = type } }) {
                                                Text(type)
                                                    .font(FBFont.subheadline())
                                                    .foregroundColor(buildingType == type ? Color.white : Color.fbTextSecondary)
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 8)
                                                    .background(buildingType == type ? Color.fbAccent : Color.fbSurface)
                                                    .cornerRadius(10)
                                                    .fbShadow(radius: 4, y: 2, opacity: 0.06)
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // Floors Stepper
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Number of Floors")
                                    .font(FBFont.subheadline())
                                    .foregroundColor(.fbTextSecondary)
                                
                                HStack {
                                    Button(action: { if floorsNumber > 1 { floorsNumber -= 1 } }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: 28))
                                            .foregroundColor(floorsNumber > 1 ? .fbSecondary : .fbTextMuted)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(spacing: 2) {
                                        Text("\(floorsNumber)")
                                            .font(.system(size: 36, weight: .bold, design: .rounded))
                                            .foregroundColor(.fbPrimary)
                                        Text("floors")
                                            .font(FBFont.caption())
                                            .foregroundColor(.fbTextSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button(action: { if floorsNumber < 50 { floorsNumber += 1 } }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 28))
                                            .foregroundColor(.fbAccent)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)
                                .background(Color.fbSurface)
                                .cornerRadius(12)
                                .fbShadow(radius: 4, y: 2)
                            }
                            
                            // Start Date
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Start Date")
                                    .font(FBFont.subheadline())
                                    .foregroundColor(.fbTextSecondary)
                                DatePicker("", selection: $startDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(Color.fbSurface)
                                    .cornerRadius(12)
                                    .fbShadow(radius: 4, y: 2)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        FBPrimaryButton(title: "Create Project", icon: "checkmark.circle.fill") {
                            handleCreate()
                        }
                        .padding(.horizontal, 20)
                        
                        Color.clear.frame(height: 20)
                    }
                    .padding(.top, 20)
                }
                
                if showSuccess {
                    VStack {
                        Spacer()
                        FBToast(message: "Project created successfully!", icon: "checkmark.circle.fill")
                            .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Create Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.fbSecondary)
                }
            }
        }
    }
    
    func handleCreate() {
        nameError = ""
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            nameError = "Project name is required"
            return
        }
        
        let project = Project(
            name: name.trimmingCharacters(in: .whitespaces),
            buildingType: buildingType,
            floorsNumber: floorsNumber,
            startDate: startDate
        )
        appState.addProject(project)
        appState.setActiveProject(project)
        
        withAnimation(.springy) { showSuccess = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Project Detail View
struct ProjectDetailView: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    
    var currentProject: Project {
        appState.projects.first(where: { $0.id == project.id }) ?? project
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Project header
                ZStack {
                    LinearGradient.primaryGradient
                    VStack(spacing: 12) {
                        Text(currentProject.name)
                            .font(FBFont.title2())
                            .foregroundColor(.white)
                        
                        HStack(spacing: 20) {
                            Label(currentProject.buildingType, systemImage: "building.2.fill")
                            Label("Started \(currentProject.startDate.formattedShort())", systemImage: "calendar")
                        }
                        .font(FBFont.caption())
                        .foregroundColor(Color.white.opacity(0.7))
                        
                        FBProgressBar(progress: currentProject.progress, height: 6, color: .fbAccent)
                            .padding(.horizontal, 20)
                        
                        Text("\(Int(currentProject.progress * 100))% Complete")
                            .font(FBFont.caption())
                            .foregroundColor(Color.white.opacity(0.8))
                    }
                    .padding(.vertical, 24)
                }
                .cornerRadius(20)
                .padding(.horizontal, 20)
                
                // Quick Actions
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    NavigationLink(destination: FloorsListView(project: currentProject)) {
                        ProjectActionCard(title: "Floors", value: "\(currentProject.floors.count)",
                                          icon: "building.2.fill", color: .fbSecondary)
                    }
                    NavigationLink(destination: ProjectTasksView(project: currentProject)) {
                        ProjectActionCard(title: "Tasks", value: "\(currentProject.openTasksCount) open",
                                          icon: "checklist", color: .fbWarning)
                    }
                    NavigationLink(destination: ProjectTeamView(project: currentProject)) {
                        ProjectActionCard(title: "Team", value: "\(currentProject.teamMembers.count) members",
                                          icon: "person.2.fill", color: .fbSuccess)
                    }
                    NavigationLink(destination: ProjectScheduleView(project: currentProject)) {
                        ProjectActionCard(title: "Schedule", value: "\(currentProject.schedule.count) events",
                                          icon: "calendar", color: .fbInfo)
                    }
                }
                .padding(.horizontal, 20)
                
                // Set as Active
                if appState.activeProject?.id != currentProject.id {
                    Button(action: { appState.setActiveProject(currentProject) }) {
                        HStack {
                            Image(systemName: "star.fill")
                            Text("Set as Active Project")
                        }
                        .font(FBFont.callout())
                        .foregroundColor(.fbAccent)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.fbAccent.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.fbAccent.opacity(0.3), lineWidth: 1))
                    }
                    .padding(.horizontal, 20)
                }
                
                Color.clear.frame(height: 20)
            }
            .padding(.top, 16)
        }
        .background(Color.fbBg.ignoresSafeArea())
        .navigationTitle("Project")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ProjectActionCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
            }
            
            Text(value)
                .font(FBFont.headline())
                .foregroundColor(.fbTextPrimary)
            
            Text(title)
                .font(FBFont.caption())
                .foregroundColor(.fbTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .fbCard()
    }
}

// Date extension
extension Date {
    func formattedShort() -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: self)
    }
    
    func formattedDate() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: self)
    }
}
