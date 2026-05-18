// GolfClub.swift
// GolfShot3D

import Foundation

enum GolfClub: String, CaseIterable, Codable, Identifiable {
    // Woods
    case driver = "Driver"
    case threeWood = "3 Wood"
    case fiveWood = "5 Wood"

    // Hybrids
    case threeHybrid = "3 Hybrid"
    case fourHybrid = "4 Hybrid"
    case fiveHybrid = "5 Hybrid"

    // Irons
    case threeIron = "3 Iron"
    case fourIron = "4 Iron"
    case fiveIron = "5 Iron"
    case sixIron = "6 Iron"
    case sevenIron = "7 Iron"
    case eightIron = "8 Iron"
    case nineIron = "9 Iron"

    // Wedges
    case pitchingWedge = "PW"
    case gapWedge = "GW"
    case sandWedge = "SW"
    case lobWedge = "LW"

    // Putter
    case putter = "Putter"

    var id: String { rawValue }

    /// Average carry distance in yards for a mid-handicap golfer (male)
    var averageDistance: Int {
        switch self {
        case .driver:       return 230
        case .threeWood:    return 210
        case .fiveWood:     return 195
        case .threeHybrid:  return 185
        case .fourHybrid:   return 175
        case .fiveHybrid:   return 165
        case .threeIron:    return 160
        case .fourIron:     return 150
        case .fiveIron:     return 140
        case .sixIron:      return 130
        case .sevenIron:    return 120
        case .eightIron:    return 110
        case .nineIron:     return 100
        case .pitchingWedge: return 90
        case .gapWedge:     return 80
        case .sandWedge:    return 70
        case .lobWedge:     return 55
        case .putter:       return 0
        }
    }

    /// Typical loft angle in degrees
    var loftDegrees: Double {
        switch self {
        case .driver:       return 10.5
        case .threeWood:    return 15.0
        case .fiveWood:     return 18.0
        case .threeHybrid:  return 19.0
        case .fourHybrid:   return 22.0
        case .fiveHybrid:   return 25.0
        case .threeIron:    return 21.0
        case .fourIron:     return 24.0
        case .fiveIron:     return 27.0
        case .sixIron:      return 30.0
        case .sevenIron:    return 34.0
        case .eightIron:    return 38.0
        case .nineIron:     return 42.0
        case .pitchingWedge: return 46.0
        case .gapWedge:     return 50.0
        case .sandWedge:    return 54.0
        case .lobWedge:     return 60.0
        case .putter:       return 4.0
        }
    }

    var category: ClubCategory {
        switch self {
        case .driver, .threeWood, .fiveWood:
            return .woods
        case .threeHybrid, .fourHybrid, .fiveHybrid:
            return .hybrids
        case .threeIron, .fourIron, .fiveIron, .sixIron, .sevenIron, .eightIron, .nineIron:
            return .irons
        case .pitchingWedge, .gapWedge, .sandWedge, .lobWedge:
            return .wedges
        case .putter:
            return .putter
        }
    }

    var icon: String {
        switch category {
        case .woods:   return "figure.golf"
        case .hybrids: return "figure.golf"
        case .irons:   return "figure.golf"
        case .wedges:  return "figure.golf"
        case .putter:  return "figure.golf"
        }
    }

    var shortName: String {
        switch self {
        case .driver:        return "DR"
        case .threeWood:     return "3W"
        case .fiveWood:      return "5W"
        case .threeHybrid:   return "3H"
        case .fourHybrid:    return "4H"
        case .fiveHybrid:    return "5H"
        case .threeIron:     return "3I"
        case .fourIron:      return "4I"
        case .fiveIron:      return "5I"
        case .sixIron:       return "6I"
        case .sevenIron:     return "7I"
        case .eightIron:     return "8I"
        case .nineIron:      return "9I"
        case .pitchingWedge: return "PW"
        case .gapWedge:      return "GW"
        case .sandWedge:     return "SW"
        case .lobWedge:      return "LW"
        case .putter:        return "PT"
        }
    }
}

enum ClubCategory: String, CaseIterable {
    case woods   = "Woods"
    case hybrids = "Hybrids"
    case irons   = "Irons"
    case wedges  = "Wedges"
    case putter  = "Putter"

    var clubs: [GolfClub] {
        GolfClub.allCases.filter { $0.category == self }
    }
}
