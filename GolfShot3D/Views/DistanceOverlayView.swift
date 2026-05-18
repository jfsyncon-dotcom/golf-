// DistanceOverlayView.swift
// GolfShot3D
// GPS distance HUD showing front/center/back/pin distances

import SwiftUI

struct DistanceOverlayView: View {
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(RoundViewModel.self) private var roundVM

    var body: some View {
        HStack(spacing: 0) {
            distanceCell(label: "Front", value: locationVM.formattedDistanceToFront, color: .green)
            Divider().frame(height: 36).foregroundStyle(.white.opacity(0.3))
            distanceCell(label: "Center", value: locationVM.formattedDistanceToCenter, color: .white, isMain: true)
            Divider().frame(height: 36).foregroundStyle(.white.opacity(0.3))
            distanceCell(label: "Back", value: locationVM.formattedDistanceToBack, color: .orange)

            Divider().frame(height: 36).foregroundStyle(.white.opacity(0.3))

            // Pin distance
            VStack(spacing: 1) {
                Image(systemName: "flag.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.red)
                Text(locationVM.formattedDistanceToPin)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.red)
                Text("Pin")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 8)
        .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            if !locationVM.isAuthorized {
                locationPrompt
            } else if locationVM.locationError != nil {
                locationErrorBanner
            }
        }
    }

    private func distanceCell(label: String, value: String, color: Color, isMain: Bool = false) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: isMain ? 22 : 17, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }

    private var locationPrompt: some View {
        HStack {
            Image(systemName: "location.slash.fill")
                .foregroundStyle(.orange)
            Text("Enable location for GPS distances")
                .font(.caption)
                .foregroundStyle(.white)
            Spacer()
            Button("Enable") {
                locationVM.requestAuthorization()
            }
            .font(.caption.bold())
            .foregroundStyle(.green)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
    }

    private var locationErrorBanner: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.yellow)
            Text(locationVM.locationError ?? "Location unavailable")
                .font(.caption)
                .foregroundStyle(.white)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Expanded Distance Card

struct ExpandedDistanceCard: View {
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(RoundViewModel.self) private var roundVM

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Distances to Green")
                .font(.headline)
                .foregroundStyle(.white)

            // Main distances
            HStack(spacing: 20) {
                distanceRow("Front", value: locationVM.formattedDistanceToFront, icon: "arrow.up.left", color: .green)
                distanceRow("Center", value: locationVM.formattedDistanceToCenter, icon: "scope", color: .white)
                distanceRow("Back",  value: locationVM.formattedDistanceToBack,  icon: "arrow.up.right", color: .orange)
            }

            Divider().background(.white.opacity(0.3))

            // Pin
            HStack {
                Image(systemName: "flag.fill")
                    .foregroundStyle(.red)
                Text("Pin")
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text(locationVM.formattedDistanceToPin)
                    .font(.title3.bold())
                    .foregroundStyle(.red)
            }

            // Accuracy
            HStack {
                Image(systemName: "location.fill")
                    .font(.caption)
                    .foregroundStyle(locationVM.hasGoodAccuracy ? .green : .orange)
                Text(locationVM.locationAccuracyDescription)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(16)
        .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 16))
    }

    private func distanceRow(_ label: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color.opacity(0.8))
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack {
            DistanceOverlayView()
                .padding()
            ExpandedDistanceCard()
                .padding()
        }
    }
    .environment(LocationViewModel())
    .environment(RoundViewModel())
}
