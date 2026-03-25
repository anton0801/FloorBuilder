import SwiftUI

// MARK: - Reports View
struct ReportsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedProject: Project?
    
    var reportProject: Project? {
        selectedProject ?? appState.activeProject
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                if appState.projects.isEmpty {
                    FBEmptyState(icon: "chart.bar", title: "No Data", subtitle: "Create projects to see reports.")
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Project selector
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(appState.projects, id: \.id) { project in
                                        Button(action: { withAnimation(.quick) { selectedProject = project } }) {
                                            Text(project.name)
                                                .font(FBFont.subheadline())
                                                .foregroundColor(reportProject?.id == project.id ? Color.white : Color.fbTextSecondary)
                                                .padding(.horizontal, 14).padding(.vertical, 8)
                                                .background(reportProject?.id == project.id ? Color.fbAccent : Color.fbSurface)
                                                .cornerRadius(10).fbShadow(radius: 4, y: 2, opacity: 0.06)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                            
                            // Global Stats
                            VStack(alignment: .leading, spacing: 12) {
                                FBSectionHeader(title: "Overall Stats").padding(.horizontal, 20)
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                                    FBStatCard(title: "Completed Floors", value: "\(appState.totalCompletedFloors)",
                                               icon: "building.2.fill", color: .fbSuccess)
                                    FBStatCard(title: "Tasks Done", value: "\(appState.totalCompletedTasks)",
                                               icon: "checkmark.circle.fill", color: .fbAccent)
                                    FBStatCard(title: "Open Issues", value: "\(appState.totalOpenIssues)",
                                               icon: "exclamationmark.triangle.fill", color: .fbDanger)
                                    FBStatCard(title: "Overall Progress", value: "\(Int(appState.overallProgress * 100))%",
                                               icon: "chart.bar.fill", color: .fbSecondary)
                                }
                                .padding(.horizontal, 20)
                            }
                            
                            // Project-specific report
                            if let project = reportProject {
                                VStack(alignment: .leading, spacing: 12) {
                                    FBSectionHeader(title: "\(project.name)").padding(.horizontal, 20)
                                    
                                    // Progress donut
                                    ProjectProgressChart(project: project).padding(.horizontal, 20)
                                    
                                    // Floor breakdown
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Floors Breakdown").font(FBFont.headline()).foregroundColor(.fbTextPrimary).padding(.horizontal, 20)
                                        ForEach(project.floors.sorted { $0.levelNumber > $1.levelNumber }) { floor in
                                            HStack(spacing: 12) {
                                                Text(floor.name).font(FBFont.callout()).foregroundColor(.fbTextPrimary).frame(width: 90, alignment: .leading)
                                                FBProgressBar(progress: floor.progress, color: floor.status.color)
                                                Text("\(Int(floor.progress * 100))%").font(FBFont.caption()).foregroundColor(.fbTextSecondary).frame(width: 36)
                                                FBStatusBadge(status: floor.status)
                                            }
                                            .padding(.horizontal, 20)
                                        }
                                    }
                                    
                                    // Materials summary
                                    let allMaterials = project.floors.flatMap { $0.materials }
                                    if !allMaterials.isEmpty {
                                        VStack(alignment: .leading, spacing: 12) {
                                            Text("Materials").font(FBFont.headline()).foregroundColor(.fbTextPrimary).padding(.horizontal, 20)
                                            HStack(spacing: 14) {
                                                ReportMiniCard(title: "Total", value: "\(allMaterials.count)", icon: "shippingbox.fill", color: .fbSecondary)
                                                ReportMiniCard(title: "Delivered", value: "\(allMaterials.filter { $0.isDelivered }.count)", icon: "checkmark.circle.fill", color: .fbSuccess)
                                                ReportMiniCard(title: "Pending", value: "\(allMaterials.filter { !$0.isDelivered }.count)", icon: "clock.fill", color: .fbWarning)
                                            }
                                            .padding(.horizontal, 20)
                                        }
                                    }
                                }
                            }
                            
                            // Activity History link
                            NavigationLink(destination: ActivityHistoryView()) {
                                HStack {
                                    Image(systemName: "clock.arrow.circlepath")
                                    Text("View Activity History")
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.system(size: 12))
                                }
                                .font(FBFont.callout())
                                .foregroundColor(.fbSecondary)
                                .padding(16)
                                .fbCard()
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 20)
                            
                            Color.clear.frame(height: 20)
                        }
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("Reports")
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct ProjectProgressChart: View {
    let project: Project
    
    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.fbTextMuted.opacity(0.1), lineWidth: 14)
                    .frame(width: 100, height: 100)
                Circle()
                    .trim(from: 0, to: project.progress)
                    .stroke(Color.fbAccent, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.8, dampingFraction: 0.8), value: project.progress)
                VStack(spacing: 2) {
                    Text("\(Int(project.progress * 100))%")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.fbTextPrimary)
                    Text("done")
                        .font(FBFont.caption2())
                        .foregroundColor(.fbTextSecondary)
                }
            }
            
            VStack(alignment: .leading, spacing: 10) {
                ReportLegendItem(color: .fbSuccess, label: "Completed", value: "\(project.floors.filter { $0.status == .completed }.count)")
                ReportLegendItem(color: .floorInProgress, label: "In Progress", value: "\(project.floors.filter { $0.status == .inProgress }.count)")
                ReportLegendItem(color: .floorPending, label: "Pending", value: "\(project.floors.filter { $0.status == .pending }.count)")
            }
            Spacer()
        }
        .padding(20).fbCard()
    }
}

