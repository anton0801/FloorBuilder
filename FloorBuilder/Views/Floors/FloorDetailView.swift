import SwiftUI

// MARK: - Floor Detail
struct FloorDetailView: View {
    @EnvironmentObject var appState: AppState
    let floor: Floor
    let project: Project
    @State private var selectedTab = 0
    
    var currentFloor: Floor {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        return p.floors.first(where: { $0.id == floor.id }) ?? floor
    }
    
    let tabs = ["Rooms", "Tasks", "Materials", "Issues", "Photos"]
    let tabIcons = ["square.grid.2x2", "checklist", "shippingbox", "exclamationmark.triangle", "photo"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Floor header
            ZStack {
                LinearGradient.primaryGradient
                VStack(spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(currentFloor.name)
                                .font(FBFont.title2())
                                .foregroundColor(.white)
                            Text("Level \(currentFloor.levelNumber)")
                                .font(FBFont.caption())
                                .foregroundColor(Color.white.opacity(0.7))
                        }
                        Spacer()
                        FBStatusBadge(status: currentFloor.status)
                    }
                    
                    FBProgressBar(progress: currentFloor.progress, height: 6, color: .fbAccent)
                    
                    HStack(spacing: 20) {
                        Label("\(currentFloor.rooms.count) Rooms", systemImage: "square.grid.2x2.fill")
                        Label("\(currentFloor.tasks.filter { !$0.isCompleted }.count) Tasks", systemImage: "clock.fill")
                        Label("\(currentFloor.issues.filter { !$0.isResolved }.count) Issues", systemImage: "exclamationmark.circle.fill")
                    }
                    .font(FBFont.caption())
                    .foregroundColor(Color.white.opacity(0.7))
                }
                .padding(20)
            }
            
            // Tab bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(0..<tabs.count, id: \.self) { i in
                        Button(action: { withAnimation(.springy) { selectedTab = i } }) {
                            VStack(spacing: 4) {
                                HStack(spacing: 6) {
                                    Image(systemName: tabIcons[i])
                                        .font(.system(size: 13))
                                    Text(tabs[i])
                                        .font(FBFont.callout())
                                }
                                .foregroundColor(selectedTab == i ? .fbAccent : .fbTextSecondary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                
                                Rectangle()
                                    .fill(selectedTab == i ? Color.fbAccent : Color.clear)
                                    .frame(height: 2)
                            }
                        }
                    }
                }
            }
            .background(Color.fbSurface)
            
            // Tab content
            TabView(selection: $selectedTab) {
                RoomsView(floor: currentFloor, project: project).tag(0)
                FloorTasksView(floor: currentFloor, project: project).tag(1)
                FloorMaterialsView(floor: currentFloor, project: project).tag(2)
                FloorIssuesView(floor: currentFloor, project: project).tag(3)
                FloorPhotosView(floor: currentFloor, project: project).tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .ignoresSafeArea(edges: .top)
        .background(Color.fbBg)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("")
    }
}

// MARK: - Rooms View
struct RoomsView: View {
    @EnvironmentObject var appState: AppState
    let floor: Floor
    let project: Project
    @State private var showAdd = false
    
    var currentFloor: Floor {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        return p.floors.first(where: { $0.id == floor.id }) ?? floor
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            
            if currentFloor.rooms.isEmpty {
                FBEmptyState(icon: "square.grid.2x2", title: "No Rooms", subtitle: "Add rooms to this floor.",
                             actionTitle: "+ Add Room", action: { showAdd = true })
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(currentFloor.rooms) { room in
                            RoomCard(room: room)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAdd = true }) {
                    Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent)
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            CreateRoomView(floor: floor, project: project)
        }
    }
}

struct RoomCard: View {
    let room: Room
    
    var roomIcon: String {
        switch room.type.lowercased() {
        case let t where t.contains("kitchen"): return "fork.knife"
        case let t where t.contains("bath"): return "shower"
        case let t where t.contains("bed"): return "bed.double.fill"
        case let t where t.contains("office"): return "desktopcomputer"
        case let t where t.contains("garage"): return "car.fill"
        case let t where t.contains("balcony"): return "wind"
        default: return "square.fill"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.fbSecondary.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: roomIcon)
                    .font(.system(size: 20))
                    .foregroundColor(.fbSecondary)
            }
            
