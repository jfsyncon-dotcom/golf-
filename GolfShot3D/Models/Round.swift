// Round.swift
// GolfShot3D

import Foundation

/// A complete round of golf
struct Round: Identifiable, Codable {
    let id: UUID
    let date: Date
    let course: GolfCourse
    var holeScores: [HoleScore]
    var weather: WeatherCondition?
    var teeType: TeeType
    var notes: String

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        course: GolfCourse,
        teeType: TeeType = .championship
    ) {
        self.id = id
        self.date = date
        self.course = course
        self.teeType = teeType
        self.holeScores = course.holes.map { hole in
            HoleScore(holeNumber: hole.number, par: hole.par)
        }
        self.notes = ""
    }

    var totalStrokes: Int {
        holeScores.reduce(0) { $0 + $1.strokes }
    }

    var totalPar: Int {
        holeScores.reduce(0) { $0 + $1.par }
    }

    var scoreVsPar: Int {
        totalStrokes - totalPar
    }

    var scoreVsParDisplay: String {
        let diff = scoreVsPar
        if diff == 0 { return "E" }
        return diff > 0 ? "+\(diff)" : "\(diff)"
    }

    var frontNineStrokes: Int {
        holeScores.prefix(9).reduce(0) { $0 + $1.strokes }
    }

    var backNineStrokes: Int {
        holeScores.dropFirst(9).reduce(0) { $0 + $1.strokes }
    }

    var frontNinePar: Int {
        holeScores.prefix(9).reduce(0) { $0 + $1.par }
    }

    var backNinePar: Int {
        holeScores.dropFirst(9).reduce(0) { $0 + $1.par }
    }

    /// USGA Handicap Differential: (Score - Course Rating) * 113 / Slope Rating
    var handicapDifferential: Double {
        let adjusted = Double(totalStrokes) - course.courseRating
        return adjusted * 113.0 / Double(course.slopeRating)
    }

    var isComplete: Bool {
        holeScores.allSatisfy { $0.strokes > 0 }
    }

    var holesPlayed: Int {
        holeScores.filter { $0.strokes > 0 }.count
    }
}

/// Score for a single hole
struct HoleScore: Identifiable, Codable {
    let id: UUID
    let holeNumber: Int
    let par: Int
    var strokes: Int
    var shots: [Shot]
    var putts: Int
    var fairwayHit: Bool?
    var greenInRegulation: Bool?
    var penaltyStrokes: Int

    init(
        id: UUID = UUID(),
        holeNumber: Int,
        par: Int,
        strokes: Int = 0,
        shots: [Shot] = [],
        putts: Int = 0,
        fairwayHit: Bool? = nil,
        greenInRegulation: Bool? = nil,
        penaltyStrokes: Int = 0
    ) {
        self.id = id
        self.holeNumber = holeNumber
        self.par = par
        self.strokes = strokes
        self.shots = shots
        self.putts = putts
        self.fairwayHit = fairwayHit
        self.greenInRegulation = greenInRegulation
        self.penaltyStrokes = penaltyStrokes
    }

    var scoreRelativeToPar: Int { strokes - par }

    var scoreName: String {
        guard strokes > 0 else { return "-" }
        switch scoreRelativeToPar {
        case ..<(-2): return "Albatross"
        case -2:      return "Eagle"
        case -1:      return "Birdie"
        case 0:       return "Par"
        case 1:       return "Bogey"
        case 2:       return "Double"
        case 3:       return "Triple"
        default:      return "+\(scoreRelativeToPar)"
        }
    }

    var scoreColor: String {
        guard strokes > 0 else { return "gray" }
        switch scoreRelativeToPar {
        case ..<0:  return "yellow"   // Under par
        case 0:     return "green"
        case 1:     return "white"
        case 2:     return "red"
        default:    return "darkRed"
        }
    }

    mutating func addShot(_ shot: Shot) {
        shots.append(shot)
        strokes = shots.count
    }

    mutating func removeLastShot() {
        guard !shots.isEmpty else { return }
        shots.removeLast()
        strokes = shots.count
    }
}

enum TeeType: String, Codable, CaseIterable {
    case championship = "Championship"
    case back         = "Back"
    case middle       = "Middle"
    case forward      = "Forward"
    case ladies       = "Ladies"
}
