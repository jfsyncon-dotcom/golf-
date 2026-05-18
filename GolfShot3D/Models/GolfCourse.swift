// GolfCourse.swift
// GolfShot3D

import Foundation
import CoreLocation

/// Represents an entire golf course
struct GolfCourse: Identifiable, Codable {
    let id: UUID
    let name: String
    let location: String
    let country: String
    let courseRating: Double       // e.g. 74.2
    let slopeRating: Int           // e.g. 137
    let holes: [GolfHole]

    var totalPar: Int { holes.reduce(0) { $0 + $1.par } }
    var totalYardage: Int { holes.reduce(0) { $0 + $1.yardage } }
}

/// A single hole on the course
struct GolfHole: Identifiable, Codable {
    let id: UUID
    let number: Int                 // 1-18
    let par: Int                    // 3, 4, or 5
    let strokeIndex: Int            // 1-18 handicap order
    let yardage: Int                // from championship tees (yards)
    let teeBox: GolfCoordinate
    let greenCenter: GolfCoordinate
    let greenFront: GolfCoordinate
    let greenBack: GolfCoordinate
    let pin: GolfCoordinate         // Current pin position
    let hazards: [HoleHazard]
    let geometry: HoleGeometry

    var description: String {
        "Hole \(number) | Par \(par) | \(yardage) yds"
    }
}

/// Describes the physical geometry/layout of a hole for 3D rendering
struct HoleGeometry: Codable {
    let fairwayWidth: Double        // yards
    let fairwayLength: Double       // yards
    let doglegs: [DoglegsPoint]     // waypoints for the fairway
    let greenRadius: Double         // yards
    let elevationChange: Double     // feet (positive = uphill)
    let terrain: TerrainType

    enum TerrainType: String, Codable {
        case links       = "Links"
        case parkland    = "Parkland"
        case desert      = "Desert"
        case mountain    = "Mountain"
        case coastal     = "Coastal"
    }
}

/// A waypoint that describes a bend in the fairway
struct DoglegsPoint: Codable {
    let fractionFromTee: Double     // 0.0 = tee, 1.0 = green
    let offsetYards: Double         // lateral offset (negative = left)
}

/// A hazard on a hole
struct HoleHazard: Identifiable, Codable {
    let id: UUID
    let type: HazardType
    let center: GolfCoordinate
    let radiusYards: Double
    let description: String

    enum HazardType: String, Codable {
        case bunker = "Bunker"
        case water  = "Water"
        case trees  = "Trees"
        case outOfBounds = "OOB"
    }
}

/// Wind conditions at the course
struct WindCondition: Codable {
    let speedMPH: Double
    let directionDegrees: Double    // 0 = N, 90 = E, 180 = S, 270 = W
    let gustMPH: Double

    var compassDirection: String {
        let dirs = ["N","NNE","NE","ENE","E","ESE","SE","SSE",
                    "S","SSW","SW","WSW","W","WNW","NW","NNW"]
        let index = Int((directionDegrees + 11.25) / 22.5) % 16
        return dirs[index]
    }

    var description: String {
        String(format: "%.0f mph %@", speedMPH, compassDirection)
    }
}

/// Weather at current location
struct WeatherCondition: Codable {
    let temperatureFahrenheit: Double
    let humidity: Double            // 0-1
    let pressure: Double            // mb
    let wind: WindCondition
    let conditions: String          // "Sunny", "Partly Cloudy", etc.
}
