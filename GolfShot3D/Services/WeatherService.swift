// WeatherService.swift
// GolfShot3D
// Mock weather/wind data service with realistic simulation

import Foundation
import CoreLocation
import Observation

@Observable
final class WeatherService {

    private(set) var currentWeather: WeatherCondition = WeatherService.defaultWeather()
    private(set) var isLoading: Bool = false
    private(set) var lastUpdated: Date?

    private var updateTimer: Timer?

    // MARK: - Init / Deinit

    init() {
        currentWeather = WeatherService.defaultWeather()
    }

    deinit {
        updateTimer?.invalidate()
    }

    // MARK: - Public API

    func startUpdating(for location: CLLocation?) {
        fetchWeather(for: location)
        updateTimer?.invalidate()
        updateTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            self?.fetchWeather(for: location)
        }
    }

    func stopUpdating() {
        updateTimer?.invalidate()
        updateTimer = nil
    }

    func refresh(for location: CLLocation?) {
        fetchWeather(for: location)
    }

    // MARK: - Private

    private func fetchWeather(for location: CLLocation?) {
        isLoading = true
        // Simulate async weather fetch with mock data
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self else { return }
            self.currentWeather = WeatherService.simulateWeather(for: location)
            self.lastUpdated = Date()
            self.isLoading = false
        }
    }

    // MARK: - Mock Data Generation

    static func defaultWeather() -> WeatherCondition {
        WeatherCondition(
            temperatureFahrenheit: 72,
            humidity: 0.55,
            pressure: 1013.25,
            wind: WindCondition(speedMPH: 8, directionDegrees: 225, gustMPH: 12),
            conditions: "Partly Cloudy"
        )
    }

    static func simulateWeather(for location: CLLocation?) -> WeatherCondition {
        // Use location latitude to vary the mock weather slightly
        let latSeed = location.map { abs($0.coordinate.latitude) } ?? 35.0
        let rand: (Double, Double) -> Double = { lo, hi in
            let seed = (latSeed * 1234.567).truncatingRemainder(dividingBy: 1)
            return lo + seed * (hi - lo)
        }

        let windSpeed   = Double.random(in: 3...22)
        let windDir     = Double.random(in: 0...359)
        let gustSpeed   = windSpeed + Double.random(in: 2...8)
        let temp        = rand(58, 85)
        let humidity    = Double.random(in: 0.3...0.8)
        let pressure    = Double.random(in: 1005...1025)

        let conditionOptions = ["Sunny", "Partly Cloudy", "Mostly Cloudy", "Overcast", "Clear"]
        let condition = conditionOptions[Int(windSpeed * 17) % conditionOptions.count]

        return WeatherCondition(
            temperatureFahrenheit: temp,
            humidity: humidity,
            pressure: pressure,
            wind: WindCondition(
                speedMPH: windSpeed,
                directionDegrees: windDir,
                gustMPH: gustSpeed
            ),
            conditions: condition
        )
    }

    // MARK: - Wind Effect on Distance

    /// Returns adjusted distance in yards based on wind
    /// headwind reduces distance, tailwind increases it
    static func windAdjustedDistance(
        yards: Double,
        wind: WindCondition,
        shotBearing: Double
    ) -> Double {
        // Angle between shot direction and wind direction
        let angleDiff = abs(wind.directionDegrees - shotBearing)
        let normalizedAngle = min(angleDiff, 360 - angleDiff)
        // Component of wind in shot direction (cos of angle)
        let windComponent = cos(normalizedAngle * .pi / 180) * wind.speedMPH
        // Rule of thumb: ~1 yard per mph of head/tailwind per 100 yards
        let adjustment = (windComponent / 10.0) * (yards / 100.0) * 2.5
        return yards + adjustment
    }

    /// Club recommendation considering wind
    static func recommendedClub(
        targetYards: Double,
        wind: WindCondition,
        shotBearing: Double
    ) -> GolfClub {
        let adjustedYards = windAdjustedDistance(yards: targetYards, wind: wind, shotBearing: shotBearing)
        // Find club with closest average distance
        return GolfClub.allCases
            .filter { $0 != .putter }
            .min(by: { abs(Double($0.averageDistance) - adjustedYards) < abs(Double($1.averageDistance) - adjustedYards) })
            ?? .sevenIron
    }
}
