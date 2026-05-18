// LocationViewModel.swift
// GolfShot3D
// Observable wrapper for GPS location and distance-to-green calculations

import Foundation
import CoreLocation
import Observation

@Observable
final class LocationViewModel: LocationServiceDelegate {

    // MARK: - Observable State

    var currentLocation: CLLocation?
    var isAuthorized: Bool = false
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var locationError: String?
    var isUpdatingLocation: Bool = false

    // Distances to current hole's green features
    var distanceToFront: Double?
    var distanceToCenter: Double?
    var distanceToBack: Double?
    var distanceToPin: Double?
    var bearingToPin: Double?

    // Currently tracked hole
    var trackedHole: GolfHole?

    // MARK: - Private

    private let locationService = LocationService()
    private var updateTask: Task<Void, Never>?

    // MARK: - Init

    init() {
        locationService.delegate = self
    }

    deinit {
        updateTask?.cancel()
        locationService.stopUpdating()
    }

    // MARK: - Public API

    func requestAuthorization() {
        locationService.requestAuthorization()
    }

    func startTracking(hole: GolfHole) {
        trackedHole = hole
        if !isUpdatingLocation {
            locationService.startUpdating()
            isUpdatingLocation = true
        }
    }

    func stopTracking() {
        locationService.stopUpdating()
        isUpdatingLocation = false
        clearDistances()
    }

    func setTrackedHole(_ hole: GolfHole) {
        trackedHole = hole
        refreshDistances()
    }

    // MARK: - Distance Display Helpers

    var formattedDistanceToPin: String {
        guard let d = distanceToPin else { return "---" }
        return String(format: "%.0f yds", d)
    }

    var formattedDistanceToFront: String {
        guard let d = distanceToFront else { return "---" }
        return String(format: "%.0f yds", d)
    }

    var formattedDistanceToCenter: String {
        guard let d = distanceToCenter else { return "---" }
        return String(format: "%.0f yds", d)
    }

    var formattedDistanceToBack: String {
        guard let d = distanceToBack else { return "---" }
        return String(format: "%.0f yds", d)
    }

    var locationAccuracyDescription: String {
        guard let loc = currentLocation else { return "No Signal" }
        let acc = loc.horizontalAccuracy
        switch acc {
        case ..<5:   return "Excellent (\(Int(acc))m)"
        case ..<10:  return "Good (\(Int(acc))m)"
        case ..<20:  return "Fair (\(Int(acc))m)"
        default:     return "Poor (\(Int(acc))m)"
        }
    }

    var hasGoodAccuracy: Bool {
        guard let loc = currentLocation else { return false }
        return loc.horizontalAccuracy < 15
    }

    var currentCoordinate: GolfCoordinate? {
        currentLocation.map { GolfCoordinate(clLocation: $0) }
    }

    // MARK: - LocationServiceDelegate

    func locationService(_ service: LocationService, didUpdateLocation location: CLLocation) {
        currentLocation = location
        locationError = nil
        refreshDistances()
    }

    func locationService(_ service: LocationService, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                locationError = "Location access denied. Enable in Settings."
            case .locationUnknown:
                locationError = "Determining location..."
            case .network:
                locationError = "Network error getting location."
            default:
                locationError = "Location error: \(clError.localizedDescription)"
            }
        } else {
            locationError = error.localizedDescription
        }
    }

    func locationServiceDidChangeAuthorization(_ service: LocationService, authorized: Bool) {
        isAuthorized = authorized
        authorizationStatus = service.authorizationStatus
        if authorized {
            locationService.startUpdating()
            isUpdatingLocation = true
        }
    }

    // MARK: - Private Helpers

    private func refreshDistances() {
        guard let location = currentLocation, let hole = trackedHole else {
            clearDistances()
            return
        }

        let distances = DistanceCalculator.greenDistances(from: location, hole: hole)
        distanceToFront  = distances.toFront
        distanceToCenter = distances.toCenter
        distanceToBack   = distances.toBack
        distanceToPin    = distances.toPin

        let fromCoord = GolfCoordinate(clLocation: location)
        bearingToPin = DistanceCalculator.bearing(from: fromCoord, to: hole.pin)
    }

    private func clearDistances() {
        distanceToFront  = nil
        distanceToCenter = nil
        distanceToBack   = nil
        distanceToPin    = nil
        bearingToPin     = nil
    }

    // MARK: - Simulated Location (for development/preview)

    func simulateLocation(near coordinate: GolfCoordinate) {
        let jitter = { Double.random(in: -0.0003...0.0003) }
        let simLocation = CLLocation(
            coordinate: CLLocationCoordinate2D(
                latitude:  coordinate.latitude  + jitter(),
                longitude: coordinate.longitude + jitter()
            ),
            altitude: coordinate.altitude,
            horizontalAccuracy: 5,
            verticalAccuracy: 5,
            timestamp: Date()
        )
        currentLocation = simLocation
        isAuthorized = true
        refreshDistances()
    }
}
