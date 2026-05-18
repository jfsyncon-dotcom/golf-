// Shot.swift
// GolfShot3D

import Foundation
import CoreLocation

/// Represents a single golf shot
struct Shot: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let club: GolfClub
    let startCoordinate: GolfCoordinate
    var endCoordinate: GolfCoordinate?
    let carryDistance: Double      // yards
    let totalDistance: Double      // yards (with roll)
    let shotNumber: Int            // Within the hole
    let holeNumber: Int
    var note: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        club: GolfClub,
        startCoordinate: GolfCoordinate,
        endCoordinate: GolfCoordinate? = nil,
        carryDistance: Double = 0,
        totalDistance: Double = 0,
        shotNumber: Int,
        holeNumber: Int,
        note: String = ""
    ) {
        self.id = id
        self.timestamp = timestamp
        self.club = club
        self.startCoordinate = startCoordinate
        self.endCoordinate = endCoordinate
        self.carryDistance = carryDistance
        self.totalDistance = totalDistance
        self.shotNumber = shotNumber
        self.holeNumber = holeNumber
        self.note = note
    }

    var displayDistance: String {
        if totalDistance > 0 {
            return String(format: "%.0f yds", totalDistance)
        } else if club == .putter {
            return "Putt"
        } else {
            return String(format: "~%.0f yds", Double(club.averageDistance))
        }
    }

    var resultDescription: String {
        switch club.category {
        case .putter:
            return "Putt"
        case .wedges:
            if totalDistance < 30 { return "Chip" }
            if totalDistance < 60 { return "Pitch" }
            return "Wedge Shot"
        default:
            return "\(club.rawValue)"
        }
    }
}

/// Lightweight coordinate for golf positions (avoids CoreLocation Codable issues)
struct GolfCoordinate: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    let altitude: Double

    init(latitude: Double, longitude: Double, altitude: Double = 0) {
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
    }

    init(clLocation: CLLocation) {
        self.latitude = clLocation.coordinate.latitude
        self.longitude = clLocation.coordinate.longitude
        self.altitude = clLocation.altitude
    }

    var clLocation: CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            altitude: altitude,
            horizontalAccuracy: 5,
            verticalAccuracy: 5,
            timestamp: Date()
        )
    }

    var clCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/// Shot lie condition
enum ShotLie: String, Codable, CaseIterable {
    case tee       = "Tee"
    case fairway   = "Fairway"
    case rough     = "Rough"
    case deepRough = "Deep Rough"
    case bunker    = "Bunker"
    case green     = "Green"
    case fringe    = "Fringe"
    case water     = "Water"
    case trees     = "Trees"
    case cart      = "Cart Path"
}