            Text(room.name)
                .font(FBFont.callout())
                .foregroundColor(.fbTextPrimary)
            
            Text(room.type)
                .font(FBFont.caption())
                .foregroundColor(.fbTextSecondary)
            
            Label(String(format: "%.1f m²", room.area), systemImage: "ruler")
                .font(FBFont.caption())
                .foregroundColor(.fbTextMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .fbCard(cornerRadius: 14)
    }
}

struct CreateRoomView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let floor: Floor
    let project: Project
    
    @State private var name = ""
    @State private var type = "Living Room"
    @State private var area = ""
    @State private var nameError = ""
    @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Room Name", placeholder: "e.g. Master Bedroom", text: $name,
                                    icon: "square.fill", errorMessage: nameError)
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Room Type")
                                .font(FBFont.subheadline())
                                .foregroundColor(.fbTextSecondary)
                            Picker("Type", selection: $type) {
                                ForEach(Room.roomTypes, id: \.self) { t in Text(t).tag(t) }
                            }
                            .pickerStyle(.menu)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color.fbSurface)
                            .cornerRadius(12)
                        }
                        
                        FBTextField(title: "Area (m²)", placeholder: "e.g. 25.5", text: $area,
                                    icon: "ruler", keyboardType: .decimalPad)
                        
                        FBPrimaryButton(title: "Add Room", icon: "plus.circle.fill") {
                            nameError = ""
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { nameError = "Name required"; return }
                            let room = Room(name: name, type: type, area: Double(area) ?? 0)
                            appState.addRoom(room, to: floor.id, in: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess {
                    VStack { Spacer(); FBToast(message: "Room added!", icon: "checkmark.circle.fill").padding(.bottom, 40) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Add Room").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - Floor Tasks View
struct FloorTasksView: View {
    @EnvironmentObject var appState: AppState
    let floor: Floor
    let project: Project
    @State private var showAdd = false
    @State private var filter: TaskFilter = .all
    
    enum TaskFilter: String, CaseIterable { case all = "All", open = "Open", done = "Done" }
    
    var currentFloor: Floor {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        return p.floors.first(where: { $0.id == floor.id }) ?? floor
    }
    
    var filteredTasks: [Task] {
        switch filter {
        case .all:  return currentFloor.tasks
        case .open: return currentFloor.tasks.filter { !$0.isCompleted }
        case .done: return currentFloor.tasks.filter { $0.isCompleted }
        }
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            VStack(spacing: 0) {
                // Filter chips
                HStack(spacing: 10) {
                    ForEach(TaskFilter.allCases, id: \.self) { f in
                        Button(action: { withAnimation(.quick) { filter = f } }) {
                            Text(f.rawValue)
                                .font(FBFont.subheadline())
                                .foregroundColor(filter == f ? .white : .fbTextSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(filter == f ? Color.fbAccent : Color.fbSurface)
                                .cornerRadius(8)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                
                if filteredTasks.isEmpty {
                    FBEmptyState(icon: "checklist", title: "No Tasks", subtitle: "Add tasks for this floor.",
                                 actionTitle: "+ Add Task", action: { showAdd = true })
                } else {
                    List {
                        ForEach(filteredTasks) { task in
                            TaskRow(task: task) {
                                appState.toggleTask(task.id, floorId: floor.id, projectId: project.id)
                            }
                            .listRowBackground(Color.fbBg)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                        }
                        .onDelete { offsets in
                            let taskIds = filteredTasks.map { $0.id }
                            let toDelete = offsets.map { taskIds[$0] }
                            let floorTaskIndices = IndexSet(toDelete.compactMap { id in currentFloor.tasks.firstIndex(where: { $0.id == id }) })
                            appState.deleteTask(at: floorTaskIndices, floorId: floor.id, projectId: project.id)
                        }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAdd = true }) {
                    Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent)
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            CreateTaskView(floor: floor, project: project)
        }
    }
}

struct TaskRow: View {
    let task: Task
    let onToggle: () -> Void
    @State private var checkScale: CGFloat = 1
    
    var body: some View {
        HStack(spacing: 14) {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { checkScale = 1.3 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.springy) { checkScale = 1.0 }
                    onToggle()
                }
            }) {
                ZStack {
                    Circle()
                        .stroke(task.isCompleted ? Color.fbSuccess : Color.fbTextMuted.opacity(0.4), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    if task.isCompleted {
                        Circle().fill(Color.fbSuccess).frame(width: 28, height: 28)
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .scaleEffect(checkScale)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(FBFont.callout())
                    .foregroundColor(task.isCompleted ? .fbTextMuted : .fbTextPrimary)
                    .strikethrough(task.isCompleted)
                HStack(spacing: 8) {
                    if !task.roomName.isEmpty {
                        Label(task.roomName, systemImage: "mappin")
                            .font(FBFont.caption())
                            .foregroundColor(.fbTextSecondary)
                    }
                    Label(task.deadline.formattedDate(), systemImage: "calendar")
                        .font(FBFont.caption())
                        .foregroundColor(.fbTextSecondary)
                }
            }
            
            Spacer()
            FBPriorityBadge(priority: task.priority)
        }
        .padding(14)
        .fbCard(cornerRadius: 12)
        .opacity(task.isCompleted ? 0.7 : 1)
    }
}

struct CreateTaskView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let floor: Floor
    let project: Project
    
    @State private var title = ""
    @State private var roomName = ""
    @State private var deadline = Date().addingTimeInterval(86400 * 7)
    @State private var priority = Task.Priority.medium
    @State private var notes = ""
    @State private var titleError = ""
    @State private var showSuccess = false
    
    var roomNames: [String] {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        let f = p.floors.first(where: { $0.id == floor.id }) ?? floor
        return f.rooms.map { $0.name }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Task Title", placeholder: "e.g. Install windows", text: $title,
                                    icon: "pencil", errorMessage: titleError)
                        
                        FBTextField(title: "Room (Optional)", placeholder: "Which room?", text: $roomName, icon: "mappin")
                        
                        if !roomNames.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(roomNames, id: \.self) { r in
                                        Button(action: { roomName = r }) {
                                            Text(r)
                                                .font(FBFont.caption())
                                                .foregroundColor(roomName == r ? .white : .fbTextSecondary)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(roomName == r ? Color.fbAccent : Color.fbSurface)
                                                .cornerRadius(8)
                                        }
                                    }
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Deadline")
                                .font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            DatePicker("", selection: $deadline, displayedComponents: .date)
                                .datePickerStyle(.compact).labelsHidden()
                                .padding(.horizontal, 14).padding(.vertical, 10)
                                .background(Color.fbSurface).cornerRadius(12)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Priority").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            HStack(spacing: 10) {
                                ForEach(Task.Priority.allCases, id: \.self) { p in
                                    Button(action: { withAnimation(.quick) { priority = p } }) {
                                        Text(p.rawValue)
                                            .font(FBFont.subheadline())
                                            .foregroundColor(priority == p ? .white : p.rawValue.priorityColor)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(priority == p ? p.rawValue.priorityColor : p.rawValue.priorityColor.opacity(0.1))
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        
                        FBTextArea(title: "Notes (Optional)", placeholder: "Additional details...", text: $notes)
                        
                        FBPrimaryButton(title: "Add Task", icon: "plus.circle.fill") {
                            titleError = ""
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { titleError = "Title required"; return }
                            let task = Task(title: title, roomName: roomName, deadline: deadline, priority: priority, notes: notes)
                            appState.addTask(task, to: floor.id, in: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess {
                    VStack { Spacer(); FBToast(message: "Task added!", icon: "checkmark.circle.fill").padding(.bottom, 40) }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Add Task").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - Floor Materials
struct FloorMaterialsView: View {
    @EnvironmentObject var appState: AppState
    let floor: Floor
    let project: Project
    @State private var showAdd = false
    
    var currentFloor: Floor {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        return p.floors.first(where: { $0.id == floor.id }) ?? floor
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            if currentFloor.materials.isEmpty {
                FBEmptyState(icon: "shippingbox", title: "No Materials", subtitle: "Track materials for this floor.",
                             actionTitle: "+ Add Material", action: { showAdd = true })
            } else {
                List {
                    ForEach(currentFloor.materials) { material in
                        MaterialRow(material: material) {
                            appState.toggleMaterialDelivery(material.id, floorId: floor.id, projectId: project.id)
                        }
                        .listRowBackground(Color.fbBg)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                    }
                    .onDelete { offsets in
                        let ids = currentFloor.materials.map { $0.id }
                        let toDelete = offsets.map { ids[$0] }
                        let indices = IndexSet(toDelete.compactMap { id in currentFloor.materials.firstIndex(where: { $0.id == id }) })
                        appState.deleteMaterial(at: indices, floorId: floor.id, projectId: project.id)
                    }
                }
                .listStyle(.plain)
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAdd = true }) { Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent) }
            }
        }
        .sheet(isPresented: $showAdd) { AddMaterialView(floor: floor, project: project) }
    }
}

struct MaterialRow: View {
    let material: Material
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(material.isDelivered ? Color.fbSuccess.opacity(0.12) : Color.fbWarning.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: material.isDelivered ? "checkmark.circle.fill" : "shippingbox.fill")
                    .font(.system(size: 18))
                    .foregroundColor(material.isDelivered ? .fbSuccess : .fbWarning)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(material.name)
                    .font(FBFont.callout()).foregroundColor(.fbTextPrimary)
                HStack(spacing: 8) {
                    Text(String(format: "%.1f %@", material.quantity, material.unit))
                        .font(FBFont.caption()).foregroundColor(.fbTextSecondary)
                    if !material.supplier.isEmpty {
                        Text("•").foregroundColor(.fbTextMuted)
                        Text(material.supplier).font(FBFont.caption()).foregroundColor(.fbTextSecondary)
                    }
                }
            }
            
            Spacer()
            
            Button(action: onToggle) {
                Text(material.isDelivered ? "Delivered" : "Pending")
                    .font(FBFont.caption2())
                    .foregroundColor(material.isDelivered ? .fbSuccess : .fbWarning)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background((material.isDelivered ? Color.fbSuccess : Color.fbWarning).opacity(0.1))
                    .cornerRadius(6)
            }
        }
        .padding(14).fbCard(cornerRadius: 12)
    }
}

struct AddMaterialView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let floor: Floor; let project: Project
    
    @State private var name = ""; @State private var quantity = ""; @State private var unit = "kg"; @State private var supplier = ""
    @State private var nameError = ""; @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Material Name", placeholder: "e.g. Concrete", text: $name, icon: "shippingbox.fill", errorMessage: nameError)
                        HStack(spacing: 12) {
                            FBTextField(title: "Quantity", placeholder: "100", text: $quantity, icon: "number", keyboardType: .decimalPad)
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Unit").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                                Picker("Unit", selection: $unit) {
                                    ForEach(Material.units, id: \.self) { Text($0).tag($0) }
                                }
                                .pickerStyle(.menu)
                                .padding(.horizontal, 14).padding(.vertical, 12)
                                .background(Color.fbSurface).cornerRadius(12)
                            }
                            .frame(width: 100)
                        }
                        FBTextField(title: "Supplier (Optional)", placeholder: "Supplier name", text: $supplier, icon: "building.fill")
                        FBPrimaryButton(title: "Add Material", icon: "plus.circle.fill") {
                            nameError = ""
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { nameError = "Name required"; return }
                            let m = Material(name: name, quantity: Double(quantity) ?? 0, unit: unit, supplier: supplier)
                            appState.addMaterial(m, to: floor.id, in: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Material added!", icon: "checkmark.circle.fill").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Add Material").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - Floor Issues
struct FloorIssuesView: View {
    @EnvironmentObject var appState: AppState
    let floor: Floor; let project: Project
    @State private var showAdd = false
    
    var currentFloor: Floor {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        return p.floors.first(where: { $0.id == floor.id }) ?? floor
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            if currentFloor.issues.isEmpty {
                FBEmptyState(icon: "checkmark.shield", title: "No Issues", subtitle: "Great! No issues reported for this floor.",
                             actionTitle: "+ Report Issue", action: { showAdd = true })
            } else {
                List {
                    ForEach(currentFloor.issues) { issue in
                        IssueRow(issue: issue) {
                            appState.toggleIssueResolved(issue.id, floorId: floor.id, projectId: project.id)
                        }
                        .listRowBackground(Color.fbBg).listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
                    }
                    .onDelete { offsets in
                        let ids = currentFloor.issues.map { $0.id }
                        let toDelete = offsets.map { ids[$0] }
                        let indices = IndexSet(toDelete.compactMap { id in currentFloor.issues.firstIndex(where: { $0.id == id }) })
                        appState.deleteIssue(at: indices, floorId: floor.id, projectId: project.id)
                    }
                }
                .listStyle(.plain)
            }
        }
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { showAdd = true }) { Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent) } } }
        .sheet(isPresented: $showAdd) { CreateIssueView(floor: floor, project: project) }
    }
}

