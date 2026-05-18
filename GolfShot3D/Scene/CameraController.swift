// CameraController.swift
// GolfShot3D
// Manages SceneKit camera with pinch/rotate/pan gesture support

import Foundation
import SceneKit
import UIKit

// MARK: - Camera Preset

enum CameraPreset {
    case overview       // Bird's-eye looking down the hole
    case greenView      // Behind-ball looking at green
    case teeView        // Elevated behind tee
    case sideView       // Side angle view
    case playerPOV      // First person from ball position
}

// MARK: - Camera Controller

final class CameraController {

    // MARK: - Properties

    private weak var sceneView: SCNView?
    private var cameraNode: SCNNode
    private var cameraTarget: SCNVector3 = .init(0, 0, 0)

    // Gesture state
    private var lastPanTranslation: CGPoint = .zero
    private var lastPinchScale: CGFloat = 1.0
    private var lastRotationAngle: CGFloat = 0.0

    // Camera state
    private var azimuth: Float   = 0.0         // Horizontal rotation (radians)
    private var elevation: Float = Float.pi/4  // Vertical angle (radians, 0=horizon, π/2=top)
    private var radius: Float    = 8.0         // Distance from target

    private let minRadius: Float  = 1.5
    private let maxRadius: Float  = 18.0
    private let minElevation: Float = 0.08
    private let maxElevation: Float = Float.pi / 2 - 0.05

    // MARK: - Init

    init() {
        cameraNode = SCNNode()
        let camera = SCNCamera()
        camera.fieldOfView = 60
        camera.zNear = 0.05
        camera.zFar = 200
        camera.automaticallyAdjustsZRange = false
        cameraNode.camera = camera
        cameraNode.name = "playerCamera"
    }

    // MARK: - Setup

    func attach(to sceneView: SCNView, scene: SCNScene, holeLength: Float = 10.0) {
        self.sceneView = sceneView

        // Set target to center of hole
        cameraTarget = SCNVector3(0, 0, 0)
        radius = min(holeLength * 0.8, maxRadius)
        elevation = Float.pi / 5

        scene.rootNode.addChildNode(cameraNode)
        sceneView.pointOfView = cameraNode

        updateCameraPosition(animated: false)
        attachGestures(to: sceneView)
    }

    func detach() {
        cameraNode.removeFromParentNode()
    }

    // MARK: - Presets

    func apply(preset: CameraPreset, holeLength: Float, animated: Bool = true) {
        switch preset {
        case .overview:
            azimuth   = 0
            elevation = Float.pi / 2 - 0.1
            radius    = min(holeLength * 0.75, maxRadius)

        case .greenView:
            azimuth   = Float.pi         // Looking toward tee from green side
            elevation = Float.pi / 8
            radius    = holeLength * 0.4

        case .teeView:
            azimuth   = 0
            elevation = Float.pi / 6
            radius    = holeLength * 0.55

        case .sideView:
            azimuth   = Float.pi / 2
            elevation = Float.pi / 5
            radius    = min(holeLength * 0.6, maxRadius)

        case .playerPOV:
            elevation = Float.pi / 12
            radius    = 2.0
        }
        updateCameraPosition(animated: animated)
    }

    // MARK: - Camera Focus

    func focus(on position: SCNVector3, animated: Bool = true) {
        cameraTarget = position
        updateCameraPosition(animated: animated)
    }

    func focusOnGreen(hole: GolfHole, holeLength: Float) {
        cameraTarget = SCNVector3(0, 0, -holeLength * 0.5 + 0.3)
        azimuth = Float.pi
        elevation = Float.pi / 5
        radius = holeLength * 0.35
        updateCameraPosition(animated: true)
    }

    // MARK: - Position Update

    private func updateCameraPosition(animated: Bool) {
        // Spherical to Cartesian
        let x = cameraTarget.x + radius * cos(elevation) * sin(azimuth)
        let y = cameraTarget.y + radius * sin(elevation)
        let z = cameraTarget.z + radius * cos(elevation) * cos(azimuth)

        let newPosition = SCNVector3(x, y, z)

        if animated {
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.4
            SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        }

        cameraNode.position = newPosition
        cameraNode.look(at: cameraTarget, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))

        if animated {
            SCNTransaction.commit()
        }
    }

    // MARK: - Gesture Recognizers

    private func attachGestures(to view: UIView) {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        let rotation = UIRotationGestureRecognizer(target: self, action: #selector(handleRotation(_:)))
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2

        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 1

        view.addGestureRecognizer(pan)
        view.addGestureRecognizer(pinch)
        view.addGestureRecognizer(rotation)
        view.addGestureRecognizer(doubleTap)

        // Allow simultaneous gestures
        pinch.delegate = GestureDelegate.shared
        rotation.delegate = GestureDelegate.shared
    }

    // MARK: - Gesture Handlers

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard let view = sceneView else { return }

        let translation = recognizer.translation(in: view)
        let sensitivity: Float = 0.005

        switch recognizer.state {
        case .began:
            lastPanTranslation = .zero
        case .changed:
            let dx = Float(translation.x - lastPanTranslation.x) * sensitivity
            let dy = Float(translation.y - lastPanTranslation.y) * sensitivity
            azimuth   += dx
            elevation  = clamp(elevation - dy, lo: minElevation, hi: maxElevation)
            lastPanTranslation = translation
            updateCameraPosition(animated: false)
        default:
            break
        }
    }

    @objc private func handlePinch(_ recognizer: UIPinchGestureRecognizer) {
        switch recognizer.state {
        case .began:
            lastPinchScale = recognizer.scale
        case .changed:
            let delta = Float(lastPinchScale / recognizer.scale)
            radius = clamp(radius * delta, lo: minRadius, hi: maxRadius)
            lastPinchScale = recognizer.scale
            updateCameraPosition(animated: false)
        default:
            break
        }
    }

    @objc private func handleRotation(_ recognizer: UIRotationGestureRecognizer) {
        switch recognizer.state {
        case .began:
            lastRotationAngle = recognizer.rotation
        case .changed:
            let delta = Float(recognizer.rotation - lastRotationAngle)
            azimuth -= delta
            lastRotationAngle = recognizer.rotation
            updateCameraPosition(animated: false)
        default:
            break
        }
    }

    @objc private func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        // Reset to overview
        apply(preset: .overview, holeLength: radius * 1.2, animated: true)
    }

    // MARK: - Helpers

    private func clamp(_ v: Float, lo: Float, hi: Float) -> Float {
        Swift.max(lo, Swift.min(hi, v))
    }
}

// MARK: - Gesture Delegate (allows simultaneous pinch + rotation)

private final class GestureDelegate: NSObject, UIGestureRecognizerDelegate {
    static let shared = GestureDelegate()

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        return true
    }
}
