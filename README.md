# GolfShot3D

A full-featured 3D golf tracking iOS app built with SwiftUI and SceneKit.

## Requirements

- Xcode 15.0+
- iOS 17.0+ deployment target
- Swift 5.9+
- Physical device or Simulator with location support

## Features

- **3D Hole Overview** — SceneKit terrain with procedural elevation, fairway, rough, green, bunkers, and water
- **Real-time GPS Distances** — CoreLocation integration showing front/center/back of green and pin distance
- **Shot Tracking** — Log each shot with club selection and GPS coordinates
- **Scorecard** — Full 18-hole scorecard with front/back nine totals and handicap differential
- **Interactive Camera** — Pinch to zoom, pan to rotate, double-tap to reset
- **Shot Trajectory Arc** — Animated parabolic ball flight with particle trail
- **Wind Indicator** — Circular compass showing wind speed and direction
- **Elevation Legend** — Color-coded terrain legend with slope-adjusted distance

## Setup

1. Open `GolfShot3D.xcodeproj` in Xcode 15 or later.
2. Select your development team in **Signing & Capabilities**.
3. Set the bundle identifier (default: `com.golfshot3d.app`).
4. Build and run on a physical iPhone for GPS features (Simulator works for UI).

## Project Structure

```
GolfShot3D/
├── GolfShot3DApp.swift          # App entry point (@main)
├── ContentView.swift            # Root view
├── Models/
│   ├── GolfCourse.swift         # Course, Hole, HoleGeometry, Hazard, Wind models
│   ├── Shot.swift               # Shot model + GolfCoordinate
│   ├── Round.swift              # Round + HoleScore models
│   └── GolfClub.swift           # Club enum with distances and loft data
├── Views/
│   ├── MainTabView.swift        # TabView + CourseSelectionView + StartRoundSheet
│   ├── CourseMapView.swift      # Main 3D hole view with HUD
│   ├── HoleView3D.swift         # SCNView UIViewRepresentable wrapper
│   ├── ScorecardView.swift      # Full round scorecard
│   ├── ShotLogView.swift        # Shot history with filtering
│   ├── ClubSelectorView.swift   # Club picker bottom sheet
│   ├── DistanceOverlayView.swift # GPS distance HUD
│   ├── WindIndicatorView.swift  # Wind compass widget
│   └── ElevationLegendView.swift # Elevation color legend
├── ViewModels/
│   ├── RoundViewModel.swift     # Main game state (@Observable)
│   ├── LocationViewModel.swift  # GPS + distance calculations (@Observable)
│   └── CourseViewModel.swift    # Course data + scene building (@Observable)
├── Scene/
│   ├── HoleSceneBuilder.swift   # SceneKit scene construction
│   ├── TerrainGenerator.swift   # Procedural terrain mesh with vertex colors
│   ├── ShotAnimator.swift       # Parabolic shot arc animation + particles
│   └── CameraController.swift  # Camera with pinch/pan/rotate gestures
├── Services/
│   ├── LocationService.swift    # CLLocationManager wrapper
│   ├── DistanceCalculator.swift # Haversine GPS math
│   ├── WeatherService.swift     # Mock wind/weather service
│   └── CourseDataService.swift  # Sample data for 3 courses
└── Resources/
    └── Info.plist               # Location permission descriptions
```

## Sample Courses

Three courses are included with full 18-hole data:

| Course | Location | Par | Rating | Slope |
|--------|----------|-----|--------|-------|
| Augusta National Golf Club | Augusta, GA | 72 | 76.2 | 148 |
| Pebble Beach Golf Links | Pebble Beach, CA | 72 | 75.5 | 145 |
| The Old Course at St Andrews | St Andrews, Scotland | 72 | 72.1 | 132 |

## Architecture

- **SwiftUI + @Observable** — Modern reactive UI without Combine boilerplate
- **SceneKit** — 3D rendering for hole terrain, hazards, and shot animation
- **CoreLocation** — Real-time GPS with Haversine distance calculations
- **MVVM** — ViewModels are `@Observable` final classes injected via `@Environment`

## Key Implementation Notes

### TerrainGenerator
Generates a 50x80 vertex grid with multi-octave smooth noise for elevation. Vertex colors transition from bright fairway green through dark rough to olive/brown at high elevations. Height suppression near the fairway center keeps it relatively flat.

### HoleSceneBuilder
Constructs: terrain base, fairway box, rough box, SCNCylinder green with fringe torus, pin pole + animated flag, hazard nodes (bunkers = sand cylinders, water = semi-transparent blue boxes with pulse animation, trees = procedural clusters), distance rings at 100/150/200/250 yards with labels, player marker sphere with pulse animation.

### ShotAnimator
Builds waypoints along a parabolic arc (`y = apex * 4t(1-t)`) with `SCNAction.sequence` moving the ball through each segment. Adds a particle system trail on launch. Includes landing bounce and gentle roll.

### LocationViewModel
Full `CLLocationManagerDelegate` implementation. Filters readings with >50m horizontal accuracy. Updates all four green distances (front/center/back/pin) on every GPS update using Haversine math.

## License

MIT License — see LICENSE file.
