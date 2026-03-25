import SwiftUI

// MARK: - Building Overview (Visual Tower)
struct BuildingOverviewView: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    @State private var showAddFloor = false
    @State private var selectedFloor: Floor?
    @State private var showFloorDetail = false
    
    var currentProject: Project {
        appState.projects.first(where: { $0.id == project.id }) ?? project
    }
    
    var sortedFloors: [Floor] {
        currentProject.floors.sorted { $0.levelNumber > $1.levelNumber }
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Project Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(currentProject.name)
                                .font(FBFont.title3())
                                .foregroundColor(.fbTextPrimary)
                            Text("\(currentProject.floors.count) floors • \(Int(currentProject.progress * 100))% done")
                                .font(FBFont.caption())
                                .foregroundColor(.fbTextSecondary)
                        }
                        Spacer()
                        FBProgressBar(progress: currentProject.progress, height: 6)
                            .frame(width: 80)
                    }
                    .padding(.horizontal, 20)
                    
                    if currentProject.floors.isEmpty {
                        VStack(spacing: 24) {
                            // Empty building silhouette
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.fbTextMuted.opacity(0.06))
                                    .frame(width: 100, height: 160)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.fbTextMuted.opacity(0.1), lineWidth: 1.5))
                                Text("?")
                                    .font(.system(size: 48))
                                    .foregroundColor(.fbTextMuted.opacity(0.4))
                            }
                            
                            FBEmptyState(
                                icon: "building.2.crop.circle",
                                title: "No Floors Added",
                                subtitle: "Add floors to build your virtual building and track progress.",
                                actionTitle: "+ Add Floor",
                                action: { showAddFloor = true }
                            )
                        }
                        .padding(.top, 20)
                    } else {
                        // Building Tower visualization
                        VStack(spacing: 0) {
                            // Roof indicator
                            HStack {
                                Spacer()
                                ZStack {
                                    // Roof triangle
                                    Triangle()
                                        .fill(Color.floorRoof.opacity(0.8))
                                        .frame(width: 120, height: 40)
                                    Text("ROOF")
                                        .font(FBFont.caption2())
                                        .foregroundColor(.white)
                                        .offset(y: 8)
                                }
                                Spacer()
                            }
                            
                            // Floor cards stacked (visual tower)
                            VStack(spacing: 3) {
                                ForEach(sortedFloors) { floor in
                                    FloorTowerCard(floor: floor)
                                        .onTapGesture {
                                            selectedFloor = floor
                                            showFloorDetail = true
                                        }
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            // Ground
                            Rectangle()
                                .fill(Color.fbPrimary.opacity(0.6))
                                .frame(height: 12)
                                .cornerRadius(4)
                                .padding(.horizontal, 16)
                                .padding(.top, 2)
                            
                            Rectangle()
                                .fill(Color.fbPrimary.opacity(0.3))
                                .frame(height: 6)
                                .cornerRadius(3)
                                .padding(.horizontal, 10)
                        }
                        .padding(.vertical, 20)
                        
                        // Floor List below tower
                        VStack(alignment: .leading, spacing: 12) {
                            FBSectionHeader(title: "Floor Details",
                                            actionTitle: "+ Add Floor",
                                            action: { showAddFloor = true })
                                .padding(.horizontal, 20)
                            
                            VStack(spacing: 10) {
                                ForEach(sortedFloors) { floor in
                                    NavigationLink(destination: FloorDetailView(floor: floor, project: currentProject)) {
                                        FloorListRow(floor: floor)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        
                        Color.clear.frame(height: 20)
                    }
                }
                .padding(.top, 16)
            }
        }
        .navigationTitle("Building")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddFloor = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.fbAccent)
                        .font(.system(size: 22))
                }
            }
        }
        .sheet(isPresented: $showAddFloor) {
            AddFloorView(project: currentProject)
        }
        .background(
            NavigationLink(
                destination: selectedFloor.map { FloorDetailView(floor: $0, project: currentProject) },
                isActive: $showFloorDetail
            ) { EmptyView() }
        )
    }
}

// MARK: - Floor Tower Card (Visual building layer)
struct FloorTowerCard: View {
    let floor: Floor
    @State private var appear = false
    
    var body: some View {
        HStack(spacing: 0) {
            // Level number
            Text("\(floor.levelNumber)")
                .font(FBFont.caption2())
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 28)
            
            // Floor body
            ZStack {
                // Main floor block
                RoundedRectangle(cornerRadius: 6)
                    .fill(floor.status.color.opacity(0.85))
                
                // Window pattern
                HStack(spacing: 6) {
                    ForEach(0..<min(floor.rooms.count + 2, 6), id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.3))
                            .frame(width: 16, height: 20)
                    }
                }
                
                // Progress overlay
                if floor.status == .inProgress {
                    HStack {
                        Rectangle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: CGFloat(floor.progress) * 200)
                        Spacer(minLength: 0)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                
                // Floor name
                HStack {
                    Text(floor.name)
                        .font(FBFont.caption2())
                        .foregroundColor(.white)
                        .padding(.leading, 8)
                    Spacer()
                    
                    if floor.status == .completed {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .padding(.trailing, 8)
                    } else if floor.status == .inProgress {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .padding(.trailing, 8)
                    }
                }
            }
            .frame(height: 40)
        }
        .scaleEffect(appear ? 1 : 0.8)
        .opacity(appear ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                appear = true
            }
        }
    }
}

