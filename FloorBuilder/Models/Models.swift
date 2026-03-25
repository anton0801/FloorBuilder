import Foundation
import SwiftUI

// MARK: - Project
struct Project: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var buildingType: String
    var floorsNumber: Int
    var startDate: Date
    var floors: [Floor] = []
    var teamMembers: [TeamMember] = []
    var schedule: [ScheduleEvent] = []
    var createdAt: Date = Date()
    
    var progress: Double {
        guard !floors.isEmpty else { return 0 }
        let completed = floors.filter { $0.status == .completed }.count
        return Double(completed) / Double(floors.count)
    }
    
    var openTasksCount: Int {
        floors.flatMap { $0.tasks }.filter { !$0.isCompleted }.count
    }
    
    var totalTasksCount: Int {
        floors.flatMap { $0.tasks }.count
    }
    
    static let buildingTypes = ["Residential", "Commercial", "Industrial", "Mixed-Use", "Office", "Retail", "Warehouse"]
}

// MARK: - Floor
struct Floor: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var levelNumber: Int
    var notes: String = ""
    var rooms: [Room] = []
    var tasks: [Task] = []
    var materials: [Material] = []
    var issues: [Issue] = []
    var photos: [Photo] = []
    var createdAt: Date = Date()
    
    var status: FloorStatus {
        if tasks.isEmpty { return .pending }
        let completedTasks = tasks.filter { $0.isCompleted }.count
        if completedTasks == tasks.count { return .completed }
        if completedTasks > 0 { return .inProgress }
        return .pending
    }
    
    var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(tasks.filter { $0.isCompleted }.count) / Double(tasks.count)
    }
}

enum FloorStatus: String, Codable, CaseIterable {
    case pending    = "Pending"
    case inProgress = "In Progress"
    case completed  = "Completed"
    
    var color: Color {
        switch self {
        case .pending:    return .floorPending
        case .inProgress: return .floorInProgress
        case .completed:  return .floorCompleted
        }
    }
    
    var icon: String {
        switch self {
        case .pending:    return "circle"
        case .inProgress: return "clock.fill"
        case .completed:  return "checkmark.circle.fill"
        }
    }
}

// MARK: - Room
struct Room: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var type: String
    var area: Double
    var createdAt: Date = Date()
    
    static let roomTypes = ["Living Room", "Bedroom", "Kitchen", "Bathroom", "Office", "Hall", "Storage", "Garage", "Balcony", "Other"]
}

// MARK: - Task
struct Task: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var roomName: String
    var deadline: Date
    var priority: Priority
    var isCompleted: Bool = false
    var notes: String = ""
    var createdAt: Date = Date()
    var completedAt: Date?
    
    enum Priority: String, Codable, CaseIterable {
        case high   = "High"
        case medium = "Medium"
        case low    = "Low"
    }
}

// MARK: - Material
struct Material: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var quantity: Double
    var unit: String
    var supplier: String
    var isDelivered: Bool = false
    var createdAt: Date = Date()
    
    static let units = ["kg", "ton", "m²", "m³", "pcs", "m", "bags", "boxes", "rolls"]
}

// MARK: - Issue
struct Issue: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var roomName: String
    var description: String
    var priority: Task.Priority
    var isResolved: Bool = false
    var createdAt: Date = Date()
    var resolvedAt: Date?
}

// MARK: - Photo
struct Photo: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var roomName: String
    var description: String
    var category: PhotoCategory
    var imageData: Data?
    var createdAt: Date = Date()
    
    enum PhotoCategory: String, Codable, CaseIterable {
        case before     = "Before"
        case inProgress = "In Progress"
        case completed  = "Completed"
    }
}

// MARK: - Team Member
struct TeamMember: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var role: String
    var contact: String
    var createdAt: Date = Date()
    
    static let roles = ["Foreman", "Mason", "Electrician", "Plumber", "Carpenter", "Painter", "Welder", "Engineer", "Architect", "Inspector"]
}

// MARK: - Schedule Event
struct ScheduleEvent: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var startDate: Date
    var endDate: Date
    var floorName: String
    var color: String = "#2D6A9F"
    var createdAt: Date = Date()
}

// MARK: - Activity
struct Activity: Identifiable, Codable {
    var id: UUID = UUID()
    var type: ActivityType
    var description: String
    var timestamp: Date = Date()
    var projectName: String
    
    enum ActivityType: String, Codable {
        case addedTask      = "Added task"
        case completedTask  = "Completed task"
        case addedFloor     = "Added floor"
        case completedFloor = "Completed floor"
        case uploadedPhoto  = "Uploaded photo"
        case addedMaterial  = "Added material"
        case resolvedIssue  = "Resolved issue"
        case addedIssue     = "Reported issue"
        case addedMember    = "Added team member"
        
        var icon: String {
            switch self {
            case .addedTask:      return "plus.circle.fill"
            case .completedTask:  return "checkmark.circle.fill"
            case .addedFloor:     return "building.2.fill"
            case .completedFloor: return "star.fill"
            case .uploadedPhoto:  return "photo.fill"
            case .addedMaterial:  return "shippingbox.fill"
            case .resolvedIssue:  return "wrench.fill"
            case .addedIssue:     return "exclamationmark.triangle.fill"
            case .addedMember:    return "person.fill.badge.plus"
            }
        }
        
        var color: Color {
            switch self {
            case .addedTask:      return .fbInfo
            case .completedTask:  return .fbSuccess
            case .addedFloor:     return .fbSecondary
            case .completedFloor: return .fbAccent
            case .uploadedPhoto:  return .fbAccentWarm
            case .addedMaterial:  return .floorRoof
            case .resolvedIssue:  return .fbSuccess
            case .addedIssue:     return .fbDanger
            case .addedMember:    return .fbSecondary
            }
        }
    }
}

// MARK: - Tool
struct BuildingTool: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var category: String
    var isAvailable: Bool = true
    var notes: String = ""
    
    static let defaultTools: [BuildingTool] = [
        BuildingTool(name: "Hammer", category: "Hand Tools"),
        BuildingTool(name: "Drill", category: "Power Tools"),
        BuildingTool(name: "Circular Saw", category: "Power Tools"),
        BuildingTool(name: "Concrete Mixer", category: "Heavy Equipment"),
        BuildingTool(name: "Level", category: "Measuring"),
        BuildingTool(name: "Tape Measure", category: "Measuring"),
        BuildingTool(name: "Scaffolding", category: "Safety"),
        BuildingTool(name: "Angle Grinder", category: "Power Tools"),
        BuildingTool(name: "Welding Machine", category: "Heavy Equipment"),
        BuildingTool(name: "Compressor", category: "Heavy Equipment"),
    ]
}

// MARK: - User
struct AppUser: Codable {
    var name: String
    var email: String
    var createdAt: Date = Date()
}
