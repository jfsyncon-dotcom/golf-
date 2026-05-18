// HoleSceneBuilder.swift
// GolfShot3D
// Builds a complete SceneKit scene for a golf hole

import Foundation
import SceneKit
import UIKit

final class HoleSceneBuilder {

    // MARK: - Scene Dimensions

    private let sceneScale: Float = 0.05   // 1 yard = 0.05 scene units
    private var holeLength: Float = 10.0
    private var holeWidth: Float = 4.0

    // MARK: - Nodes (kept for external access)

    private(set) var terrainNode: SCNNode?
    private(set) var greenNode: SCNNode?
    private(set) var pinNode: SCNNode?
    private(set) var playerMarkerNode: SCNNode?
    private(set) var ballNode: SCNNode?
    private(set) var rootNode: SCNNode?

    // MARK: - Build Scene

    func buildScene(for hole: GolfHole) -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = skyGradient()

        holeLength = Float(hole.geometry.fairwayLength) * sceneScale
        holeWidth  = Float(hole.geometry.fairwayWidth)  * sceneScale * 3.0

        let root = SCNNode()
        root.name = "holeRoot"
        scene.rootNode.addChildNode(root)
        self.rootNode = root

        // Build layers from bottom to top
        addTerrain(to: root, hole: hole)
        addFairway(to: root, hole: hole)
        addRough(to: root, hole: hole)
        addGreen(to: root, hole: hole)
        addPin(to: root, hole: hole)
        addHazards(to: root, hole: hole)
        addDistanceRings(to: root, hole: hole)
        addPlayerMarker(to: root, hole: hole)
        addSkyElements(to: root)
        addLighting(to: scene)