struct IssueRow: View {
    let issue: Issue; let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(issue.isResolved ? Color.fbSuccess.opacity(0.12) : issue.priority.rawValue.priorityColor.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: issue.isResolved ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.system(size: 18))
                    .foregroundColor(issue.isResolved ? .fbSuccess : issue.priority.rawValue.priorityColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(issue.title).font(FBFont.callout()).foregroundColor(.fbTextPrimary).strikethrough(issue.isResolved)
                if !issue.description.isEmpty { Text(issue.description).font(FBFont.caption()).foregroundColor(.fbTextSecondary).lineLimit(1) }
                if !issue.roomName.isEmpty { Label(issue.roomName, systemImage: "mappin").font(FBFont.caption()).foregroundColor(.fbTextSecondary) }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                FBPriorityBadge(priority: issue.priority)
                Button(action: onToggle) {
                    Text(issue.isResolved ? "Resolved" : "Resolve")
                        .font(FBFont.caption2())
                        .foregroundColor(issue.isResolved ? .fbSuccess : .fbSecondary)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background((issue.isResolved ? Color.fbSuccess : Color.fbSecondary).opacity(0.1))
                        .cornerRadius(6)
                }
            }
        }
        .padding(14).fbCard(cornerRadius: 12)
    }
}

struct CreateIssueView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let floor: Floor; let project: Project
    
    @State private var title = ""; @State private var roomName = ""; @State private var description = ""
    @State private var priority = Task.Priority.medium; @State private var titleError = ""; @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        FBTextField(title: "Issue Title", placeholder: "e.g. Crack in wall", text: $title, icon: "exclamationmark.triangle.fill", errorMessage: titleError)
                        FBTextField(title: "Room (Optional)", placeholder: "Which room?", text: $roomName, icon: "mappin")
                        FBTextArea(title: "Description", placeholder: "Describe the issue...", text: $description)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Priority").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            HStack(spacing: 10) {
                                ForEach(Task.Priority.allCases, id: \.self) { p in
                                    Button(action: { withAnimation(.quick) { priority = p } }) {
                                        Text(p.rawValue).font(FBFont.subheadline())
                                            .foregroundColor(priority == p ? .white : p.rawValue.priorityColor)
                                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                                            .background(priority == p ? p.rawValue.priorityColor : p.rawValue.priorityColor.opacity(0.1))
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        FBPrimaryButton(title: "Report Issue", icon: "exclamationmark.triangle.fill", action: {
                            titleError = ""
                            guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { titleError = "Title required"; return }
                            let issue = Issue(title: title, roomName: roomName, description: description, priority: priority)
                            appState.addIssue(issue, to: floor.id, in: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }, style: .danger)
                    }
                    .padding(20)
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Issue reported!", icon: "exclamationmark.triangle.fill").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Report Issue").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
        }
    }
}

