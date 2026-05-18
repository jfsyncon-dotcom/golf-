// MainTabView.swift
// GolfShot3D
// Root tab-based navigation

import SwiftUI

struct MainTabView: View {
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(CourseViewModel.self) private var courseVM

    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            CourseMapView()
                .tabItem {
                    Label("Course", systemImage: "map.fill")
                }
                .tag(0)

            ScorecardView()
                .tabItem {
                    Label("Scorecard", systemImage: "list.clipboard.fill")
                }
                .tag(1)

            ShotLogView()
                .tabItem {
                    Label("Shots", systemImage: "figure.golf")
                }
                .tag(2)

            CourseSelectionView()
                .tabItem {
                    Label("Courses", systemImage: "flag.fill")
                }
                .tag(3)
        }
        .tint(Color.green)
        .onChange(of: selectedTab) { _, newTab in
            if newTab == 0, let hole = roundVM.currentHole {
                locationVM.setTrackedHole(hole)
            }
        }
    }
}

// MARK: - Course Selection View

struct CourseSelectionView: View {
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(CourseViewModel.self) private var courseVM
    @Environment(LocationViewModel.self) private var locationVM
    @State private var showingStartRound = false
    @State private var selectedCourse: GolfCourse?

    var body: some View {
        NavigationStack {
            List {
                Section("Available Courses") {
                    ForEach(courseVM.availableCourses) { course in
                        CourseRowView(course: course, isSelected: courseVM.selectedCourse.id == course.id)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedCourse = course
                                courseVM.selectCourse(course)
                                showingStartRound = true
                            }
                    }
                }

                if let round = roundVM.currentRound, roundVM.isRoundActive {
                    Section("Current Round") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(round.course.name)
                                .font(.headline)
                            HStack {
                                Text("Hole \(roundVM.currentHoleNumber)")
                                Spacer()
                                Text(roundVM.totalScoreDisplay)
                                    .font(.title2.bold())
                                    .foregroundStyle(scoreColor(roundVM.scorecard))
                            }
                        }
                        .padding(.vertical, 4)

                        Button("End Round") {
                            roundVM.endRound()
                        }
                        .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("GolfShot3D")
            .sheet(isPresented: $showingStartRound) {
                if let course = selectedCourse {
                    StartRoundSheet(course: course)
                }
            }
        }
    }

    private func scoreColor(_ scores: [HoleScore]) -> Color {
        let total = scores.reduce(0) { $0 + ($1.strokes - $1.par) }
        if total < 0 { return .yellow }
        if total == 0 { return .green }
        return .red
    }
}

// MARK: - Course Row

struct CourseRowView: View {
    let course: GolfCourse
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(course.name)
                    .font(.headline)
                HStack {
                    Text(course.location)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Par \(course.totalPar) · \(course.totalYardage) yds")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 12) {
                    Label(String(format: "%.1f", course.courseRating), systemImage: "star")
                        .font(.caption2)
                    Label("\(course.slopeRating)", systemImage: "arrow.up.right")
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
            }
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Start Round Sheet

struct StartRoundSheet: View {
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(\.dismiss) private var dismiss

    let course: GolfCourse
    @State private var selectedTee: TeeType = .middle

    var body: some View {
        NavigationStack {
            Form {
                Section("Course") {
                    LabeledContent("Course", value: course.name)
                    LabeledContent("Location", value: course.location)
                    LabeledContent("Par", value: "\(course.totalPar)")
                    LabeledContent("Yardage", value: "\(course.totalYardage) yds")
                }

                Section("Tee Selection") {
                    Picker("Tees", selection: $selectedTee) {
                        ForEach(TeeType.allCases, id: \.self) { tee in
                            Text(tee.rawValue).tag(tee)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Button("Start Round") {
                        roundVM.startRound(course: course, teeType: selectedTee)
                        if let hole = roundVM.currentHole {
                            locationVM.startTracking(hole: hole)
                        }
                        dismiss()
                    }
                    .frame(maxWidth: .infinity)
                    .bold()
                    .foregroundStyle(.green)
                }
            }
            .navigationTitle("New Round")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    MainTabView()
        .environment(RoundViewModel())
        .environment(LocationViewModel())
        .environment(CourseViewModel())
}