struct ReportLegendItem: View {
    let color: Color; let label: String; let value: String
    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(label).font(FBFont.caption()).foregroundColor(.fbTextSecondary)
            Spacer()
            Text(value).font(FBFont.subheadline()).foregroundColor(.fbTextPrimary)
        }
    }
}

struct ReportMiniCard: View {
    let title: String; let value: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 20)).foregroundColor(color)
            Text(value).font(FBFont.title3()).foregroundColor(.fbTextPrimary)
            Text(title).font(FBFont.caption()).foregroundColor(.fbTextSecondary)
        }
        .frame(maxWidth: .infinity).padding(14).fbCard(cornerRadius: 12)
    }
}

// MARK: - Tools View
struct ToolsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showAdd = false
    
    var groupedTools: [String: [BuildingTool]] {
        Dictionary(grouping: appState.tools, by: { $0.category })
    }
    
    var sortedCategories: [String] {
        groupedTools.keys.sorted()
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                List {
                    ForEach(sortedCategories, id: \.self) { category in
                        Section(header: Text(category).font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)) {
                            ForEach(groupedTools[category] ?? []) { tool in
                                ToolRow(tool: tool) {
                                    var updated = tool; updated.isAvailable.toggle()
                                    appState.updateTool(updated)
                                }
                                .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                            }
                            .onDelete { offsets in
                                let tools = groupedTools[category] ?? []
                                let ids = offsets.map { tools[$0].id }
                                let indices = IndexSet(ids.compactMap { id in appState.tools.firstIndex(where: { $0.id == id }) })
                                appState.deleteTool(at: indices)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Tools")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { showAdd = true }) { Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent) } } }
            .sheet(isPresented: $showAdd) { AddToolView() }
        }
    }
}

struct ToolRow: View {
    let tool: BuildingTool; let onToggle: () -> Void
    
    var toolIcon: String {
        switch tool.name.lowercased() {
        case let n where n.contains("hammer"): return "hammer.fill"
        case let n where n.contains("drill"): return "screwdriver.fill"
        case let n where n.contains("saw"): return "scissors"
        case let n where n.contains("level"): return "level"
        case let n where n.contains("tape"): return "ruler"
        case let n where n.contains("scaffold"): return "building.columns.fill"
        default: return "wrench.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(tool.isAvailable ? Color.fbSuccess.opacity(0.1) : Color.fbDanger.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: toolIcon).font(.system(size: 18))
                    .foregroundColor(tool.isAvailable ? .fbSuccess : .fbDanger)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(tool.name).font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                Text(tool.category).font(FBFont.caption()).foregroundColor(.fbTextSecondary)
            }
            Spacer()
            Button(action: onToggle) {
                Text(tool.isAvailable ? "Available" : "In Use")
                    .font(FBFont.caption2())
                    .foregroundColor(tool.isAvailable ? .fbSuccess : .fbDanger)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background((tool.isAvailable ? Color.fbSuccess : Color.fbDanger).opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(12).fbCard(cornerRadius: 12)
    }
}

struct AddToolView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""; @State private var category = "Hand Tools"; @State private var notes = ""
    @State private var nameError = ""; @State private var showSuccess = false
    
    let categories = ["Hand Tools", "Power Tools", "Heavy Equipment", "Measuring", "Safety", "Other"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Tool Name", placeholder: "e.g. Rotary Hammer", text: $name, icon: "wrench.fill", errorMessage: nameError)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            Picker("Category", selection: $category) {
                                ForEach(categories, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.menu).padding(.horizontal, 14).padding(.vertical, 12)
                            .background(Color.fbSurface).cornerRadius(12)
                        }
                        FBTextArea(title: "Notes (Optional)", placeholder: "Any details...", text: $notes)
                        FBPrimaryButton(title: "Add Tool", icon: "plus.circle.fill") {
                            nameError = ""
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { nameError = "Name required"; return }
                            let tool = BuildingTool(name: name, category: category, notes: notes)
                            appState.addTool(tool)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Tool added!", icon: "wrench.fill").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Add Tool").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var showLogoutAlert = false
    @State private var showClearDataAlert = false
    @State private var showProfile = false
    @State private var notificationToastMessage = ""
    @State private var showToast = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                List {
                    // Profile
                    Section {
                        Button(action: { showProfile = true }) {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient.primaryGradient)
                                        .frame(width: 56, height: 56)
                                    Text(String(appState.currentUser?.name.prefix(1) ?? "U"))
                                        .font(.system(size: 24, weight: .bold, design: .rounded))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(appState.currentUser?.name ?? "User")
                                        .font(FBFont.headline()).foregroundColor(.fbTextPrimary)
                                    Text(appState.currentUser?.email ?? "")
                                        .font(FBFont.caption()).foregroundColor(.fbTextSecondary)
                                    Text("\(appState.projects.count) Projects")
                                        .font(FBFont.caption()).foregroundColor(.fbAccent)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(.fbTextMuted)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .listRowBackground(Color.fbSurface)
                    
                    // Appearance
                    Section(header: Text("Appearance").font(FBFont.subheadline())) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Theme").font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                            HStack(spacing: 10) {
                                ForEach(["system", "light", "dark"], id: \.self) { theme in
                                    Button(action: {
                                        withAnimation(.springy) { appState.appTheme = theme }
                                        showToastMsg("Theme changed to \(theme)")
                                    }) {
                                        VStack(spacing: 6) {
                                            Image(systemName: theme == "system" ? "circle.lefthalf.filled" : theme == "light" ? "sun.max.fill" : "moon.fill")
                                                .font(.system(size: 18))
                                                .foregroundColor(appState.appTheme == theme ? .white : .fbTextSecondary)
                                            Text(theme.capitalized)
                                                .font(FBFont.caption2())
                                                .foregroundColor(appState.appTheme == theme ? .white : .fbTextSecondary)
                                        }
                                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                                        .background(appState.appTheme == theme ? Color.fbPrimary : Color.fbSurface)
                                        .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .listRowBackground(Color.fbSurface)
                    }
                    
                    // Units
                    Section(header: Text("Preferences").font(FBFont.subheadline())) {
                        HStack {
                            Image(systemName: "ruler").foregroundColor(.fbSecondary).frame(width: 24)
                            Text("Unit System").font(FBFont.callout())
                            Spacer()
                            Picker("Units", selection: $appState.unitSystem) {
                                Text("Metric").tag("Metric")
                                Text("Imperial").tag("Imperial")
                            }
                            .pickerStyle(.menu)
                            .onChange(of: appState.unitSystem) { _ in showToastMsg("Units set to \(appState.unitSystem)") }
                        }
                        .listRowBackground(Color.fbSurface)
                    }
                    
                    // Notifications
                    Section(header: Text("Notifications").font(FBFont.subheadline())) {
                        HStack {
                            Image(systemName: "bell.fill").foregroundColor(.fbAccent).frame(width: 24)
                            Text("Enable Notifications").font(FBFont.callout())
                            Spacer()
                            Toggle("", isOn: $appState.notificationsEnabled)
                                .tint(.fbAccent)
                                .onChange(of: appState.notificationsEnabled) { enabled in
                                    if enabled {
                                        appState.requestNotificationPermission()
                                    } else {
                                        appState.cancelAllNotifications()
                                    }
                                    showToastMsg(enabled ? "Notifications enabled" : "Notifications disabled")
                                }
                        }
                        .listRowBackground(Color.fbSurface)
                        
                        HStack {
                            Image(systemName: "clock.fill").foregroundColor(.fbWarning).frame(width: 24)
                            Text("Task Reminders").font(FBFont.callout())
                            Spacer()
                            Toggle("", isOn: $appState.taskReminders)
                                .tint(.fbWarning)
                                .disabled(!appState.notificationsEnabled)
                                .onChange(of: appState.taskReminders) { _ in showToastMsg("Task reminders updated") }
                        }
                        .listRowBackground(Color.fbSurface)
                        
                        HStack {
                            Image(systemName: "shippingbox.fill").foregroundColor(.fbInfo).frame(width: 24)
                            Text("Material Delivery Alerts").font(FBFont.callout())
                            Spacer()
                            Toggle("", isOn: $appState.materialAlerts)
                                .tint(.fbInfo)
                                .disabled(!appState.notificationsEnabled)
                                .onChange(of: appState.materialAlerts) { _ in showToastMsg("Material alerts updated") }
                        }
                        .listRowBackground(Color.fbSurface)
                    }
                    
                    // Data
                    Section(header: Text("Data").font(FBFont.subheadline())) {
                        NavigationLink(destination: ActivityHistoryView()) {
                            HStack {
                                Image(systemName: "clock.arrow.circlepath").foregroundColor(.fbSecondary).frame(width: 24)
                                Text("Activity History").font(FBFont.callout())
                            }
                        }
                        .listRowBackground(Color.fbSurface)
                        
                        NavigationLink(destination: ToolsView()) {
                            HStack {
                                Image(systemName: "wrench.and.screwdriver.fill").foregroundColor(.fbAccentWarm).frame(width: 24)
                                Text("Manage Tools").font(FBFont.callout())
                            }
                        }
                        .listRowBackground(Color.fbSurface)
                        
                        Button(action: { showClearDataAlert = true }) {
                            HStack {
                                Image(systemName: "trash.fill").foregroundColor(.fbDanger).frame(width: 24)
                                Text("Clear All Data").font(FBFont.callout()).foregroundColor(.fbDanger)
                            }
                        }
                        .listRowBackground(Color.fbSurface)
                    }
                    
                    // Account
                    Section {
                        Button(action: { showLogoutAlert = true }) {
                            HStack {
                                Spacer()
                                Text("Log Out")
                                    .font(FBFont.headline())
                                    .foregroundColor(.fbDanger)
                                Spacer()
                            }
                        }
                        .listRowBackground(Color.fbSurface)
                    }
                    
                    Section {
                        VStack(spacing: 4) {
                            Text("Floor Builder")
                                .font(FBFont.caption()).foregroundColor(.fbTextMuted)
                            Text("Version 1.0.0 • Made with ❤️ for builders")
                                .font(FBFont.caption2()).foregroundColor(.fbTextMuted)
                        }
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.insetGrouped)
                
                if showToast {
                    VStack {
                        Spacer()
                        FBToast(message: notificationToastMessage, icon: "checkmark.circle.fill")
                            .padding(.bottom, 100)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showProfile) { ProfileView() }
            .alert("Log Out", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Log Out", role: .destructive) {
                    withAnimation(.springy) { appState.logout() }
                }
            } message: {
                Text("Are you sure you want to log out?")
            }
            .alert("Clear All Data", isPresented: $showClearDataAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    appState.projects = []
                    appState.activities = []
                    appState.saveProjects()
                    appState.saveActivities()
                    showToastMsg("All data cleared")
                }
            } message: {
                Text("This will delete all projects, floors, and tasks permanently.")
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func showToastMsg(_ message: String) {
        notificationToastMessage = message
        withAnimation(.springy) { showToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation(.springy) { showToast = false }
        }
    }
}

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var isEditing = false
    @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(LinearGradient.primaryGradient)
                                .frame(width: 100, height: 100)
                            Text(String(appState.currentUser?.name.prefix(1) ?? "U"))
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 30)
                        
                        VStack(spacing: 6) {
                            if isEditing {
                                FBTextField(title: "Name", placeholder: "Your name", text: $name, icon: "person.fill")
                                    .padding(.horizontal, 20)
                            } else {
                                Text(appState.currentUser?.name ?? "User")
                                    .font(FBFont.title2()).foregroundColor(.fbTextPrimary)
                            }
                            Text(appState.currentUser?.email ?? "")
                                .font(FBFont.callout()).foregroundColor(.fbTextSecondary)
                        }
                        
                        // Stats
                        HStack(spacing: 0) {
                            ProfileStat(value: "\(appState.projects.count)", label: "Projects")
                            Divider().frame(height: 40)
                            ProfileStat(value: "\(appState.totalCompletedFloors)", label: "Floors")
                            Divider().frame(height: 40)
                            ProfileStat(value: "\(appState.totalCompletedTasks)", label: "Tasks Done")
                        }
                        .fbCard().padding(.horizontal, 20)
                        
                        if isEditing {
                            FBPrimaryButton(title: "Save Changes", icon: "checkmark.circle.fill") {
                                if !name.trimmingCharacters(in: .whitespaces).isEmpty,
                                   let user = appState.currentUser {
                                    var updated = user; updated.name = name.trimmingCharacters(in: .whitespaces)
                                    appState.currentUser = updated; appState.saveUser(updated)
                                    isEditing = false
                                    withAnimation(.springy) { showSuccess = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { withAnimation(.springy) { showSuccess = false } }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        Color.clear.frame(height: 20)
                    }
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Profile updated!", icon: "checkmark.circle.fill").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Profile").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Close") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Cancel" : "Edit") {
                        if isEditing { isEditing = false }
                        else { name = appState.currentUser?.name ?? ""; isEditing = true }
                    }
                    .foregroundColor(.fbAccent)
                }
            }
        }
    }
}

struct ProfileStat: View {
    let value: String; let label: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(FBFont.title3()).foregroundColor(.fbTextPrimary)
            Text(label).font(FBFont.caption()).foregroundColor(.fbTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
    }
}
