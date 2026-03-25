import SwiftUI

// MARK: - Project Team View
struct ProjectTeamView: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    @State private var showAdd = false
    
    var currentProject: Project {
        appState.projects.first(where: { $0.id == project.id }) ?? project
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            if currentProject.teamMembers.isEmpty {
                FBEmptyState(icon: "person.2", title: "No Team Members", subtitle: "Add workers to this project.",
                             actionTitle: "+ Add Member", action: { showAdd = true })
            } else {
                List {
                    ForEach(currentProject.teamMembers) { member in
                        TeamMemberRow(member: member)
                            .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
                    }
                    .onDelete { appState.deleteTeamMember(at: $0, projectId: project.id) }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Team (\(currentProject.teamMembers.count))")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAdd = true }) { Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent) }
            }
        }
        .sheet(isPresented: $showAdd) { AddWorkerView(project: project) }
    }
}

struct TeamMemberRow: View {
    let member: TeamMember
    
    var roleColor: Color {
        switch member.role.lowercased() {
        case let r where r.contains("engineer") || r.contains("architect"): return .fbSecondary
        case let r where r.contains("foreman"): return .fbAccent
        case let r where r.contains("electric"): return .fbWarning
        case let r where r.contains("plumb"): return .fbInfo
        default: return .fbSuccess
        }
    }
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [roleColor, roleColor.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                Text(String(member.name.prefix(1)).uppercased())
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(member.name).font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                Text(member.role).font(FBFont.caption()).foregroundColor(roleColor)
            }
            Spacer()
            if !member.contact.isEmpty {
                Button(action: {
                    if let url = URL(string: "tel://\(member.contact.replacingOccurrences(of: " ", with: ""))") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.fbSuccess)
                        .padding(10)
                        .background(Color.fbSuccess.opacity(0.1))
                        .cornerRadius(10)
                }
            }
        }
        .padding(14).fbCard(cornerRadius: 12)
    }
}

struct AddWorkerView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let project: Project
    
    @State private var name = ""; @State private var role = "Mason"; @State private var contact = ""
    @State private var nameError = ""; @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Full Name", placeholder: "Worker's name", text: $name, icon: "person.fill", errorMessage: nameError)
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Role").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            Picker("Role", selection: $role) {
                                ForEach(TeamMember.roles, id: \.self) { Text($0).tag($0) }
                            }
                            .pickerStyle(.menu).padding(.horizontal, 14).padding(.vertical, 12)
                            .background(Color.fbSurface).cornerRadius(12)
                        }
                        
                        FBTextField(title: "Phone / Contact", placeholder: "+1 234 567 8900", text: $contact,
                                    icon: "phone.fill", keyboardType: .phonePad)
                        
                        FBPrimaryButton(title: "Add Team Member", icon: "person.fill.badge.plus") {
                            nameError = ""
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { nameError = "Name required"; return }
                            let member = TeamMember(name: name, role: role, contact: contact)
                            appState.addTeamMember(member, to: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Member added!", icon: "person.fill.badge.plus").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Add Team Member").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - Project Schedule
struct ProjectScheduleView: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    @State private var showAdd = false
    @State private var selectedMonth = Date()
    
    var currentProject: Project {
        appState.projects.first(where: { $0.id == project.id }) ?? project
    }
    
    var sortedEvents: [ScheduleEvent] {
        currentProject.schedule.sorted { $0.startDate < $1.startDate }
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            VStack(spacing: 0) {
                // Month selector
                HStack {
                    Button(action: { selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth }) {
                        Image(systemName: "chevron.left").foregroundColor(.fbSecondary)
                    }
                    Spacer()
                    Text(selectedMonth, formatter: monthFormatter)
                        .font(FBFont.headline()).foregroundColor(.fbTextPrimary)
                    Spacer()
                    Button(action: { selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth }) {
                        Image(systemName: "chevron.right").foregroundColor(.fbSecondary)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 14)
                .background(Color.fbSurface).fbShadow(radius: 4, y: 2, opacity: 0.05)
                
                if currentProject.schedule.isEmpty {
                    FBEmptyState(icon: "calendar.badge.plus", title: "No Events", subtitle: "Plan your construction schedule.",
                                 actionTitle: "+ Add Event", action: { showAdd = true })
                } else {
                    List {
                        ForEach(sortedEvents) { event in
                            ScheduleEventRow(event: event)
                                .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
                        }
                        .onDelete { appState.deleteScheduleEvent(at: $0, projectId: project.id) }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .navigationTitle("Schedule")
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { showAdd = true }) { Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent) } } }
        .sheet(isPresented: $showAdd) { AddScheduleEventView(project: project) }
    }
    
    var monthFormatter: DateFormatter {
        let f = DateFormatter(); f.dateFormat = "MMMM yyyy"; return f
    }
}

struct ScheduleEventRow: View {
    let event: ScheduleEvent
    
    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: event.color))
                .frame(width: 4, height: 54)
            VStack(alignment: .leading, spacing: 6) {
                Text(event.title).font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                Text(event.floorName).font(FBFont.caption()).foregroundColor(.fbTextSecondary)
                HStack(spacing: 4) {
                    Image(systemName: "calendar").font(.system(size: 11))
                    Text("\(event.startDate.formattedDate()) – \(event.endDate.formattedDate())")
                        .font(FBFont.caption())
                }
                .foregroundColor(.fbTextMuted)
            }
            Spacer()
        }
        .padding(14).fbCard(cornerRadius: 12)
    }
}

