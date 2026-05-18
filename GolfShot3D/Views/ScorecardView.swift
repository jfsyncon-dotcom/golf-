// ScorecardView.swift
// GolfShot3D
// Full round scorecard with front/back nine and totals

import SwiftUI

struct ScorecardView: View {
    @Environment(RoundViewModel.self) private var roundVM

    var body: some View {
        NavigationStack {
            if roundVM.currentRound == nil {
                noRoundView
            } else {
                scorecardContent
            }
        }
    }

    // MARK: - No Round

    private var noRoundView: some View {
        ContentUnavailableView {
            Label("No Active Round", systemImage: "flag.slash")
        } description: {
            Text("Go to the Courses tab to start a new round.")
        }
        .navigationTitle("Scorecard")
    }

    // MARK: - Scorecard

    private var scorecardContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let round = roundVM.currentRound {
                    courseHeaderCard(round: round)
                    scorecardTable(scores: roundVM.frontNineScores, title: "Front Nine", nineIndex: 0)
                    scorecardTable(scores: roundVM.backNineScores, title: "Back Nine", nineIndex: 1)
                    totalsCard(round: round)
                    statsCard
                }
            }
            .padding()
        }
        .navigationTitle("Scorecard")
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Course Header

    private func courseHeaderCard(round: Round) -> some View {
        VStack(spacing: 8) {
            Text(round.course.name)
                .font(.title3.bold())
            HStack(spacing: 16) {
                Label(formatDate(round.date), systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label(round.teeType.rawValue + " Tees", systemImage: "flag")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 20) {
                statPill("Played", "\(round.holesPlayed)/18")
                statPill("Rating", String(format: "%.1f", round.course.courseRating))
                statPill("Slope", "\(round.course.slopeRating)")
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    // MARK: - Scorecard Table

    private func scorecardTable(scores: [HoleScore], title: String, nineIndex: Int) -> some View {
        VStack(spacing: 0) {
            // Title row
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.green.opacity(0.12))

            // Header row
            tableHeaderRow

            Divider()

            // Hole rows
            ForEach(scores) { score in
                HoleScoreRow(
                    score: score,
                    isCurrentHole: score.holeNumber == roundVM.currentHoleNumber,
                    onTap: { roundVM.goToHole(score.holeNumber) }
                )
                if score.holeNumber != scores.last?.holeNumber {
                    Divider().padding(.leading, 12)
                }
            }

            Divider()

            // Nine total row
            nineTotal(scores: scores, title: nineIndex == 0 ? "OUT" : "IN")
        }
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var tableHeaderRow: some View {
        HStack(spacing: 0) {
            Text("Hole").frame(width: 40).font(.caption.bold())
            Text("Par").frame(width: 36).font(.caption.bold())
            Spacer()
            Text("Score").frame(width: 50).font(.caption.bold())
            Text("±").frame(width: 36).font(.caption.bold())
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(.systemGray6))
    }

    private func nineTotal(scores: [HoleScore], title: String) -> some View {
        let totalStrokes = scores.reduce(0) { $0 + $1.strokes }
        let totalPar = scores.reduce(0) { $0 + $1.par }
        let diff = totalStrokes - totalPar

        return HStack(spacing: 0) {
            Text(title)
                .font(.caption.bold())
                .frame(width: 40)
            Text("\(totalPar)")
                .font(.caption.bold())
                .frame(width: 36)
            Spacer()
            Text(totalStrokes > 0 ? "\(totalStrokes)" : "-")
                .font(.caption.bold())
                .frame(width: 50)
            Text(totalStrokes > 0 ? diffString(diff) : "-")
                .font(.caption.bold())
                .foregroundStyle(diffColor(diff))
                .frame(width: 36)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
    }

    // MARK: - Totals

    private func totalsCard(round: Round) -> some View {
        HStack(spacing: 0) {
            totalBlock("Total", "\(round.totalStrokes)", .primary)
            Divider().frame(height: 44)
            totalBlock("Par", "\(round.totalPar)", .secondary)
            Divider().frame(height: 44)
            totalBlock(round.scoreVsPar >= 0 ? "+\(round.scoreVsPar)" : "\(round.scoreVsPar)",
                       round.scoreVsParDisplay,
                       scoreColor(round.scoreVsPar))
            Divider().frame(height: 44)
            totalBlock("Differential", String(format: "%.1f", round.handicapDifferential), .blue)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    private func totalBlock(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Stats

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Statistics")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                statCell("Eagles", "\(roundVM.eaglesCount)", .yellow)
                statCell("Birdies", "\(roundVM.birdiesCount)", .green)
                statCell("Pars", "\(roundVM.parsCount)", .primary)
                statCell("Bogeys", "\(roundVM.bogeyCount)", .orange)
                statCell("Doubles+", "\(roundVM.doubleBogeyPlusCount)", .red)
                statCell("Fairways", String(format: "%.0f%%", roundVM.fairwayHitPercentage), .blue)
                statCell("GIR", String(format: "%.0f%%", roundVM.girPercentage), .cyan)
                statCell("Putts/Hole", roundVM.averagePutts > 0 ? String(format: "%.1f", roundVM.averagePutts) : "-", .purple)
            }
        }
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    private func statCell(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 8))
    }

    private func statPill(_ label: String, _ value: String) -> some View {
        VStack(spacing: 1) {
            Text(value).font(.caption.bold())
            Text(label).font(.system(size: 9)).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color(.systemGray6), in: Capsule())
    }

    // MARK: - Helpers

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }

    private func diffString(_ diff: Int) -> String {
        if diff == 0 { return "E" }
        return diff > 0 ? "+\(diff)" : "\(diff)"
    }

    private func diffColor(_ diff: Int) -> Color {
        if diff < 0 { return .yellow }
        if diff == 0 { return .green }
        if diff == 1 { return .primary }
        return .red
    }

    private func scoreColor(_ diff: Int) -> Color {
        if diff < 0 { return .yellow }
        if diff == 0 { return .green }
        return .red
    }
}

// MARK: - Hole Score Row

struct HoleScoreRow: View {
    let score: HoleScore
    let isCurrentHole: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                // Hole number
                Text("\(score.holeNumber)")
                    .font(.caption.bold())
                    .foregroundStyle(isCurrentHole ? .white : .primary)
                    .frame(width: 40)
                    .background(isCurrentHole ? Color.green : .clear)
                    .clipShape(Rectangle())

                Text("\(score.par)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 36)

                Spacer()

                // Score display
                if score.strokes > 0 {
                    scoreBubble(score: score)
                } else {
                    Text("-")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(width: 50)
                }

                Text(score.strokes > 0 ? diffString(score.scoreRelativeToPar) : "-")
                    .font(.caption.bold())
                    .foregroundStyle(diffColor(score.scoreRelativeToPar))
                    .frame(width: 36)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isCurrentHole ? Color.green.opacity(0.08) : .clear)
        }
        .buttonStyle(.plain)
    }

    private func scoreBubble(score: HoleScore) -> some View {
        Text("\(score.strokes)")
            .font(.caption.bold())
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(bubbleColor(score), in: scoreShape(score))
            .frame(width: 50)
    }

    private func bubbleColor(_ score: HoleScore) -> Color {
        switch score.scoreRelativeToPar {
        case ..<(-1): return .yellow
        case -1:      return .yellow
        case 0:       return .green
        case 1:       return Color(.systemGray3)
        case 2:       return .red
        default:      return Color(red: 0.7, green: 0, blue: 0)
        }
    }

    private func scoreShape(_ score: HoleScore) -> AnyShape {
        // Eagle and better = double circle (use circle), birdie = circle, par+ = rounded square
        switch score.scoreRelativeToPar {
        case ..<0: return AnyShape(Circle())
        case 0:    return AnyShape(RoundedRectangle(cornerRadius: 4))
        default:   return AnyShape(RoundedRectangle(cornerRadius: 4))
        }
    }

    private func diffString(_ diff: Int) -> String {
        if diff == 0 { return "E" }
        return diff > 0 ? "+\(diff)" : "\(diff)"
    }

    private func diffColor(_ diff: Int) -> Color {
        if diff < 0 { return .yellow }
        if diff == 0 { return .green }
        if diff == 1 { return .secondary }
        return .red
    }
}

#Preview {
    let vm = RoundViewModel()
    vm.startRound(course: CourseDataService.augustaNational)
    return ScorecardView()
        .environment(vm)
}
