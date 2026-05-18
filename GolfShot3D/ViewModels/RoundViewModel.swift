// RoundViewModel.swift
// GolfShot3D
// Main game state: tracks current round, hole, shots, and scoring

import Foundation
import CoreLocation
import Observation

@Observable
final class RoundViewModel {

    // MARK: - Observable State

    var currentRound: Round?
    var currentHoleIndex: Int = 0
    var isRoundActive: Bool = false
    var showingClubSelector: Bool = false
    var showingShotLog: Bool = false
    var pendingShotLocation: GolfCoordinate?
    var lastAnimatedShot: Shot?
    var shouldAnimateShot: Bool = false

    // MARK: - Derived State

    var currentHole: GolfHole? {
        guard let round = currentRound, currentHoleIndex < round.course.holes.count else { return nil }
        return round.course.holes[currentHoleIndex]
    }

    var currentHoleScore: HoleScore? {
        guard let round = currentRound, currentHoleIndex < round.holeScores.count else { return nil }
        return round.holeScores[currentHoleIndex]
    }

    var currentHoleShots: [Shot] {
        currentHoleScore?.shots ?? []
    }

    var currentStrokeCount: Int {
        currentHoleScore?.strokes ?? 0
    }

    var totalScoreDisplay: String {
        guard let round = currentRound else { return "E" }
        return round.scoreVsParDisplay
    }

    var currentHolePar: Int {
        currentHole?.par ?? 4
    }

    var currentHoleNumber: Int {
        (currentHole?.number ?? 1)
    }

    var isOnFrontNine: Bool { currentHoleIndex < 9 }

    var holesRemaining: Int {
        guard let round = currentRound else { return 18 }
        return round.course.holes.count - currentHoleIndex
    }

    // MARK: - Round Management

    func startRound(course: GolfCourse, teeType: TeeType = .middle) {
        let round = Round(course: course, teeType: teeType)
        currentRound = round
        currentHoleIndex = 0
        isRoundActive = true
        lastAnimatedShot = nil
        shouldAnimateShot = false
    }

    func endRound() {
        isRoundActive = false
    }

    func resumeRound(_ round: Round) {
        currentRound = round
        // Find the last hole with shots
        let lastPlayed = round.holeScores.lastIndex { $0.strokes > 0 } ?? 0
        currentHoleIndex = min(lastPlayed + 1, round.holeScores.count - 1)
        isRoundActive = true
    }

    // MARK: - Hole Navigation

    func nextHole() {
        guard let round = currentRound else { return }
        if currentHoleIndex < round.course.holes.count - 1 {
            currentHoleIndex += 1
        }
    }

    func previousHole() {
        if currentHoleIndex > 0 {
            currentHoleIndex -= 1
        }
    }

    func goToHole(_ number: Int) {
        guard let round = currentRound else { return }
        let index = number - 1
        if index >= 0 && index < round.course.holes.count {
            currentHoleIndex = index
        }
    }

    // MARK: - Shot Management

    /// Add a shot using the specified club from the given location
    @discardableResult
    func addShot(club: GolfClub, fromLocation: GolfCoordinate) -> Shot? {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return nil }

        let shotNumber = round.holeScores[currentHoleIndex].shots.count + 1
        let estimatedDistance = Double(club.averageDistance)

        let shot = Shot(
            club: club,
            startCoordinate: fromLocation,
            carryDistance: estimatedDistance,
            totalDistance: estimatedDistance * 1.05,
            shotNumber: shotNumber,
            holeNumber: currentHoleNumber
        )

        round.holeScores[currentHoleIndex].addShot(shot)
        currentRound = round

        // Trigger animation
        lastAnimatedShot = shot
        shouldAnimateShot = true

