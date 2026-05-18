// DistanceCalculator.swift
// GolfShot3D

import Foundation
import CoreLocation

/// Haversine-based GPS distance calculations
struct DistanceCalculator {

    static let metersPerYard: Double = 0.9144

    // MARK: - Haversine Formula

    /// Calculate distance in meters between two coordinates using the Haversine formula
    static func haversineDistance(
        from: GolfCoordinate,
        to: GolfCoordinate
    ) -> Double {
        let R = 6_371_000.0  // Earth's radius in meters

        let lat1 = from.latitude  * .pi / 180
        let lat2 = to.latitude    * .pi / 180
        let dLat = (to.latitude  - from.latitude)  * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180

        let a = sin(dLat/2) * sin(dLat/2)
            + cos(lat1) * cos(lat2) * sin(dLon/2) * sin(dLon/2)
        let c = 2 * atan2(sqrt(a), sqrt(1-a))

        return R * c
    }

    /// Distance in yards between two coordinates
    static func distanceInYards(from: GolfCoordinate, to: GolfCoordinate) -> Double {
        haversineDistance(from: from, to: to) / metersPerYard
    }

    /// Distance in yards from a CLLocation to a GolfCoordinate
    static func distanceInYards(from location: CLLocation, to coord: GolfCoordinate) -> Double {
        let fromCoord = GolfCoordinate(clLocation: location)
        return distanceInYards(from: fromCoord, to: coord)
    }

    // MARK: - Bearing

    /// Calculate bearing (degrees) from one coordinate to another
    /// 0 = North, 90 = East, 180 = South, 270 = West
    static func bearing(from: GolfCoordinate, to: GolfCoordinate) -> Double {
        let lat1 = from.latitude  * .pi / 180
        let lat2 = to.latitude    * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180

        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)

        let bearingRad = atan2(y, x)
        return (bearingRad * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }

    // MARK: - Green Distances

    struct GreenDistances {
        let toFront: Double     // yards
        let toCenter: Double    // yards
        let toBack: Double      // yards
        let toPin: Double       // yards
    }

    static func greenDistances(
        from location: CLLocation,
        hole: GolfHole
    ) -> GreenDistances {
        let fromCoord = GolfCoordinate(clLocation: location)
        return GreenDistances(
            toFront:  distanceInYards(from: fromCoord, to: hole.greenFront),
            toCenter: distanceInYards(from: fromCoord, to: hole.greenCenter),
            toBack:   distanceInYards(from: fromCoord, to: hole.greenBack),
            toPin:    distanceInYards(from: fromCoord, to: hole.pin)
        )
    }

    // MARK: - Coordinate Offset

    /// Returns a new coordinate offset by the given delta in meters
    static func coordinate(
        from base: GolfCoordinate,
        northMeters: Double,
        eastMeters: Double
    ) -> GolfCoordinate {
        let latOffset = northMeters / 111_320.0
        let lonOffset = eastMeters / (111_320.0 * cos(base.latitude * .pi / 180))
        return GolfCoordinate(
            latitude:  base.latitude  + latOffset,
            longitude: base.longitude + lonOffset,
            altitude:  base.altitude
        )
    }

    /// Generate a coordinate that is `yards` yards in the direction `bearing` from base
    static func coordinate(
        from base: GolfCoordinate,
        yards: Double,
        bearing: Double
    ) -> GolfCoordinate {
        let meters = yards * metersPerYard
        let northMeters = meters * cos(bearing * .pi / 180)
        let eastMeters  = meters * sin(bearing * .pi / 180)
        return coordinate(from: base, northMeters: northMeters, eastMeters: eastMeters)
    }

    // MARK: - Elevation Helpers

    /// Elevation change between two coordinates in feet
    static func elevationChange(from: GolfCoordinate, to: GolfCoordinate) -> Double {
        (to.altitude - from.altitude) * 3.28084  // Convert meters to feet
    }

    /// Adjusted distance accounting for elevation (10 yards per 30 feet elevation gain)
    static func elevationAdjustedDistance(yards: Double, elevationChangeFeet: Double) -> Double {
        yards + (elevationChangeFeet / 30.0) * 10.0
    }
}
