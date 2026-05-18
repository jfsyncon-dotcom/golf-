// ContentView.swift
// GolfShot3D

import SwiftUI

struct ContentView: View {
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(CourseViewModel.self) private var courseVM

    var body: some View {
        MainTabView()
    }
}

#Preview {
    ContentView()
        .environment(RoundViewModel())
        .environment(LocationViewModel())
        .environment(CourseViewModel())
}
