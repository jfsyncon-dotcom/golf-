// LocationService.swift
// GolfShot3D
// CoreLocation wrapper providing GPS coordinates and distance calculations

import Foundation
import CoreLocation

// MARK: - Location Service Delegate Protocol

protocol LocationServiceDelegate: AnyObject {
    func locationService(_ service: LocationService, didUpdateLocation location: CLLocation)
    func locationService(_ service: LocationService, didFailWithError error: Error)
    func locationServiceDidChangeAuthorization(_ service: LocationService, authorized: Bool)
}

// MARK: - Location Service

final class LocationService: NSObject {

    // MARK: - Properties

    private let manager = CLLocationManager()
    weak var delegate: LocationServiceDelegate?

    private(set) var currentLocation: CLLocation?
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    private(set) var isUpdating: Bool = false

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    // MARK: - Init

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 3.0  // Update every 3 meters
        manager.activityType = .fitness
        authorizationStatus = manager.authorizationStatus
    }

    // MARK: - Public API

    func requestAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    func startUpdating() {
        guard isAuthorized else {
            requestAuthorization()
            return
        }
        manager.startUpdatingLocation()
        isUpdating = true
    }

    func stopUpdating() {
        manager.stopUpdatingLocation()
        isUpdating = false
    }

    func requestSingleUpdate() {
        manager.requestLocation()
    }

    // MARK: - Distance Calculations

    func distanceToCoordinate(_ coordinate: GolfCoordinate) -> Double? {
        guard let current = currentLocation else { return nil }
        return DistanceCalculator.distanceInYards(from: current, to: coordinate)
    }

    func bearingToCoordinate(_ coordinate: GolfCoordinate) -> Double? {
        guard let current = currentLocation else { return nil }
        let from = GolfCoordinate(clLocation: current)
        return DistanceCalculator.bearing(from: from, to: coordinate)
    }

    func greenDistances(for hole: GolfHole) -> DistanceCalculator.GreenDistances? {
        guard let current = currentLocation else { return nil }
        return DistanceCalculator.greenDistances(from: current, hole: hole)
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        // Filter out low-accuracy readings
        guard location.horizontalAccuracy > 0, location.horizontalAccuracy < 50 else { return }
        currentLocation = location
        delegate?.locationService(self, didUpdateLocation: location)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        delegate?.locationService(self, didFailWithError: error)
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        let authorized = isAuthorized
        delegate?.locationServiceDidChangeAuthorization(self, authorized: authorized)
        if authorized && isUpdating {
            manager.startUpdatingLocation()
        }
    }
}
