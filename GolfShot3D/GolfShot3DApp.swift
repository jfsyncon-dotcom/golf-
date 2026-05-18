// GolfShot3DApp.swift
// GolfShot3D - A 3D Golf Tracking Application
// iOS 17+ | SwiftUI + SceneKit

import SwiftUI

@main
struct GolfShot3DApp: App {
    @State private var roundViewModel = RoundViewModel()
    @State private var locationViewModel = LocationViewModel()
    @State private var courseViewModel = CourseViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(roundViewModel)
                .environment(locationViewModel)
                .environment(courseViewModel)
                .onAppear {
                    locationViewModel.requestAuthorization()
                }
        }
    }
}
