// HoleView3D.swift
// GolfShot3D
// SceneKit 3D hole renderer wrapped in SwiftUI

import SwiftUI
import SceneKit

// MARK: - HoleView3D (SwiftUI wrapper)

struct HoleView3D: UIViewRepresentable {
    let hole: GolfHole
    @Binding var scene: SCNScene?
    var onTap: ((SCNVector3) -> Void)?

    func makeCoordinator() -> Coordinator {
        Coordinator(onTap: onTap)
    }

    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.backgroundColor = UIColor(red: 0.4, green: 0.65, blue: 0.98, alpha: 1)
        sceneView.autoenablesDefaultLighting = false
        sceneView.isJitteringEnabled = true
        sceneView.antialiasingMode = .multisampling4X
        sceneView.rendersContinuously = false
        sceneView.showsStatistics = false

        // Camera controller
        context.coordinator.cameraController.attach(
            to: sceneView,
            scene: scene ?? SCNScene(),
            holeLength: Float(hole.geometry.fairwayLength) * 0.05
        )
        context.coordinator.sceneView = sceneView

        // Tap gesture for shot recording
        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        tap.numberOfTapsRequired = 1
        sceneView.addGestureRecognizer(tap)

        // Long press for info
        let longPress = UILongPressGestureRecognizer(target: context.coordinator,
                                                     action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0.4
        sceneView.addGestureRecognizer(longPress)

        return sceneView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        if let scene = scene, uiView.scene !== scene {
            uiView.scene = scene
            // Re-attach camera when scene changes
            context.coordinator.cameraController.attach(
                to: uiView,
                scene: scene,
                holeLength: Float(hole.geometry.fairwayLength) * 0.05
            )
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject {
        let cameraController = CameraController()
        var onTap: ((SCNVector3) -> Void)?
        weak var sceneView: SCNView?

        init(onTap: ((SCNVector3) -> Void)?) {
            self.onTap = onTap
        }

        @objc func handleTap(_ recognizer: UITapGestureRecognizer) {
            guard let sceneView = sceneView else { return }
            let location = recognizer.location(in: sceneView)

            // Hit test against terrain and fairway nodes
            let hits = sceneView.hitTest(location, options: [
                SCNHitTestOption.searchMode: SCNHitTestSearchMode.closest.rawValue,
                SCNHitTestOption.ignoreChildNodes: false
            ])

            if let hit = hits.first {
                let worldPos = hit.worldCoordinates
                onTap?(worldPos)
            }
        }

        @objc func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
            guard recognizer.state == .began, let sceneView = sceneView else { return }
            let location = recognizer.location(in: sceneView)

            let hits = sceneView.hitTest(location, options: nil)
            if let hit = hits.first {
                // Show hazard info if tapped on a hazard
                if let name = hit.node.name, name.starts(with: "hazard_") {
                    let type = name.replacingOccurrences(of: "hazard_", with: "")
                    let alert = UIAlertController(
                        title: "Hazard",
                        message: type,
                        preferredStyle: .alert
                    )
                    alert.addAction(.init(title: "OK", style: .default))
                    sceneView.window?.rootViewController?.present(alert, animated: true)
                }
            }
        }
    }
}

// MARK: - Camera Preset Toolbar

struct CameraPresetToolbar: View {
    var onSelect: (CameraPreset) -> Void

    var body: some View {
        HStack(spacing: 8) {
            cameraButton("bird.fill", "Top", .overview)
            cameraButton("eye", "Tee", .teeView)
            cameraButton("flag", "Green", .greenView)
            cameraButton("person", "Side", .sideView)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private func cameraButton(_ icon: String, _ label: String, _ preset: CameraPreset) -> some View {
        Button {
            onSelect(preset)
        } label: {
            VStack(spacing: 2) {
                Image(systemName: icon)
                    .font(.caption)
                Text(label)
                    .font(.system(size: 9))
            }
            .frame(width: 42, height: 36)
            .foregroundStyle(.white)
        }
    }
}
