// ShotAnimator.swift
// GolfShot3D
// Animates a golf ball along a parabolic arc in SceneKit with particles

import Foundation
import SceneKit
import UIKit

final class ShotAnimator {

    // MARK: - Constants

    private let ballRadius: CGFloat = 0.025
    private let arcResolution: Int = 40
    private var ballNode: SCNNode?
    private var trailNode: SCNNode?

    // MARK: - Public API

    /// Animate a shot from `start` to `end` in the given scene
    func animateShot(
        in scene: SCNScene,
        from start: SCNVector3,
        to end: SCNVector3,
        club: GolfClub,
        completion: @escaping () -> Void
    ) {
        cleanup(in: scene)

        let ball = createBallNode()
        ball.position = start
        scene.rootNode.addChildNode(ball)
        self.ballNode = ball

        let apexHeight = computeApexHeight(club: club, start: start, end: end)
        let duration = computeFlightDuration(club: club, start: start, end: end)

        // Build waypoints along parabolic arc
        let waypoints = buildParabolicPath(from: start, to: end, apex: apexHeight, resolution: arcResolution)
        let segmentDuration = duration / Double(arcResolution)

        // Build action sequence
        var actions: [SCNAction] = []
        for (i, point) in waypoints.enumerated() {
            let moveTo = SCNAction.move(to: point, duration: segmentDuration)
            moveTo.timingMode = .linear

            // Simulate gravity by accelerating in Y
            if i == 0 {
                actions.append(SCNAction.run { node in
                    node.addParticleSystem(self.trailParticles())
                })
            }
            actions.append(moveTo)
        }

        // Landing and roll
        let rollAction = buildRollAction(from: end, direction: normalize(start: start, end: end))
        actions.append(rollAction)

        // Bounce
        actions.append(SCNAction.sequence([
            SCNAction.move(by: SCNVector3(0, 0.08, 0), duration: 0.08),
            SCNAction.move(by: SCNVector3(0, -0.08, 0), duration: 0.08),
            SCNAction.move(by: SCNVector3(0, 0.04, 0), duration: 0.05),
            SCNAction.move(by: SCNVector3(0, -0.04, 0), duration: 0.05)
        ]))

        // Fade and remove
        actions.append(SCNAction.wait(duration: 1.5))
        actions.append(SCNAction.fadeOut(duration: 0.5))
        actions.append(SCNAction.run { [weak self] node in
            node.removeFromParentNode()
            self?.ballNode = nil
            DispatchQueue.main.async { completion() }
        })

        ball.runAction(SCNAction.sequence(actions))
    }

    // MARK: - Path Building

    private func buildParabolicPath(
        from start: SCNVector3,
        to end: SCNVector3,
        apex: Float,
        resolution: Int
    ) -> [SCNVector3] {
        var points = [SCNVector3]()
        for i in 1...resolution {
            let t = Float(i) / Float(resolution)
            // Linear interpolation for X and Z
            let x = start.x + (end.x - start.x) * t
            let z = start.z + (end.z - start.z) * t
            // Parabolic Y: peaks at t=0.45 (slightly before midpoint due to physics)
            let peakT: Float = 0.45
            let yBase = start.y + (end.y - start.y) * t
            let parabola = apex * 4 * t * (1 - t) * (1 + (t - peakT) * 0.3)
            let y = yBase + parabola
            points.append(SCNVector3(x, max(y, end.y), z))
        }
        return points
    }

    private func buildRollAction(from end: SCNVector3, direction: SCNVector3) -> SCNAction {
        let rollDist: Float = 0.15  // scene units
        let rollEnd = SCNVector3(
            end.x + direction.x * rollDist,
            end.y,
            end.z + direction.z * rollDist
        )
        return SCNAction.move(to: rollEnd, duration: 0.4)
    }

    // MARK: - Ball Node

    private func createBallNode() -> SCNNode {
        let geom = SCNSphere(radius: ballRadius)
        geom.segmentCount = 16

        let material = SCNMaterial()
        material.diffuse.contents  = UIColor.white
        material.specular.contents = UIColor(white: 0.9, alpha: 1)
        material.shininess = 150
        material.lightingModel = .phong
        geom.materials = [material]

        let node = SCNNode(geometry: geom)
        node.name = "shotBall"
        node.castsShadow = true
        return node
    }

    // MARK: - Particle Trail

    private func trailParticles() -> SCNParticleSystem {
        let ps = SCNParticleSystem()

        // Particle emission
        ps.birthRate            = 80
        ps.birthRateVariation   = 20
        ps.emitterShape         = SCNSphere(radius: 0.01)
        ps.particleLifeSpan     = 0.5
        ps.particleLifeSpanVariation = 0.2
        ps.loops                = true

        // Particle appearance
        ps.particleSize         = 0.015
        ps.particleSizeVariation = 0.005
        ps.particleColor        = UIColor(red: 1.0, green: 0.95, blue: 0.7, alpha: 0.8)
        ps.particleColorVariation = SCNVector4(0.05, 0.05, 0.1, 0.2)

        // Physics
        ps.particleVelocity          = 0.05
        ps.particleVelocityVariation = 0.03
        ps.acceleration              = SCNVector3(0, -0.05, 0)
        ps.dampingFactor             = 0.8
        ps.isLightingEnabled         = false
        ps.renderingMode             = .additive

        return ps
    }

    // MARK: - Physics Helpers

    private func computeApexHeight(club: GolfClub, start: SCNVector3, end: SCNVector3) -> Float {
        let distance = simdDistance(start, end)
        // Higher loft = higher apex; scale with distance
        let loftFactor = Float(club.loftDegrees) / 60.0
        return distance * 0.35 * loftFactor + 0.1
    }

    private func computeFlightDuration(club: GolfClub, start: SCNVector3, end: SCNVector3) -> Double {
        let distance = Double(simdDistance(start, end))
        // Longer shot = longer flight; base 1s per 1 scene unit
        let base = distance * 1.2
        return max(1.0, min(base, 4.0))
    }

    private func simdDistance(_ a: SCNVector3, _ b: SCNVector3) -> Float {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let dz = b.z - a.z
        return sqrt(dx*dx + dy*dy + dz*dz)
    }

    private func normalize(start: SCNVector3, end: SCNVector3) -> SCNVector3 {
        let dx = end.x - start.x
        let dz = end.z - start.z
        let len = sqrt(dx*dx + dz*dz)
        guard len > 0 else { return SCNVector3(0, 0, -1) }
        return SCNVector3(dx/len, 0, dz/len)
    }

    // MARK: - Cleanup

    private func cleanup(in scene: SCNScene) {
        ballNode?.removeFromParentNode()
        ballNode = nil
        trailNode?.removeFromParentNode()
        trailNode = nil
        // Remove any leftover ball nodes
        scene.rootNode.childNode(withName: "shotBall", recursively: true)?.removeFromParentNode()
    }
}