// MARK: - Floor Photos
struct FloorPhotosView: View {
    @EnvironmentObject var appState: AppState
    let floor: Floor; let project: Project
    @State private var showAdd = false; @State private var selectedCategory = Photo.PhotoCategory.inProgress
    
    var currentFloor: Floor {
        let p = appState.projects.first(where: { $0.id == project.id }) ?? project
        return p.floors.first(where: { $0.id == floor.id }) ?? floor
    }
    
    var filteredPhotos: [Photo] { currentFloor.photos.filter { $0.category == selectedCategory } }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    ForEach(Photo.PhotoCategory.allCases, id: \.self) { cat in
                        Button(action: { withAnimation(.quick) { selectedCategory = cat } }) {
                            Text(cat.rawValue).font(FBFont.subheadline())
                                .foregroundColor(selectedCategory == cat ? .white : .fbTextSecondary)
                                .padding(.horizontal, 14).padding(.vertical, 7)
                                .background(selectedCategory == cat ? Color.fbAccent : Color.fbSurface).cornerRadius(8)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.vertical, 12)
                
                if filteredPhotos.isEmpty {
                    FBEmptyState(icon: "photo.on.rectangle", title: "No Photos", subtitle: "Add photos for the \(selectedCategory.rawValue) stage.",
                                 actionTitle: "+ Add Photo", action: { showAdd = true })
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(filteredPhotos) { photo in
                                PhotoCard(photo: photo)
                            }
                        }
                        .padding(20)
                    }
                }
            }
        }
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { showAdd = true }) { Image(systemName: "plus.circle.fill").foregroundColor(.fbAccent) } } }
        .sheet(isPresented: $showAdd) { AddPhotoView(floor: floor, project: project, defaultCategory: selectedCategory) }
    }
}