// MARK: - Floor List Row
struct FloorListRow: View {
    let floor: Floor
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(floor.status.color.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: floor.status.icon)
                    .font(.system(size: 18))
                    .foregroundColor(floor.status.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(floor.name)
                    .font(FBFont.callout())
                    .foregroundColor(.fbTextPrimary)
                HStack(spacing: 8) {
                    Text("\(floor.rooms.count) rooms")
                    Text("•")
                    Text("\(floor.tasks.filter { !$0.isCompleted }.count) tasks")
                }
                .font(FBFont.caption())
                .foregroundColor(.fbTextSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                FBStatusBadge(status: floor.status)
                FBProgressBar(progress: floor.progress, height: 4)
                    .frame(width: 60)
            }
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.fbTextMuted)
        }
        .padding(14)
        .fbCard(cornerRadius: 12)
    }
}

// MARK: - Floors List
struct FloorsListView: View {
    @EnvironmentObject var appState: AppState
    let project: Project
    @State private var showAddFloor = false
    
    var currentProject: Project {
        appState.projects.first(where: { $0.id == project.id }) ?? project
    }
    
    var sortedFloors: [Floor] {
        currentProject.floors.sorted { $0.levelNumber > $1.levelNumber }
    }
    
    var body: some View {
        ZStack {
            Color.fbBg.ignoresSafeArea()
            
            if currentProject.floors.isEmpty {
                FBEmptyState(icon: "building.2", title: "No Floors", subtitle: "Add floors to your building project.",
                             actionTitle: "+ Add Floor", action: { showAddFloor = true })
            } else {
                List {
                    ForEach(sortedFloors) { floor in
                        NavigationLink(destination: FloorDetailView(floor: floor, project: currentProject)) {
                            FloorListRow(floor: floor)
                                .padding(.vertical, 2)
                        }
                        .listRowBackground(Color.fbBg)
                        .listRowSeparator(.hidden)
                    }
                    .onDelete { offsets in
                        let sortedIds = sortedFloors.map { $0.id }
                        let toDelete = offsets.map { sortedIds[$0] }
                        let projectFloorIndices = IndexSet(toDelete.compactMap {
                            id in currentProject.floors.firstIndex(where: { $0.id == id })
                        })
                        appState.deleteFloor(at: projectFloorIndices, in: project.id)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Floors (\(currentProject.floors.count))")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddFloor = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.fbAccent)
                }
            }
        }
        .sheet(isPresented: $showAddFloor) {
            AddFloorView(project: currentProject)
        }
    }
}

// MARK: - Add Floor View
struct AddFloorView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.presentationMode) var presentationMode
    
    let project: Project
    
    @State private var floorName = ""
    @State private var levelNumber = 1
    @State private var notes = ""
    @State private var nameError = ""
    @State private var showSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.fbBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 20) {
                            FBTextField(title: "Floor Name", placeholder: "e.g. Floor 5, Penthouse, Ground",
                                        text: $floorName, icon: "building.2.fill", errorMessage: nameError)
                            
                            // Level Number Stepper
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Level Number")
                                    .font(FBFont.subheadline())
                                    .foregroundColor(.fbTextSecondary)
                                
                                HStack {
                                    Button(action: { if levelNumber > -5 { levelNumber -= 1 } }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: 28))
                                            .foregroundColor(.fbSecondary)
                                    }
                                    Spacer()
                                    VStack(spacing: 2) {
                                        Text(levelNumber < 0 ? "B\(abs(levelNumber))" : "\(levelNumber)")
                                            .font(.system(size: 36, weight: .bold, design: .rounded))
                                            .foregroundColor(.fbPrimary)
                                        Text(levelNumber < 0 ? "basement" : levelNumber == 0 ? "ground" : "level")
                                            .font(FBFont.caption())
                                            .foregroundColor(.fbTextSecondary)
                                    }
                                    Spacer()
                                    Button(action: { if levelNumber < 100 { levelNumber += 1 } }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 28))
                                            .foregroundColor(.fbAccent)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)
                                .background(Color.fbSurface)
                                .cornerRadius(12)
                            }
                            
                            FBTextArea(title: "Notes (Optional)", placeholder: "Any specific details about this floor...", text: $notes)
                        }
                        .padding(.horizontal, 20)
                        
                        FBPrimaryButton(title: "Add Floor", icon: "plus.circle.fill") {
                            handleAdd()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 24)
                }
                
                if showSuccess {
                    VStack {
                        Spacer()
                        FBToast(message: "Floor added!", icon: "checkmark.circle.fill")
                            .padding(.bottom, 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Add Floor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { presentationMode.wrappedValue.dismiss() }
                        .foregroundColor(.fbSecondary)
                }
            }
        }
    }
    
    func handleAdd() {
        nameError = ""
        guard !floorName.trimmingCharacters(in: .whitespaces).isEmpty else {
            nameError = "Floor name is required"
            return
        }
        
        let floor = Floor(name: floorName.trimmingCharacters(in: .whitespaces), levelNumber: levelNumber, notes: notes)
        appState.addFloor(floor, to: project.id)
        
        withAnimation(.springy) { showSuccess = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Triangle Shape for Roof
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
