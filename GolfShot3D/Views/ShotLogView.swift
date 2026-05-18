// ShotLogView.swift
// GolfShot3D
// Shot history list showing all shots in the current round

import SwiftUI

struct ShotLogView: View {
    @Environment(RoundViewModel.self) private var roundVM

    @State private var filterHole: Int? = nil
    @State private var filterClub: GolfClub? = nil
    @State private var showingFilters = false

    var body: some View {
        NavigationStack {
            Group {
                if roundVM.currentRound == nil || allShots.isEmpty {
                    emptyState
                } else {
                    shotList
                }
            }
            .navigationTitle("Shot Log")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingFilters.toggle()
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle\(hasActiveFilter ? ".fill" : "")")
                            .foregroundStyle(hasActiveFilter ? .green : .primary)
                    }
                }
                if hasActiveFilter {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Clear") {
                            filterHole = nil
                            filterClub = nil
                        }
                        .font(.caption)
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                ShotFiltersSheet(filterHole: $filterHole, filterClub: $filterClub)
                    .presentationDetents([.medium])
            }
        }
    }

    // MARK: - Shot Data

    private var allShots: [Shot] {
        (roundVM.currentRound?.holeScores ?? []).flatMap { $0.shots }
    }

    private var filteredShots: [Shot] {
        allShots.filter { shot in
            let holeMatch = filterHole == nil || shot.holeNumber == filterHole
            let clubMatch = filterClub == nil || shot.club == filterClub
            return holeMatch && clubMatch
        }
    }

    private var groupedShots: [(Int, [Shot])] {
        let dict = Dictionary(grouping: filteredShots) { $0.holeNumber }
        return dict.sorted { $0.key < $1.key }
    }

    private var hasActiveFilter: Bool {
        filterHole != nil || filterClub != nil
    }

    // MARK: - Shot List

    private var shotList: some View {
        List {
            ForEach(groupedShots, id: \.0) { holeNumber, shots in
                Section {
                    ForEach(shots) { shot in
                        ShotRow(shot: shot)
                    }
                } header: {
                    holeSectionHeader(holeNumber: holeNumber, shots: shots)
                }
            }

            Section {
                shotSummaryRow
            }
        }
        .listStyle(.insetGrouped)
    }

    private func holeSectionHeader(holeNumber: Int, shots: [Shot]) -> some View {
        HStack {
            Text("Hole \(holeNumber)")
                .font(.subheadline.bold())
            if let hole = roundVM.currentRound?.course.holes.first(where: { $0.number == holeNumber }) {
                Text("Par \(hole.par)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(shots.count) shot\(shots.count != 1 ? "s" : "")")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var shotSummaryRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Total Shots Logged")
                    .font(.subheadline.bold())
                Text("\(allShots.count) shots across \(groupedShots.count) holes")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let avgDist = averageDistance {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.0f yds", avgDist))
                        .font(.subheadline.bold())
                        .foregroundStyle(.green)
                    Text("Avg distance")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var averageDistance: Double? {
        let shots = allShots.filter { $0.totalDistance > 0 && $0.club != .putter }
        guard !shots.isEmpty else { return nil }
        return shots.reduce(0) { $0 + $1.totalDistance } / Double(shots.count)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Shots Logged", systemImage: "figure.golf")
        } description: {
            Text("Tap on the course map while in a round to log your shots.")
        }
    }
}

// MARK: - Shot Row

struct ShotRow: View {
    let shot: Shot

    var body: some View {
        HStack(spacing: 12) {
            // Shot number badge
            Text("\(shot.shotNumber)")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Color.green, in: Circle())

            // Club + distance
            VStack(alignment: .leading, spacing: 2) {
                Text(shot.club.rawValue)
                    .font(.subheadline.bold())
                HStack(spacing: 6) {
                    Text(shot.resultDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if shot.totalDistance > 0 {
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(shot.displayDistance)
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }
            }

            Spacer()

            // Time + club short name
            VStack(alignment: .trailing, spacing: 2) {
                Text(shot.club.shortName)
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.systemGray5), in: Capsule())
                Text(formatTime(shot.timestamp))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func formatTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: date)
    }
}

// MARK: - Club Distance Stats

struct ClubDistanceStats: View {
    let shots: [Shot]

    private struct ClubStats {
        let club: GolfClub
        let count: Int
        let avgDistance: Double
        let maxDistance: Double
    }

    private var stats: [ClubStats] {
        let grouped = Dictionary(grouping: shots.filter { $0.totalDistance > 0 }) { $0.club }
        return grouped.map { club, clubShots in
            let distances = clubShots.map { $0.totalDistance }
            return ClubStats(
                club: club,
                count: clubShots.count,
                avgDistance: distances.reduce(0, +) / Double(distances.count),
                maxDistance: distances.max() ?? 0
            )
        }
        .sorted { $0.avgDistance > $1.avgDistance }
    }

    var body: some View {
        if stats.isEmpty {
            Text("No distance data yet")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else {
            VStack(spacing: 6) {
                ForEach(stats, id: \.club) { stat in
                    HStack {
                        Text(stat.club.shortName)
                            .font(.caption.bold())
                            .frame(width: 34, alignment: .leading)
                        Text("\(stat.count)x")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 28)
                        Text(String(format: "%.0f yds avg", stat.avgDistance))
                            .font(.caption)
                        Spacer()
                        Text(String(format: "Max %.0f", stat.maxDistance))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - Filters Sheet

struct ShotFiltersSheet: View {
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(\.dismiss) private var dismiss
    @Binding var filterHole: Int?
    @Binding var filterClub: GolfClub?

    var body: some View {
        NavigationStack {
            Form {
                Section("Filter by Hole") {
                    Picker("Hole", selection: $filterHole) {
                        Text("All Holes").tag(Int?.none)
                        ForEach(1...18, id: \.self) { hole in
                            Text("Hole \(hole)").tag(Int?.some(hole))
                        }
                    }
                }

                Section("Filter by Club") {
                    Picker("Club", selection: $filterClub) {
                        Text("All Clubs").tag(GolfClub?.none)
                        ForEach(GolfClub.allCases) { club in
                            Text(club.rawValue).tag(GolfClub?.some(club))
                        }
                    }
                }

                Section {
                    Button("Clear Filters") {
                        filterHole = nil
                        filterClub = nil
                        dismiss()
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    let vm = RoundViewModel()
    vm.startRound(course: CourseDataService.augustaNational)
    return ShotLogView()
        .environment(vm)
}
