// ClubSelectorView.swift
// GolfShot3D
// Bottom sheet club picker with distance estimates

import SwiftUI

struct ClubSelectorView: View {
    @Environment(LocationViewModel.self) private var locationVM
    @Environment(RoundViewModel.self) private var roundVM
    @Environment(\.dismiss) private var dismiss

    var onSelectClub: (GolfClub) -> Void

    @State private var selectedCategory: ClubCategory = .woods

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Distance context header
                if let pinDist = locationVM.distanceToPin {
                    distanceContextHeader(pinDistance: pinDist)
                }

                // Category picker
                Picker("Category", selection: $selectedCategory) {
                    ForEach(ClubCategory.allCases, id: \.self) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                // Club grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 10) {
                        ForEach(selectedCategory.clubs) { club in
                            ClubCell(
                                club: club,
                                targetDistance: locationVM.distanceToPin
                            ) {
                                onSelectClub(club)
                                dismiss()
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Select Club")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        roundVM.cancelPendingShot()
                        dismiss()
                    }
                }
            }
        }
    }

    private func distanceContextHeader(pinDistance: Double) -> some View {
        HStack(spacing: 20) {
            distanceItem("Pin", String(format: "%.0f yds", pinDistance), .red)
            if let front = locationVM.distanceToFront {
                distanceItem("Front", String(format: "%.0f", front), .green)
            }
            if let center = locationVM.distanceToCenter {
                distanceItem("Center", String(format: "%.0f", center), .white)
            }
            if let back = locationVM.distanceToBack {
                distanceItem("Back", String(format: "%.0f", back), .orange)
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
    }

    private func distanceItem(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Club Cell

struct ClubCell: View {
    let club: GolfClub
    let targetDistance: Double?
    let onSelect: () -> Void

    private var isRecommended: Bool {
        guard let target = targetDistance, club != .putter else { return false }
        let dist = Double(club.averageDistance)
        return abs(dist - target) < 10
    }

    private var differenceText: String? {
        guard let target = targetDistance, club != .putter else { return nil }
        let diff = Int(Double(club.averageDistance) - target)
        if diff > 0 { return "+\(diff)" }
        if diff < 0 { return "\(diff)" }
        return "Even"
    }

    private var differenceColor: Color {
        guard let target = targetDistance else { return .secondary }
        let diff = Double(club.averageDistance) - target
        if abs(diff) <= 10 { return .green }
        if abs(diff) <= 25 { return .orange }
        return .secondary
    }

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 4) {
                // Club short name badge
                Text(club.shortName)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .frame(width: 44, height: 44)
                    .background(isRecommended ? Color.green.opacity(0.2) : Color(.systemGray5),
                                in: Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(isRecommended ? Color.green : .clear, lineWidth: 2)
                    )

                Text("\(club.averageDistance) yds")
                    .font(.caption.bold())
                    .foregroundStyle(.primary)

                if let diff = differenceText {
                    Text(diff)
                        .font(.system(size: 10))
                        .foregroundStyle(differenceColor)
                } else {
                    Text(club.rawValue)
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                if isRecommended {
                    Text("Recommended")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.green)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 10))
            .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Quick Club Picker (compact version for toolbar)

struct QuickClubPicker: View {
    @Binding var selectedClub: GolfClub
    let onConfirm: (GolfClub) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(GolfClub.allCases) { club in
                        Button {
                            selectedClub = club
                        } label: {
                            Text(club.shortName)
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    selectedClub == club ? Color.green : Color(.systemGray5),
                                    in: Capsule()
                                )
                                .foregroundStyle(selectedClub == club ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)
            }

            Button {
                onConfirm(selectedClub)
            } label: {
                Text("Log")
                    .font(.caption.bold())
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.green, in: Capsule())
                    .foregroundStyle(.white)
            }
        }
    }
}

#Preview {
    ClubSelectorView(onSelectClub: { _ in })
        .environment(LocationViewModel())
        .environment(RoundViewModel())
}
