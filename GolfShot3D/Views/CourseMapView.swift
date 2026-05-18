// CourseMapView.swift
// GolfShot3D
// Main 3D hole view with GPS overlay and shot logging

import SwiftUI
import SceneKit

struct CourseMapView: View {
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(CourseViewModel.self) private var courseVM

    @State private var scene: SCNScene?
    @State private var showingClubSelector = false
    @State private var tappedScenePosition: SCNVector3?
    @State private var weatherService = WeatherService()
    @State private var cameraPreset: CameraPreset = .teeView
    @State private var showingHoleSelector = false

    private var currentHole: GolfHole? { roundVM.currentHole ?? courseVM.selectedCourse.holes.first }

    var body: some View {
        ZStack(alignment: .top) {
            // 3D Scene
            if let hole = currentHole {
                HoleView3D(
                    hole: hole,
                    scene: $scene,
                    onTap: { scenePos in
                        tappedScenePosition = scenePos
                        if roundVM.isRoundActive {
                            let coord = approximateCoordinate(from: scenePos, hole: hole)
                            roundVM.captureShotLocation(coord)
                        }
                    }
                )
                .ignoresSafeArea()
                .onAppear {
                    loadScene(for: hole)
                    weatherService.startUpdating(for: locationVM.currentLocation)
                }
                .onChange(of: roundVM.currentHoleIndex) { _, _ in
                    if let hole = currentHole {
                        loadScene(for: hole)
                        locationVM.setTrackedHole(hole)
                    }
                }
            }

            // Loading overlay
            if courseVM.isLoadingScene {
                loadingOverlay
            }

            // Top HUD
            VStack(spacing: 0) {
                topHUD
                Spacer()
                bottomHUD
            }
        }
        .sheet(isPresented: Binding(
            get: { roundVM.showingClubSelector },
            set: { if !$0 { roundVM.cancelPendingShot() } }
        )) {
            ClubSelectorView(onSelectClub: { club in
                roundVM.confirmShot(club: club)
                if let shot = roundVM.lastAnimatedShot, let sc = scene {
                    animateShot(shot, in: sc)
                }
            })
            .presentationDetents([.medium, .large])
        }
        .onChange(of: roundVM.shouldAnimateShot) { _, shouldAnimate in
            if shouldAnimate, let shot = roundVM.lastAnimatedShot, let sc = scene {
                animateShot(shot, in: sc)
                roundVM.clearShotAnimation()
            }
        }
    }

    // MARK: - Top HUD

    private var topHUD: some View {
        VStack(spacing: 8) {
            HStack {
                // Hole info
                if let hole = currentHole {
                    holeInfoBadge(hole: hole)
                }
                Spacer()
                // Wind indicator
                WindIndicatorView(wind: weatherService.currentWeather.wind)
                    .frame(width: 70, height: 70)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            // Distance overlay
            DistanceOverlayView()
                .padding(.horizontal, 16)
        }
    }

    // MARK: - Bottom HUD

    private var bottomHUD: some View {
        VStack(spacing: 8) {
            // Camera presets
            CameraPresetToolbar(onSelect: { _ in })
                .padding(.horizontal)

            // Hole navigation + score
            HStack(spacing: 16) {
                Button {
                    roundVM.previousHole()
                } label: {
                    Image(systemName: "chevron.left.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .disabled(roundVM.currentHoleIndex == 0)

                Spacer()

                if roundVM.isRoundActive {
                    scoreControls
                } else {
                    startRoundPrompt
                }

                Spacer()

                Button {
                    roundVM.nextHole()
                } label: {
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .disabled(roundVM.currentHoleIndex >= (roundVM.currentRound?.course.holes.count ?? 1) - 1)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
        .padding(.bottom, 16)
        .background(
            LinearGradient(
                colors: [.clear, .black.opacity(0.7)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    // MARK: - Hole Info Badge

    private func holeInfoBadge(hole: GolfHole) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text("Hole \(hole.number)")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Par \(hole.par)")
                    .font(.subheadline)
                    .foregroundStyle(.green)
            }
            Text("\(hole.yardage) yds  SI \(hole.strokeIndex)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Score Controls

    private var scoreControls: some View {
        HStack(spacing: 16) {
            Button {
                roundVM.decrementStrokes()
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.title)
                    .foregroundStyle(.white)
            }

            VStack(spacing: 0) {
                Text("\(roundVM.currentStrokeCount)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(scoreLabel)
                    .font(.caption)
                    .foregroundStyle(scoreLabelColor)
            }
            .frame(width: 70)

            Button {
                roundVM.incrementStrokes()
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title)
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 14))
    }

    private var scoreLabel: String {
        guard let score = roundVM.currentHoleScore, score.strokes > 0 else { return "Strokes" }
        return score.scoreName
    }

    private var scoreLabelColor: Color {
        guard let score = roundVM.currentHoleScore, score.strokes > 0 else { return .white }
        switch score.scoreRelativeToPar {
        case ..<0:  return .yellow
        case 0:     return .green
        case 1:     return .white
        default:    return .red
        }
    }

    // MARK: - Start Round Prompt

    private var startRoundPrompt: some View {
        Text("Select a course to start a round")
            .font(.caption)
            .foregroundStyle(.white.opacity(0.7))
            .multilineTextAlignment(.center)
    }

    // MARK: - Loading Overlay

    private var loadingOverlay: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
            Text("Building 3D Hole...")
                .foregroundStyle(.white)
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.5))
    }

    // MARK: - Scene Management

    private func loadScene(for hole: GolfHole) {
        courseVM.buildScene(for: hole)
        scene = nil  // Clear old scene
        // Scene will be set via courseVM.currentScene observation
        Task {
            while courseVM.isLoadingScene { try? await Task.sleep(nanoseconds: 50_000_000) }
            scene = courseVM.currentScene
        }
    }

    private func animateShot(_ shot: Shot, in scene: SCNScene) {
        courseVM.animateShot(shot, in: scene) { }
    }

    // Convert 3D scene position back to approximate golf coordinate
    private func approximateCoordinate(from pos: SCNVector3, hole: GolfHole) -> GolfCoordinate {
        let scale: Double = 1.0 / 0.05  // inverse of sceneScale
        let northMeters = Double(-pos.z) * scale * 0.9144
        let eastMeters  = Double(pos.x)  * scale * 0.9144
        return DistanceCalculator.coordinate(
            from: hole.teeBox,
            northMeters: northMeters,
            eastMeters: eastMeters
        )
    }
}

#Preview {
    CourseMapView()
        .environment(RoundViewModel())
        .environment(LocationViewModel())
        .environment(CourseViewModel())
}
