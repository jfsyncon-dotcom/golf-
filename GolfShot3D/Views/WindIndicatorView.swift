// WindIndicatorView.swift
// GolfShot3D
// Circular wind direction and speed widget

import SwiftUI

struct WindIndicatorView: View {
    let wind: WindCondition
    @State private var animationAngle: Double = 0

    var body: some View {
        ZStack {
            // Outer ring
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 1.5)

            // Cardinal directions
            ForEach(cardinals, id: \.label) { cardinal in
                Text(cardinal.label)
                    .font(.system(size: 8, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .offset(cardinalOffset(cardinal.angle))
            }

            // Wind direction arrow
            ArrowShape()
                .fill(arrowColor)
                .frame(width: 8, height: 26)
                .rotationEffect(.degrees(wind.directionDegrees))
                .shadow(color: .black.opacity(0.4), radius: 2)

            // Center circle + speed
            Circle()
                .fill(.black.opacity(0.6))
                .frame(width: 32, height: 32)

            VStack(spacing: 0) {
                Text(String(format: "%.0f", wind.speedMPH))
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("mph")
                    .font(.system(size: 7))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .background(
            Circle()
                .fill(.black.opacity(0.55))
        )
    }

    // MARK: - Cardinal Directions

    private struct Cardinal {
        let label: String
        let angle: Double
    }

    private let cardinals = [
        Cardinal(label: "N", angle: 0),
        Cardinal(label: "E", angle: 90),
        Cardinal(label: "S", angle: 180),
        Cardinal(label: "W", angle: 270)
    ]

    private func cardinalOffset(_ degrees: Double) -> CGSize {
        let r: Double = 26
        let rad = (degrees - 90) * .pi / 180
        return CGSize(width: cos(rad) * r, height: sin(rad) * r)
    }

    // MARK: - Arrow Color (based on wind speed)

    private var arrowColor: Color {
        switch wind.speedMPH {
        case ..<5:   return .green
        case ..<10:  return .yellow
        case ..<20:  return .orange
        default:     return .red
        }
    }
}

// MARK: - Arrow Shape

struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let cx = rect.midX

        // Arrowhead at top
        path.move(to: CGPoint(x: cx, y: 0))
        path.addLine(to: CGPoint(x: cx + w * 0.4, y: h * 0.35))
        path.addLine(to: CGPoint(x: cx + w * 0.15, y: h * 0.35))
        path.addLine(to: CGPoint(x: cx + w * 0.15, y: h))
        path.addLine(to: CGPoint(x: cx - w * 0.15, y: h))
        path.addLine(to: CGPoint(x: cx - w * 0.15, y: h * 0.35))
        path.addLine(to: CGPoint(x: cx - w * 0.4, y: h * 0.35))
        path.closeSubpath()
        return path
    }
}

// MARK: - Detailed Wind Card

struct WindDetailCard: View {
    let wind: WindCondition

    var body: some View {
        HStack(spacing: 12) {
            WindIndicatorView(wind: wind)
                .frame(width: 60, height: 60)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(String(format: "%.0f mph", wind.speedMPH))
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text(wind.compassDirection)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                }
                HStack {
                    Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                    Text(String(format: "Gusts %.0f mph", wind.gustMPH))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                Text(windEffect)
                    .font(.caption)
                    .foregroundStyle(windEffectColor)
            }
        }
        .padding(12)
        .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
    }

    private var windEffect: String {
        switch wind.speedMPH {
        case ..<3:   return "Calm – no adjustment needed"
        case ..<8:   return "Light – minimal effect"
        case ..<15:  return "Moderate – adjust 1-2 clubs"
        case ..<25:  return "Strong – adjust 2-3 clubs"
        default:     return "Very strong – difficult conditions"
        }
    }

    private var windEffectColor: Color {
        switch wind.speedMPH {
        case ..<3:   return .green
        case ..<8:   return .green
        case ..<15:  return .yellow
        case ..<25:  return .orange
        default:     return .red
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack(spacing: 20) {
            WindIndicatorView(wind: WindCondition(speedMPH: 12, directionDegrees: 225, gustMPH: 18))
                .frame(width: 80, height: 80)

            WindDetailCard(wind: WindCondition(speedMPH: 12, directionDegrees: 225, gustMPH: 18))
                .padding()
        }
    }
}