struct AddScheduleEventView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let project: Project
    
    @State private var title = ""; @State private var floorName = ""; @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(86400 * 7); @State private var titleError = ""; @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Event Title", placeholder: "e.g. Floor 3 Concrete", text: $title, icon: "calendar", errorMessage: titleError)
                        FBTextField(title: "Floor / Area", placeholder: "Which floor?", text: $floorName, icon: "building.2.fill")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Start Date").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            DatePicker("", selection: $startDate, displayedComponents: .date).datePickerStyle(.compact).labelsHidden()
                                .padding(.horizontal, 14).padding(.vertical, 10).background(Color.fbSurface).cornerRadius(12)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("End Date").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            DatePicker("", selection: $endDate, in: startDate..., displayedComponents: .date).datePickerStyle(.compact).labelsHidden()
                                .padding(.horizontal, 14).padding(.vertical, 10).background(Color.fbSurface).cornerRadius(12)
                        }
                        FBPrimaryButton(title: "Add Event", icon: "calendar.badge.plus") {
                            titleError = ""
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { titleError = "Title required"; return }
                            let event = ScheduleEvent(title: title, startDate: startDate, endDate: endDate, floorName: floorName)
                            appState.addScheduleEvent(event, to: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Event added!", icon: "calendar.badge.plus").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Add Event").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - All Project Tasks (cross-floor)
struct ProjectTasksView: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    
    var currentProject: Project { appState.projects.first(where: { $0.id == project.id }) ?? project }
    
    var allTasks: [(Task, Floor)] {
        currentProject.floors.flatMap { floor in floor.tasks.map { ($0, floor) } }
    }
    
    var openTasks: [(Task, Floor)] { allTasks.filter { !$0.0.isCompleted } }
    var doneTasks: [(Task, Floor)] { allTasks.filter { $0.0.isCompleted } }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            if allTasks.isEmpty {
                FBEmptyState(icon: "checklist", title: "No Tasks", subtitle: "Add tasks to your floors first.")
            } else {
                List {
                    if !openTasks.isEmpty {
                        Section(header: Text("Open (\(openTasks.count))").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)) {
                            ForEach(openTasks, id: \.0.id) { (task, floor) in
                                VStack(alignment: .leading, spacing: 0) {
                                    TaskRow(task: task) { appState.toggleTask(task.id, floorId: floor.id, projectId: project.id) }
                                    Text("Floor: \(floor.name)").font(FBFont.caption()).foregroundColor(.fbTextMuted).padding(.leading, 14).padding(.bottom, 6)
                                }
                                .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                            }
                        }
                    }
                    if !doneTasks.isEmpty {
                        Section(header: Text("Completed (\(doneTasks.count))").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)) {
                            ForEach(doneTasks, id: \.0.id) { (task, floor) in
                                TaskRow(task: task) { appState.toggleTask(task.id, floorId: floor.id, projectId: project.id) }
                                    .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("All Tasks")
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @EnvironmentObject var appState: AppState
    
    var upcomingTasks: [Task] {
        appState.projects
            .flatMap { $0.floors }
            .flatMap { $0.tasks }
            .filter { !$0.isCompleted }
            .sorted { $0.deadline < $1.deadline }
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            if upcomingTasks.isEmpty {
                FBEmptyState(icon: "bell.slash", title: "No Notifications", subtitle: "You're all caught up!")
            } else {
                List {
                    ForEach(upcomingTasks.prefix(20)) { task in
                        NotificationRow(task: task)
                            .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: 20, bottom: 5, trailing: 20))
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Notifications")
    }
}

struct NotificationRow: View {
    let task: Task
    
    var daysLeft: Int {
        max(0, Calendar.current.dateComponents([.day], from: Date(), to: task.deadline).day ?? 0)
    }
    
    var isOverdue: Bool { task.deadline < Date() }
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill((isOverdue ? Color.fbDanger : daysLeft <= 2 ? Color.fbWarning : Color.fbInfo).opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: isOverdue ? "exclamationmark.circle.fill" : "bell.fill")
                    .font(.system(size: 18))
                    .foregroundColor(isOverdue ? .fbDanger : daysLeft <= 2 ? .fbWarning : .fbInfo)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title).font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                Text(isOverdue ? "Overdue!" : daysLeft == 0 ? "Due today" : "\(daysLeft) days left")
                    .font(FBFont.caption())
                    .foregroundColor(isOverdue ? .fbDanger : daysLeft <= 2 ? .fbWarning : .fbTextSecondary)
            }
            Spacer()
            FBPriorityBadge(priority: task.priority)
        }
        .padding(14).fbCard(cornerRadius: 12)
    }
}

// MARK: - Activity History
struct ActivityHistoryView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            if appState.activities.isEmpty {
                FBEmptyState(icon: "clock.arrow.circlepath", title: "No Activity", subtitle: "Your actions will appear here.")
            } else {
                List {
                    ForEach(appState.activities) { activity in
                        HStack(spacing: 14) {
                            ZStack {
                                Circle().fill(activity.type.color.opacity(0.12)).frame(width: 40, height: 40)
                                Image(systemName: activity.type.icon).font(.system(size: 16)).foregroundColor(activity.type.color)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(activity.description).font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                                Text(activity.projectName).font(FBFont.caption()).foregroundColor(.fbSecondary)
                                Text(activity.timestamp.timeAgoString()).font(FBFont.caption()).foregroundColor(.fbTextMuted)
                            }
                            Spacer()
                        }
                        .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Activity History")
    }
}
