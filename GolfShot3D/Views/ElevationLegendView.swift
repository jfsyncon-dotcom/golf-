// ElevationLegendView.swift
// GolfShot3D
// Color legend for terrain elevation display

import SwiftUI

struct ElevationLegendView: View {
    let hole: GolfHole
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(duration: 0.3)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "mountain.2.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                    Text("Elevation")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
            }

            if isExpanded {
                VStack(alignment: .leading, spacing: 6) {
                    Divider().background(.white.opacity(0.3))

                    // Gradient bar
                    elevationGradientBar

                    // Labels
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            colorSwatch(.init(red: 0.60, green: 0.42, blue: 0.18), "High")
                            colorSwatch(.init(red: 0.55, green: 0.60, blue: 0.15), "Mid")
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            colorSwatch(.init(red: 0.18, green: 0.50, blue: 0.12), "Rough")
                            colorSwatch(.init(red: 0.27, green: 0.65, blue: 0.18), "Fairway")
                        }
                    }

                    Divider().background(.white.opacity(0.3))

                    // Hole elevation summary
                    elevationSummary
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 8)
            }
        }
        .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Gradient Bar

    private var elevationGradientBar: some View {
        HStack(spacing: 0) {
            ForEach(gradientStops, id: \.0) { stop in
                Rectangle()
                    .fill(stop.1)
                    .frame(height: 10)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(
            HStack {
                Text("Low")
                Spacer()
                Text("High")
            }
            .font(.system(size: 8))
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 2)
            .offset(y: 14)
        )
        .padding(.bottom, 14)
    }

    private var gradientStops: [(String, Color)] {
        [
            ("low", Color(red: 0.12, green: 0.72, blue: 0.12)),
            ("fair", Color(red: 0.27, green: 0.65, blue: 0.18)),
            ("rough", Color(red: 0.18, green: 0.50, blue: 0.12)),
            ("olive", Color(red: 0.55, green: 0.60, blue: 0.15)),
            ("high", Color(red: 0.60, green: 0.42, blue: 0.18))
        ]
    }

    // MARK: - Color Swatch

    private func colorSwatch(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 14, height: 10)
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    // MARK: - Elevation Summary

    private var elevationSummary: some View {
        VStack(spacing: 4) {
            let change = hole.geometry.elevationChange
            let uphill = change > 0

            HStack {
                Image(systemName: uphill ? "arrow.up.right" : "arrow.down.right")
                    .foregroundStyle(uphill ? .red : .green)
                    .font(.caption)
                Text(uphill ? "Uphill" : "Downhill")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text(String(format: "%+.0f ft", change))
                    .font(.caption.bold())
                    .foregroundStyle(uphill ? .red : .green)
            }

            if abs(change) > 0 {
                let yardAdjust = (change / 30.0) * 10.0
                let sign = yardAdjust > 0 ? "+" : ""
                Text(String(format: "Plays %@%.0f yds longer", sign, yardAdjust))
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
    }
}

// MARK: - Slope Indicator (inline)

struct SlopeIndicatorView: View {
    let elevationChangeFeet: Double
    let holeYardage: Int

    private var adjustedYardage: Int {
        let adj = DistanceCalculator.elevationAdjustedDistance(
            yards: Double(holeYardage),
            elevationChangeFeet: elevationChangeFeet
        )
        return Int(adj.rounded())
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: slopeIcon)
                .foregroundStyle(slopeColor)
                .font(.subheadline)
            VStack(alignment: .leading, spacing: 0) {
                Text("\(adjustedYardage) yds")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Text("Adjusted for slope")
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.black.opacity(0.55), in: Capsule())
    }

    private var slopeIcon: String {
        if elevationChangeFeet > 5 { return "arrow.up.right" }
        if elevationChangeFeet < -5 { return "arrow.down.right" }
        return "arrow.right"
    }

    private var slopeColor: Color {
        if elevationChangeFeet > 5 { return .red }
        if elevationChangeFeet < -5 { return .green }
        return .white
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack(spacing: 16) {
            ElevationLegendView(
                hole: CourseDataService.augustaNational.holes[0]
            )
            .padding()

            SlopeIndicatorView(elevationChangeFeet: 35, holeYardage: 445)
        }
        .padding()
    }
}
