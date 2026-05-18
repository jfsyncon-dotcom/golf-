// CourseViewModel.swift
// GolfShot3D
// Manages course data and drives 3D scene construction

import Foundation
import SceneKit
import Observation

@Observable
final class CourseViewModel {

    // MARK: - Observable State

    var selectedCourse: GolfCourse = CourseDataService.augustaNational
    var availableCourses: [GolfCourse] = CourseDataService.allCourses
    var currentScene: SCNScene?
    var isLoadingScene: Bool = false
    var sceneError: String?

    // Scene builder instance (reused per hole)
    private var sceneBuilder: HoleSceneBuilder?

    // MARK: - Init

    init() {
        selectedCourse = CourseDataService.augustaNational
    }

    // MARK: - Course Selection

    func selectCourse(_ course: GolfCourse) {
        selectedCourse = course
        currentScene = nil
    }

    func hole(at index: Int) -> GolfHole? {
        guard index >= 0 && index < selectedCourse.holes.count else { return nil }
        return selectedCourse.holes[index]
    }

    // MARK: - Scene Building

    func buildScene(for hole: GolfHole) {
        isLoadingScene = true
        sceneError = nil

        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            let builder = HoleSceneBuilder()
            let scene = builder.buildScene(for: hole)
            await MainActor.run {
                self.sceneBuilder = builder
                self.currentScene = scene
                self.isLoadingScene = false
            }
        }
    }

    func animateShot(_ shot: Shot, in scene: SCNScene, completion: @escaping () -> Void) {
        guard let hole = selectedCourse.holes.first(where: { $0.number == shot.holeNumber }) else {
            completion()
            return
        }

        let animator = ShotAnimator()
        let startPos = scenePosition(for: shot.startCoordinate, relativeTo: hole.teeBox, scene: scene)
        let endPos: SCNVector3

        if let endCoord = shot.endCoordinate {
            endPos = scenePosition(for: endCoord, relativeTo: hole.teeBox, scene: scene)
        } else {
            // Estimate end position based on club distance and hole direction
            let dist = Float(shot.totalDistance) * 0.05  // scale to scene units
            endPos = SCNVector3(startPos.x, startPos.y, startPos.z - dist)
        }

        animator.animateShot(
            in: scene,
            from: startPos,
            to: endPos,
            club: shot.club,
            completion: completion
        )
    }

    // Convert real-world coordinate to scene coordinate space
    func scenePosition(for coord: GolfCoordinate, relativeTo origin: GolfCoordinate, scene: SCNScene) -> SCNVector3 {
        let dx = DistanceCalculator.distanceInYards(
            from: GolfCoordinate(latitude: origin.latitude, longitude: coord.longitude),
            to: coord
        )
        let dz = DistanceCalculator.distanceInYards(
            from: GolfCoordinate(latitude: coord.latitude, longitude: origin.longitude),
            to: coord
        )
        let scale: Float = 0.05  // 1 yard = 0.05 scene units
        let signX = coord.longitude > origin.longitude ? 1.0 : -1.0
        let signZ = coord.latitude > origin.latitude ? -1.0 : 1.0
        return SCNVector3(
            Float(dx * signX) * scale,
            Float((coord.altitude - origin.altitude) * 0.05),
            Float(dz * signZ) * scale
        )
    }
}