struct PhotoCard: View {
    let photo: Photo
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let data = photo.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable().scaledToFill()
                    .frame(height: 120).clipped().cornerRadius(10)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(Color.fbTextMuted.opacity(0.1)).frame(height: 120)
                    Image(systemName: "photo").font(.system(size: 32)).foregroundColor(.fbTextMuted)
                }
            }
            Text(photo.description.isEmpty ? "No description" : photo.description)
                .font(FBFont.caption()).foregroundColor(.fbTextSecondary).lineLimit(2)
            Label(photo.roomName, systemImage: "mappin")
                .font(FBFont.caption2()).foregroundColor(.fbTextMuted)
        }
        .padding(10).fbCard(cornerRadius: 12)
    }
}

struct AddPhotoView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    let floor: Floor; let project: Project; let defaultCategory: Photo.PhotoCategory
    
    @State private var roomName = ""; @State private var description = ""; @State private var category: Photo.PhotoCategory
    @State private var showImagePicker = false; @State private var selectedImage: UIImage?; @State private var showSuccess = false
    
    init(floor: Floor, project: Project, defaultCategory: Photo.PhotoCategory) {
        self.floor = floor; self.project = project; self.defaultCategory = defaultCategory
        _category = State(initialValue: defaultCategory)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        Button(action: { showImagePicker = true }) {
                            ZStack {
                                if let img = selectedImage {
                                    Image(uiImage: img).resizable().scaledToFill()
                                        .frame(height: 200).clipped().cornerRadius(14)
                                } else {
                                    RoundedRectangle(cornerRadius: 14).fill(Color.fbSurface).frame(height: 200)
                                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.fbTextMuted.opacity(0.2), lineWidth: 1.5))
                                    VStack(spacing: 8) {
                                        Image(systemName: "camera.fill").font(.system(size: 32)).foregroundColor(.fbAccent)
                                        Text("Tap to add photo").font(FBFont.callout()).foregroundColor(.fbTextSecondary)
                                    }
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category").font(FBFont.subheadline()).foregroundColor(.fbTextSecondary)
                            HStack(spacing: 10) {
                                ForEach(Photo.PhotoCategory.allCases, id: \.self) { cat in
                                    Button(action: { withAnimation(.quick) { category = cat } }) {
                                        Text(cat.rawValue).font(FBFont.subheadline())
                                            .foregroundColor(category == cat ? .white : .fbTextSecondary)
                                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                                            .background(category == cat ? Color.fbAccent : Color.fbSurface).cornerRadius(10)
                                    }
                                }
                            }
                        }
                        
                        FBTextField(title: "Room", placeholder: "Which room?", text: $roomName, icon: "mappin")
                        FBTextArea(title: "Description", placeholder: "What does this photo show?", text: $description)
                        
                        FBPrimaryButton(title: "Add Photo", icon: "photo.fill") {
                            let imageData = selectedImage?.jpegData(compressionQuality: 0.7)
                            let photo = Photo(roomName: roomName, description: description, category: category, imageData: imageData)
                            appState.addPhoto(photo, to: floor.id, in: project.id)
                            withAnimation(.springy) { showSuccess = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { presentationMode.wrappedValue.dismiss() }
                        }
                    }
                    .padding(20)
                }
                if showSuccess { VStack { Spacer(); FBToast(message: "Photo added!", icon: "photo.fill").padding(.bottom, 40) }.transition(.move(edge: .bottom).combined(with: .opacity)) }
            }
            .navigationTitle("Add Photo").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { presentationMode.wrappedValue.dismiss() }.foregroundColor(.fbSecondary) } }
            .sheet(isPresented: $showImagePicker) { ImagePicker(image: $selectedImage) }
        }
    }
}
