import SwiftUI
import Combine
import UserNotifications

class AppState: ObservableObject {
    // MARK: - Auth State
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: AppUser?
    
    // MARK: - Projects
    @Published var projects: [Project] = []
    @Published var activeProjectIndex: Int = 0
    
    // MARK: - Activities
    @Published var activities: [Activity] = []
    
    // MARK: - Tools
    @Published var tools: [BuildingTool] = BuildingTool.defaultTools
    
    // MARK: - Notifications
    @Published var pendingNotificationsCount: Int = 0
    
    // MARK: - Settings (persisted via UserDefaults directly)
    @AppStorage("appTheme") var appTheme: String = "system"
    @AppStorage("unitSystem") var unitSystem: String = "Metric"
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("taskReminders") var taskReminders: Bool = true
    @AppStorage("materialAlerts") var materialAlerts: Bool = true
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    
    private let projectsKey = "fb_projects"
    private let activitiesKey = "fb_activities"
    private let toolsKey = "fb_tools"
    private let userKey = "fb_user"
    
    var activeProject: Project? {
        guard !projects.isEmpty, activeProjectIndex < projects.count else { return nil }
        return projects[activeProjectIndex]
    }
    
    var colorSchemePreference: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark":  return .dark
        default:      return nil
        }
    }
    
    init() {
        loadData()
    }
    
    // MARK: - Project CRUD
    func addProject(_ project: Project) {
        projects.append(project)
        logActivity(.addedFloor, description: "Created project \"\(project.name)\"", projectName: project.name)
        saveProjects()
    }
    
    func deleteProject(at offsets: IndexSet) {
        projects.remove(atOffsets: offsets)
        if activeProjectIndex >= projects.count {
            activeProjectIndex = max(0, projects.count - 1)
        }
        saveProjects()
    }
    
    func updateProject(_ project: Project) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            projects[idx] = project
            saveProjects()
        }
    }
    
    func setActiveProject(_ project: Project) {
        if let idx = projects.firstIndex(where: { $0.id == project.id }) {
            activeProjectIndex = idx
        }
    }
    
    // MARK: - Floor CRUD
    func addFloor(_ floor: Floor, to projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        projects[pIdx].floors.append(floor)
        logActivity(.addedFloor, description: "Added \"\(floor.name)\"", projectName: projects[pIdx].name)
        saveProjects()
    }
    
    func updateFloor(_ floor: Floor, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        if let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floor.id }) {
            projects[pIdx].floors[fIdx] = floor
            saveProjects()
        }
    }
    
    func deleteFloor(at offsets: IndexSet, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        projects[pIdx].floors.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Room CRUD
    func addRoom(_ room: Room, to floorId: UUID, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].rooms.append(room)
        saveProjects()
    }
    
    func deleteRoom(at offsets: IndexSet, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].rooms.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Task CRUD
    func addTask(_ task: Task, to floorId: UUID, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].tasks.append(task)
        logActivity(.addedTask, description: "Added task \"\(task.title)\"", projectName: projects[pIdx].name)
        if taskReminders && notificationsEnabled {
            scheduleTaskNotification(task)
        }
        saveProjects()
    }
    
    func toggleTask(_ taskId: UUID, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }),
              let tIdx = projects[pIdx].floors[fIdx].tasks.firstIndex(where: { $0.id == taskId }) else { return }
        projects[pIdx].floors[fIdx].tasks[tIdx].isCompleted.toggle()
        let task = projects[pIdx].floors[fIdx].tasks[tIdx]
        if task.isCompleted {
            projects[pIdx].floors[fIdx].tasks[tIdx].completedAt = Date()
            logActivity(.completedTask, description: "Completed \"\(task.title)\"", projectName: projects[pIdx].name)
            cancelTaskNotification(taskId)
        }
        saveProjects()
    }
    
    func deleteTask(at offsets: IndexSet, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].tasks.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Material CRUD
    func addMaterial(_ material: Material, to floorId: UUID, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].materials.append(material)
        logActivity(.addedMaterial, description: "Added \"\(material.name)\"", projectName: projects[pIdx].name)
        saveProjects()
    }
    
    func toggleMaterialDelivery(_ materialId: UUID, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }),
              let mIdx = projects[pIdx].floors[fIdx].materials.firstIndex(where: { $0.id == materialId }) else { return }
        projects[pIdx].floors[fIdx].materials[mIdx].isDelivered.toggle()
        saveProjects()
    }
    
    func deleteMaterial(at offsets: IndexSet, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].materials.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Issue CRUD
    func addIssue(_ issue: Issue, to floorId: UUID, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].issues.append(issue)
        logActivity(.addedIssue, description: "Issue: \"\(issue.title)\"", projectName: projects[pIdx].name)
        saveProjects()
    }
    
    func toggleIssueResolved(_ issueId: UUID, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }),
              let iIdx = projects[pIdx].floors[fIdx].issues.firstIndex(where: { $0.id == issueId }) else { return }
        projects[pIdx].floors[fIdx].issues[iIdx].isResolved.toggle()
        let issue = projects[pIdx].floors[fIdx].issues[iIdx]
        if issue.isResolved {
            projects[pIdx].floors[fIdx].issues[iIdx].resolvedAt = Date()
            logActivity(.resolvedIssue, description: "Resolved \"\(issue.title)\"", projectName: projects[pIdx].name)
        }
        saveProjects()
    }
    
    func deleteIssue(at offsets: IndexSet, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].issues.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Photo CRUD
    func addPhoto(_ photo: Photo, to floorId: UUID, in projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].photos.append(photo)
        logActivity(.uploadedPhoto, description: "Photo in \"\(photo.roomName)\"", projectName: projects[pIdx].name)
        saveProjects()
    }
    
    func deletePhoto(at offsets: IndexSet, floorId: UUID, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }),
              let fIdx = projects[pIdx].floors.firstIndex(where: { $0.id == floorId }) else { return }
        projects[pIdx].floors[fIdx].photos.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Team Member CRUD
    func addTeamMember(_ member: TeamMember, to projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        projects[pIdx].teamMembers.append(member)
        logActivity(.addedMember, description: "Added \"\(member.name)\"", projectName: projects[pIdx].name)
        saveProjects()
    }
    
    func deleteTeamMember(at offsets: IndexSet, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        projects[pIdx].teamMembers.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Schedule Event CRUD
    func addScheduleEvent(_ event: ScheduleEvent, to projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        projects[pIdx].schedule.append(event)
        saveProjects()
    }
    
    func deleteScheduleEvent(at offsets: IndexSet, projectId: UUID) {
        guard let pIdx = projects.firstIndex(where: { $0.id == projectId }) else { return }
        projects[pIdx].schedule.remove(atOffsets: offsets)
        saveProjects()
    }
    
    // MARK: - Tool CRUD
    func updateTool(_ tool: BuildingTool) {
        if let idx = tools.firstIndex(where: { $0.id == tool.id }) {
            tools[idx] = tool
            saveTools()
        }
    }
    
    func addTool(_ tool: BuildingTool) {
        tools.append(tool)
        saveTools()
    }
    
    func deleteTool(at offsets: IndexSet) {
        tools.remove(atOffsets: offsets)
        saveTools()
    }
    
    func login(name: String, email: String) {
        let user = AppUser(name: name, email: email)
        currentUser = user
        isLoggedIn = true
        saveUser(user)
    }
    
    func logout() {
        isLoggedIn = false
        currentUser = nil
    }
    
    // MARK: - Notifications
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.notificationsEnabled = granted
            }
        }
    }
    
    func scheduleTaskNotification(_ task: Task) {
        let content = UNMutableNotificationContent()
        content.title = "Task Deadline"
        content.body = "\"\(task.title)\" is due today!"
        content.sound = .default
        
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: task.deadline)
        components.hour = 9
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: task.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
    
    func cancelTaskNotification(_ taskId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskId.uuidString])
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Activity
    func logActivity(_ type: Activity.ActivityType, description: String, projectName: String) {
        let activity = Activity(type: type, description: description, projectName: projectName)
        activities.insert(activity, at: 0)
        if activities.count > 100 { activities = Array(activities.prefix(100)) }
        saveActivities()
    }
    
    // MARK: - Persistence
    func saveProjects() {
        if let data = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(data, forKey: projectsKey)
        }
    }
    
    func saveActivities() {
        if let data = try? JSONEncoder().encode(activities) {
            UserDefaults.standard.set(data, forKey: activitiesKey)
        }
    }
    
    func saveTools() {
        if let data = try? JSONEncoder().encode(tools) {
            UserDefaults.standard.set(data, forKey: toolsKey)
        }
    }
    
    func saveUser(_ user: AppUser) {
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: userKey)
        }
    }
    
    func loadData() {
        if let data = UserDefaults.standard.data(forKey: projectsKey),
           let decoded = try? JSONDecoder().decode([Project].self, from: data) {
            projects = decoded
        }
        if let data = UserDefaults.standard.data(forKey: activitiesKey),
           let decoded = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = decoded
        }
        if let data = UserDefaults.standard.data(forKey: toolsKey),
           let decoded = try? JSONDecoder().decode([BuildingTool].self, from: data) {
            tools = decoded
        }
        if let data = UserDefaults.standard.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(AppUser.self, from: data) {
            currentUser = decoded
            isLoggedIn = true
        }
    }
    
    // MARK: - Reports
    var totalCompletedFloors: Int {
        projects.flatMap { $0.floors }.filter { $0.status == .completed }.count
    }
    
    var totalCompletedTasks: Int {
        projects.flatMap { $0.floors }.flatMap { $0.tasks }.filter { $0.isCompleted }.count
    }
    
    var totalOpenIssues: Int {
        projects.flatMap { $0.floors }.flatMap { $0.issues }.filter { !$0.isResolved }.count
    }
    
    var overallProgress: Double {
        guard !projects.isEmpty else { return 0 }
        return projects.map { $0.progress }.reduce(0, +) / Double(projects.count)
    }
}