        return shot
    }

    /// Record a shot with a known end location (after moving to ball position)
    @discardableResult
    func addShotWithEndLocation(
        club: GolfClub,
        from startLocation: GolfCoordinate,
        to endLocation: GolfCoordinate
    ) -> Shot? {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return nil }

        let carryDistance = DistanceCalculator.distanceInYards(from: startLocation, to: endLocation)
        let shotNumber = round.holeScores[currentHoleIndex].shots.count + 1

        var shot = Shot(
            club: club,
            startCoordinate: startLocation,
            endCoordinate: endLocation,
            carryDistance: carryDistance,
            totalDistance: carryDistance * 1.05,
            shotNumber: shotNumber,
            holeNumber: currentHoleNumber
        )
        shot = Shot(
            id: shot.id,
            timestamp: shot.timestamp,
            club: club,
            startCoordinate: startLocation,
            endCoordinate: endLocation,
            carryDistance: carryDistance,
            totalDistance: carryDistance * 1.05,
            shotNumber: shotNumber,
            holeNumber: currentHoleNumber
        )

        round.holeScores[currentHoleIndex].addShot(shot)
        currentRound = round
        lastAnimatedShot = shot
        shouldAnimateShot = true
        return shot
    }

    func removeLastShot() {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return }
        round.holeScores[currentHoleIndex].removeLastShot()
        currentRound = round
        lastAnimatedShot = nil
    }

    // MARK: - Manual Score Entry

    func setStrokes(for holeIndex: Int, strokes: Int) {
        guard var round = currentRound, holeIndex < round.holeScores.count else { return }
        round.holeScores[holeIndex].strokes = strokes
        currentRound = round
    }

    func setStrokes(strokes: Int) {
        setStrokes(for: currentHoleIndex, strokes: strokes)
    }

    func incrementStrokes() {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return }
        round.holeScores[currentHoleIndex].strokes += 1
        currentRound = round
    }

    func decrementStrokes() {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return }
        if round.holeScores[currentHoleIndex].strokes > 0 {
            round.holeScores[currentHoleIndex].strokes -= 1
        }
        currentRound = round
    }

    func setPutts(_ putts: Int) {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return }
        round.holeScores[currentHoleIndex].putts = putts
        currentRound = round
    }

    func setFairwayHit(_ hit: Bool?) {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return }
        round.holeScores[currentHoleIndex].fairwayHit = hit
        currentRound = round
    }

    func setGreenInRegulation(_ gir: Bool?) {
        guard var round = currentRound, currentHoleIndex < round.holeScores.count else { return }
        round.holeScores[currentHoleIndex].greenInRegulation = gir
        currentRound = round
    }

    // MARK: - Score Analysis

    var scorecard: [HoleScore] {
        currentRound?.holeScores ?? []
    }

    var frontNineScores: [HoleScore] {
        Array(scorecard.prefix(9))
    }

    var backNineScores: [HoleScore] {
        Array(scorecard.dropFirst(9))
    }

    var totalStrokes: Int { currentRound?.totalStrokes ?? 0 }
    var totalPar: Int { currentRound?.totalPar ?? 0 }
    var handicapDifferential: Double { currentRound?.handicapDifferential ?? 0 }

    var birdiesCount: Int {
        scorecard.filter { $0.strokes > 0 && $0.scoreRelativeToPar == -1 }.count
    }

    var eaglesCount: Int {
        scorecard.filter { $0.strokes > 0 && $0.scoreRelativeToPar <= -2 }.count
    }

    var bogeyCount: Int {
        scorecard.filter { $0.strokes > 0 && $0.scoreRelativeToPar == 1 }.count
    }

    var doubleBogeyPlusCount: Int {
        scorecard.filter { $0.strokes > 0 && $0.scoreRelativeToPar >= 2 }.count
    }

    var parsCount: Int {
        scorecard.filter { $0.strokes > 0 && $0.scoreRelativeToPar == 0 }.count
    }

    var fairwayHitPercentage: Double {
        let par4and5 = scorecard.filter { $0.par >= 4 && $0.strokes > 0 }
        guard !par4and5.isEmpty else { return 0 }
        let hits = par4and5.filter { $0.fairwayHit == true }.count
        return Double(hits) / Double(par4and5.count) * 100
    }

    var girPercentage: Double {
        let played = scorecard.filter { $0.strokes > 0 }
        guard !played.isEmpty else { return 0 }
        let girs = played.filter { $0.greenInRegulation == true }.count
        return Double(girs) / Double(played.count) * 100
    }

    var averagePutts: Double {
        let played = scorecard.filter { $0.strokes > 0 && $0.putts > 0 }
        guard !played.isEmpty else { return 0 }
        return Double(played.reduce(0) { $0 + $1.putts }) / Double(played.count)
    }

    // MARK: - Pending Shot

    func captureShotLocation(_ coordinate: GolfCoordinate) {
        pendingShotLocation = coordinate
        showingClubSelector = true
    }

    func cancelPendingShot() {
        pendingShotLocation = nil
        showingClubSelector = false
    }

    func confirmShot(club: GolfClub) {
        guard let location = pendingShotLocation else { return }
        addShot(club: club, fromLocation: location)
        pendingShotLocation = nil
        showingClubSelector = false
    }

    func clearShotAnimation() {
        shouldAnimateShot = false
    }
}