        return scene
    }

    // MARK: - Terrain

    private func addTerrain(to parent: SCNNode, hole: GolfHole) {
        let config = TerrainConfig(
            gridWidth: 50,
            gridLength: 80,
            widthScale: holeWidth / 50,
            lengthScale: holeLength / 80,
            heightScale: 0.3,
            terrainType: hole.geometry.terrain,
            elevationChange: Float(hole.geometry.elevationChange) * sceneScale * 0.5,
            fairwayWidthFraction: 0.3
        )
        let node = TerrainGenerator.generateTerrain(config: config)
        node.position = SCNVector3(0, -0.02, 0)
        parent.addChildNode(node)
        terrainNode = node
    }

    // MARK: - Fairway

    private func addFairway(to parent: SCNNode, hole: GolfHole) {
        // Main fairway as a box (simplified; real implementation would use bezier path)
        let width  = CGFloat(holeWidth * 0.35)
        let length = CGFloat(holeLength)
        let fairwayGeom = SCNBox(width: width, height: 0.01, length: length, chamferRadius: 0)
        fairwayGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.27, green: 0.65, blue: 0.18, alpha: 1)
        fairwayGeom.firstMaterial?.lightingModel = .lambert

        let fairway = SCNNode(geometry: fairwayGeom)
        fairway.name = "fairway"
        fairway.position = SCNVector3(0, 0, 0)
        parent.addChildNode(fairway)

        // Dogleg offsets
        for dogleg in hole.geometry.doglegs {
            let frac = Float(dogleg.fractionFromTee)
            let offset = Float(dogleg.offsetYards) * sceneScale
            let pos = SCNVector3(offset * 0.5, 0, (frac - 0.5) * Float(length))
            let seg = SCNBox(width: CGFloat(abs(offset) + width), height: 0.01,
                             length: CGFloat(holeLength * 0.25), chamferRadius: 0)
            seg.firstMaterial?.diffuse.contents = UIColor(red: 0.27, green: 0.65, blue: 0.18, alpha: 1)
            let segNode = SCNNode(geometry: seg)
            segNode.position = pos
            parent.addChildNode(segNode)
        }
    }

    // MARK: - Rough

    private func addRough(to parent: SCNNode, hole: GolfHole) {
        let roughWidth = CGFloat(holeWidth * 0.8)
        let length = CGFloat(holeLength)
        let roughGeom = SCNBox(width: roughWidth, height: 0.005, length: length, chamferRadius: 0)
        roughGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.18, green: 0.50, blue: 0.12, alpha: 1)
        roughGeom.firstMaterial?.lightingModel = .lambert

        let rough = SCNNode(geometry: roughGeom)
        rough.name = "rough"
        rough.position = SCNVector3(0, -0.005, 0)
        parent.addChildNode(rough)
    }

    // MARK: - Green

    private func addGreen(to parent: SCNNode, hole: GolfHole) {
        let radius = CGFloat(hole.geometry.greenRadius * sceneScale * 2)
        let greenGeom = SCNCylinder(radius: radius, height: 0.015)
        greenGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.12, green: 0.72, blue: 0.12, alpha: 1)
        greenGeom.firstMaterial?.lightingModel = .lambert
        greenGeom.firstMaterial?.specular.contents = UIColor(white: 0.1, alpha: 1)

        let greenNode = SCNNode(geometry: greenGeom)
        greenNode.name = "green"
        // Position green at far end of hole
        let greenZ = -holeLength * 0.5 + Float(radius) + 0.3
        greenNode.position = SCNVector3(0, 0, greenZ)
        parent.addChildNode(greenNode)
        self.greenNode = greenNode

        // Fringe ring
        let fringeGeom = SCNTorus(ringRadius: radius + 0.05, pipeRadius: 0.02)
        fringeGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.20, green: 0.60, blue: 0.16, alpha: 1)
        let fringeNode = SCNNode(geometry: fringeGeom)
        fringeNode.position = greenNode.position
        parent.addChildNode(fringeNode)
    }

    // MARK: - Pin / Flag

    private func addPin(to parent: SCNNode, hole: GolfHole) {
        let pinGroup = SCNNode()
        pinGroup.name = "pin"

        // Pole
        let poleGeom = SCNCylinder(radius: 0.008, height: 0.5)
        poleGeom.firstMaterial?.diffuse.contents = UIColor.white
        poleGeom.firstMaterial?.lightingModel = .constant
        let poleNode = SCNNode(geometry: poleGeom)
        poleNode.position = SCNVector3(0, 0.25, 0)
        pinGroup.addChildNode(poleNode)

        // Flag
        let flagGeom = SCNBox(width: 0.15, height: 0.08, length: 0.002, chamferRadius: 0)
        flagGeom.firstMaterial?.diffuse.contents = UIColor.red
        flagGeom.firstMaterial?.lightingModel = .constant
        let flagNode = SCNNode(geometry: flagGeom)
        flagNode.position = SCNVector3(0.075, 0.46, 0)
        pinGroup.addChildNode(flagNode)

        // Flag animation (gentle wave)
        let wave = SCNAction.sequence([
            SCNAction.rotate(by: .pi / 24, around: SCNVector3(0, 0, 1), duration: 1.0),
            SCNAction.rotate(by: -.pi / 24, around: SCNVector3(0, 0, 1), duration: 1.0)
        ])
        flagNode.runAction(SCNAction.repeatForever(wave))

        if let greenNode = greenNode {
            pinGroup.position = greenNode.position
        } else {
            let greenZ = -holeLength * 0.5 + 0.3
            pinGroup.position = SCNVector3(0, 0.015, greenZ)
        }

        parent.addChildNode(pinGroup)
        self.pinNode = pinGroup
    }

    // MARK: - Hazards

    private func addHazards(to parent: SCNNode, hole: GolfHole) {
        for hazard in hole.hazards {
            let hazardNode = buildHazardNode(hazard: hazard, hole: hole)
            parent.addChildNode(hazardNode)
        }
    }

    private func buildHazardNode(hazard: HoleHazard, hole: GolfHole) -> SCNNode {
        // Compute position relative to tee
        let dYards = DistanceCalculator.distanceInYards(from: hole.teeBox, to: hazard.center)
        let bearing = DistanceCalculator.bearing(from: hole.teeBox, to: hazard.center)

        // Approximate: hole goes north (bearing ~0), map to -Z in scene
        let angleRad = bearing * .pi / 180
        let sceneX = Float(dYards * sin(angleRad)) * sceneScale
        let sceneZ = -Float(dYards * cos(angleRad)) * sceneScale
        let radius = CGFloat(hazard.radiusYards) * CGFloat(sceneScale) * 1.5

        let node: SCNNode
        switch hazard.type {
        case .bunker:
            let geom = SCNCylinder(radius: radius, height: 0.012)
            geom.firstMaterial?.diffuse.contents = UIColor(red: 0.92, green: 0.85, blue: 0.65, alpha: 1)
            geom.firstMaterial?.lightingModel = .lambert
            node = SCNNode(geometry: geom)
            node.position = SCNVector3(sceneX, -0.005, sceneZ)

        case .water:
            let geom = SCNBox(width: radius * 2, height: 0.01, length: radius * 2, chamferRadius: radius * 0.3)
            geom.firstMaterial?.diffuse.contents = UIColor(red: 0.15, green: 0.45, blue: 0.85, alpha: 0.78)
            geom.firstMaterial?.isDoubleSided = true
            geom.firstMaterial?.lightingModel = .lambert
            geom.firstMaterial?.transparency = 0.4
            node = SCNNode(geometry: geom)
            node.position = SCNVector3(sceneX, -0.008, sceneZ)

            // Ripple animation
            let pulse = SCNAction.sequence([
                SCNAction.scale(to: 1.04, duration: 1.5),
                SCNAction.scale(to: 1.00, duration: 1.5)
            ])
            node.runAction(SCNAction.repeatForever(pulse))

        case .trees:
            node = buildTreeCluster(at: SCNVector3(sceneX, 0, sceneZ), radius: Float(radius))

        case .outOfBounds:
            node = buildOOBMarker(at: SCNVector3(sceneX, 0, sceneZ), radius: Float(radius))
        }

        node.name = "hazard_\(hazard.type.rawValue)"
        return node
    }

    private func buildTreeCluster(at position: SCNVector3, radius: Float) -> SCNNode {
        let group = SCNNode()
        group.position = position
        let treeCount = Int(radius * 8) + 3
        for i in 0..<treeCount {
            let angle = Float(i) / Float(treeCount) * 2 * .pi
            let r = radius * Float.random(in: 0.3...1.0)
            let tx = cos(angle) * r
            let tz = sin(angle) * r

            // Trunk
            let trunkGeom = SCNCylinder(radius: 0.018, height: 0.3)
            trunkGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.42, green: 0.28, blue: 0.12, alpha: 1)
            let trunk = SCNNode(geometry: trunkGeom)
            trunk.position = SCNVector3(tx, 0.15, tz)
            group.addChildNode(trunk)

            // Canopy
            let canopyGeom = SCNSphere(radius: 0.12 + CGFloat(Float.random(in: 0...0.06)))
            canopyGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.10, green: 0.38, blue: 0.08, alpha: 1)
            let canopy = SCNNode(geometry: canopyGeom)
            canopy.position = SCNVector3(tx, 0.38 + Float.random(in: 0...0.1), tz)
            group.addChildNode(canopy)
        }
        return group
    }

    private func buildOOBMarker(at position: SCNVector3, radius: Float) -> SCNNode {
        let group = SCNNode()
        group.position = position
        // White stakes
        let stakeCount = 4
        for i in 0..<stakeCount {
            let angle = Float(i) / Float(stakeCount) * 2 * .pi
            let stakeGeom = SCNCylinder(radius: 0.008, height: 0.3)
            stakeGeom.firstMaterial?.diffuse.contents = UIColor.white
            let stake = SCNNode(geometry: stakeGeom)
            stake.position = SCNVector3(cos(angle) * radius, 0.15, sin(angle) * radius)
            group.addChildNode(stake)
        }
        return group
    }

    // MARK: - Distance Rings

    private func addDistanceRings(to parent: SCNNode, hole: GolfHole) {
        let ringYards: [Int] = [100, 150, 200, 250]
        let colors: [UIColor] = [
            UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 0.6),
            UIColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 0.6),
            UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 0.6),
            UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.5)
        ]

        let holeYards = hole.yardage

        for (yards, color) in zip(ringYards, colors) {
            guard yards < holeYards else { continue }
            let distFromGreen = holeYards - yards
            let sceneZ = -holeLength * 0.5 + Float(distFromGreen) * sceneScale

            let ringRadius = CGFloat(holeWidth * 0.6)
            let ringGeom = SCNTorus(ringRadius: ringRadius, pipeRadius: 0.008)
            ringGeom.firstMaterial?.diffuse.contents = color
            ringGeom.firstMaterial?.lightingModel = .constant
            ringGeom.firstMaterial?.isDoubleSided = true

            let ringNode = SCNNode(geometry: ringGeom)
            ringNode.position = SCNVector3(0, 0.02, sceneZ)
            ringNode.name = "ring_\(yards)"
            parent.addChildNode(ringNode)

            // Label
            let labelGeom = SCNText(string: "\(yards)y", extrusionDepth: 0)
            labelGeom.font = UIFont.boldSystemFont(ofSize: 0.12)
            labelGeom.firstMaterial?.diffuse.contents = color
            labelGeom.firstMaterial?.lightingModel = .constant
            labelGeom.firstMaterial?.isDoubleSided = true
            let labelNode = SCNNode(geometry: labelGeom)
            labelNode.position = SCNVector3(Float(ringRadius) + 0.05, 0.03, sceneZ)
            labelNode.scale = SCNVector3(0.5, 0.5, 0.5)
            parent.addChildNode(labelNode)
        }
    }

    // MARK: - Player Marker

    private func addPlayerMarker(to parent: SCNNode, hole: GolfHole) {
        let sphereGeom = SCNSphere(radius: 0.06)
        sphereGeom.firstMaterial?.diffuse.contents = UIColor(red: 0.0, green: 0.45, blue: 1.0, alpha: 1)
        sphereGeom.firstMaterial?.lightingModel = .phong
        sphereGeom.firstMaterial?.specular.contents = UIColor.white

        let marker = SCNNode(geometry: sphereGeom)
        marker.name = "playerMarker"
        // Start at tee
        marker.position = SCNVector3(0, 0.06, holeLength * 0.5 - 0.2)

        // Pulse animation
        let pulse = SCNAction.sequence([
            SCNAction.scale(to: 1.2, duration: 0.8),
            SCNAction.scale(to: 1.0, duration: 0.8)
        ])
        marker.runAction(SCNAction.repeatForever(pulse))
        parent.addChildNode(marker)
        playerMarkerNode = marker
    }

    // MARK: - Sky Elements (sun, atmosphere)

    private func addSkyElements(to parent: SCNNode) {
        // Simple sun billboard
        let sunGeom = SCNSphere(radius: 0.4)
        sunGeom.firstMaterial?.diffuse.contents = UIColor(red: 1.0, green: 0.97, blue: 0.7, alpha: 1)
        sunGeom.firstMaterial?.lightingModel = .constant
        let sun = SCNNode(geometry: sunGeom)
        sun.position = SCNVector3(8, 12, -5)
        parent.addChildNode(sun)
    }

    // MARK: - Lighting

    private func addLighting(to scene: SCNScene) {
        // Ambient light
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(white: 0.35, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        // Sun directional light
        let sun = SCNLight()
        sun.type = .directional
        sun.color = UIColor(red: 1.0, green: 0.97, blue: 0.88, alpha: 1)
        sun.intensity = 1200
        sun.castsShadow = true
        sun.shadowRadius = 3
        sun.shadowColor = UIColor(white: 0, alpha: 0.4)
        sun.shadowMode = .forward
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 4, Float.pi / 6, 0)
        scene.rootNode.addChildNode(sunNode)

        // Fill light
        let fill = SCNLight()
        fill.type = .directional
        fill.color = UIColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 1)
        fill.intensity = 400
        let fillNode = SCNNode()
        fillNode.light = fill
        fillNode.eulerAngles = SCNVector3(Float.pi / 6, -Float.pi / 3, 0)
        scene.rootNode.addChildNode(fillNode)
    }

    // MARK: - Sky Gradient

    private func skyGradient() -> UIImage {
        let size = CGSize(width: 1, height: 256)
        UIGraphicsBeginImageContext(size)
        defer { UIGraphicsEndImageContext() }
        let ctx = UIGraphicsGetCurrentContext()!

        let top    = UIColor(red: 0.40, green: 0.65, blue: 0.98, alpha: 1).cgColor
        let bottom = UIColor(red: 0.72, green: 0.87, blue: 1.00, alpha: 1).cgColor
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: [top, bottom] as CFArray,
                                  locations: [0, 1])!
        ctx.drawLinearGradient(gradient,
                               start: .zero,
                               end: CGPoint(x: 0, y: size.height),
                               options: [])
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }

    // MARK: - Dynamic Updates

    func updatePlayerPosition(_ scenePosition: SCNVector3) {
        playerMarkerNode?.position = SCNVector3(scenePosition.x, 0.06, scenePosition.z)
    }

    func showBall(at position: SCNVector3) -> SCNNode {
        let ballGeom = SCNSphere(radius: 0.03)
        ballGeom.firstMaterial?.diffuse.contents = UIColor.white
        ballGeom.firstMaterial?.lightingModel = .phong
        ballGeom.firstMaterial?.specular.contents = UIColor(white: 0.9, alpha: 1)

        let ball = SCNNode(geometry: ballGeom)
        ball.name = "golfBall"
        ball.position = SCNVector3(position.x, 0.03, position.z)
        rootNode?.addChildNode(ball)
        ballNode = ball
        return ball
    }
}
