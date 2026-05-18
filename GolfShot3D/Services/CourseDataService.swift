// CourseDataService.swift
// GolfShot3D
// Provides sample golf course data for Augusta National, Pebble Beach, and St Andrews

import Foundation
import CoreLocation

struct CourseDataService {

    // MARK: - Public API

    static let allCourses: [GolfCourse] = [
        augustaNational,
        pebbleBeach,
        stAndrews
    ]

    static func course(named name: String) -> GolfCourse? {
        allCourses.first { $0.name == name }
    }

    // MARK: - Augusta National Golf Club

    static let augustaNational: GolfCourse = {
        GolfCourse(
            id: UUID(uuidString: "A0000001-0000-0000-0000-000000000001")!,
            name: "Augusta National Golf Club",
            location: "Augusta, Georgia",
            country: "USA",
            courseRating: 76.2,
            slopeRating: 148,
            holes: augustaHoles()
        )
    }()

    // swiftlint:disable:next function_body_length
    private static func augustaHoles() -> [GolfHole] {
        // Base coordinate – 1st tee of Augusta National
        let base = GolfCoordinate(latitude: 33.5021, longitude: -82.0232)

        return [
            makeHole(
                number: 1, par: 4, strokeIndex: 9, yardage: 445,
                tee: base,
                greenCenter: offset(base, n: 380, e: 10),
                greenFront: offset(base, n: 365, e: 8),
                greenBack: offset(base, n: 400, e: 12),
                pin: offset(base, n: 385, e: 10),
                name: "Tea Olive",
                fairwayWidth: 38, elevChange: 28, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 310, e: 25), radius: 12, desc: "Right Fairway Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 360, e: -18), radius: 10, desc: "Left Greenside Bunker")
                ]
            ),
            makeHole(
                number: 2, par: 5, strokeIndex: 1, yardage: 575,
                tee: offset(base, n: 410, e: 10),
                greenCenter: offset(base, n: 820, e: -45),
                greenFront: offset(base, n: 805, e: -43),
                greenBack: offset(base, n: 840, e: -47),
                pin: offset(base, n: 825, e: -45),
                name: "Pink Dogwood",
                fairwayWidth: 42, elevChange: -28, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.55, offsetYards: -30)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 600, e: 15), radius: 18, desc: "Cross Bunkers"),
                    makeHazard(.bunker, center: offset(base, n: 800, e: -60), radius: 10, desc: "Left Greenside Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 835, e: -25), radius: 10, desc: "Right Greenside Bunker")
                ]
            ),
            makeHole(
                number: 3, par: 4, strokeIndex: 13, yardage: 350,
                tee: offset(base, n: 850, e: -50),
                greenCenter: offset(base, n: 1130, e: -70),
                greenFront: offset(base, n: 1115, e: -68),
                greenBack: offset(base, n: 1148, e: -72),
                pin: offset(base, n: 1133, e: -70),
                name: "Flowering Peach",
                fairwayWidth: 35, elevChange: -8, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 1125, e: -88), radius: 9, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 1120, e: -52), radius: 9, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 4, par: 3, strokeIndex: 17, yardage: 240,
                tee: offset(base, n: 1160, e: -72),
                greenCenter: offset(base, n: 1365, e: -80),
                greenFront: offset(base, n: 1350, e: -78),
                greenBack: offset(base, n: 1385, e: -82),
                pin: offset(base, n: 1368, e: -80),
                name: "Flowering Crab Apple",
                fairwayWidth: 30, elevChange: 12, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 1358, e: -95), radius: 11, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 1362, e: -65), radius: 11, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 5, par: 4, strokeIndex: 3, yardage: 495,
                tee: offset(base, n: 1390, e: -82),
                greenCenter: offset(base, n: 1790, e: -65),
                greenFront: offset(base, n: 1775, e: -63),
                greenBack: offset(base, n: 1810, e: -67),
                pin: offset(base, n: 1793, e: -65),
                name: "Magnolia",
                fairwayWidth: 40, elevChange: 20, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.45, offsetYards: 18)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 1780, e: -84), radius: 12, desc: "Left Greenside Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 1782, e: -46), radius: 12, desc: "Right Greenside Bunker")
                ]
            ),
            makeHole(
                number: 6, par: 3, strokeIndex: 15, yardage: 180,
                tee: offset(base, n: 1820, e: -68),
                greenCenter: offset(base, n: 1968, e: -90),
                greenFront: offset(base, n: 1953, e: -88),
                greenBack: offset(base, n: 1988, e: -92),
                pin: offset(base, n: 1971, e: -90),
                name: "Juniper",
                fairwayWidth: 28, elevChange: -26, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 1960, e: -106), radius: 13, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 1965, e: -76), radius: 10, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 7, par: 4, strokeIndex: 11, yardage: 450,
                tee: offset(base, n: 2000, e: -92),
                greenCenter: offset(base, n: 2340, e: -60),
                greenFront: offset(base, n: 2325, e: -58),
                greenBack: offset(base, n: 2360, e: -62),
                pin: offset(base, n: 2343, e: -60),
                name: "Pampas",
                fairwayWidth: 36, elevChange: 18, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.6, offsetYards: 30)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 2330, e: -80), radius: 10, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 2335, e: -42), radius: 10, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 8, par: 5, strokeIndex: 5, yardage: 570,
                tee: offset(base, n: 2370, e: -62),
                greenCenter: offset(base, n: 2820, e: -20),
                greenFront: offset(base, n: 2805, e: -18),
                greenBack: offset(base, n: 2840, e: -22),
                pin: offset(base, n: 2823, e: -20),
                name: "Yellow Jasmine",
                fairwayWidth: 44, elevChange: 35, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.5, offsetYards: 25)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 2808, e: -38), radius: 12, desc: "Left Greenside Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 2812, e: -2), radius: 12, desc: "Right Greenside Bunker")
                ]
            ),
            makeHole(
                number: 9, par: 4, strokeIndex: 7, yardage: 460,
                tee: offset(base, n: 2850, e: -22),
                greenCenter: offset(base, n: 3180, e: 15),
                greenFront: offset(base, n: 3162, e: 13),
                greenBack: offset(base, n: 3202, e: 17),
                pin: offset(base, n: 3183, e: 15),
                name: "Carolina Cherry",
                fairwayWidth: 38, elevChange: -36, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.65, offsetYards: -20)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 3170, e: -5), radius: 11, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 3175, e: 35), radius: 11, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 10, par: 4, strokeIndex: 10, yardage: 495,
                tee: offset(base, n: 3210, e: 18),
                greenCenter: offset(base, n: 3590, e: -30),
                greenFront: offset(base, n: 3572, e: -28),
                greenBack: offset(base, n: 3612, e: -32),
                pin: offset(base, n: 3593, e: -30),
                name: "Camellia",
                fairwayWidth: 40, elevChange: -100, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.35, offsetYards: -35)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 3580, e: -50), radius: 13, desc: "Left Greenside Bunker")
                ]
            ),
            makeHole(
                number: 11, par: 4, strokeIndex: 6, yardage: 520,
                tee: offset(base, n: 3620, e: -32),
                greenCenter: offset(base, n: 3990, e: -68),
                greenFront: offset(base, n: 3972, e: -66),
                greenBack: offset(base, n: 4012, e: -70),
                pin: offset(base, n: 3993, e: -68),
                name: "White Dogwood",
                fairwayWidth: 36, elevChange: 8, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.water, center: offset(base, n: 3988, e: -90), radius: 22, desc: "Rae's Creek"),
                    makeHazard(.bunker, center: offset(base, n: 3985, e: -42), radius: 10, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 12, par: 3, strokeIndex: 18, yardage: 155,
                tee: offset(base, n: 4020, e: -70),
                greenCenter: offset(base, n: 4142, e: -58),
                greenFront: offset(base, n: 4128, e: -56),
                greenBack: offset(base, n: 4158, e: -60),
                pin: offset(base, n: 4145, e: -58),
                name: "Golden Bell",
                fairwayWidth: 22, elevChange: 0, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.water, center: offset(base, n: 4108, e: -58), radius: 18, desc: "Rae's Creek Front"),
                    makeHazard(.bunker, center: offset(base, n: 4155, e: -72), radius: 8, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 4148, e: -40), radius: 8, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 13, par: 5, strokeIndex: 2, yardage: 510,
                tee: offset(base, n: 4170, e: -60),
                greenCenter: offset(base, n: 4530, e: -100),
                greenFront: offset(base, n: 4512, e: -98),
                greenBack: offset(base, n: 4552, e: -102),
                pin: offset(base, n: 4533, e: -100),
                name: "Azalea",
                fairwayWidth: 42, elevChange: -15, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.45, offsetYards: -40)],
                hazards: [
                    makeHazard(.water, center: offset(base, n: 4520, e: -120), radius: 20, desc: "Rae's Creek"),
                    makeHazard(.bunker, center: offset(base, n: 4525, e: -75), radius: 11, desc: "Right Greenside Bunker")
                ]
            ),
            makeHole(
                number: 14, par: 4, strokeIndex: 16, yardage: 440,
                tee: offset(base, n: 4560, e: -102),
                greenCenter: offset(base, n: 4880, e: -85),
                greenFront: offset(base, n: 4862, e: -83),
                greenBack: offset(base, n: 4902, e: -87),
                pin: offset(base, n: 4883, e: -85),
                name: "Chinese Fir",
                fairwayWidth: 40, elevChange: 20, terrain: .parkland,
                doglegs: [],
                hazards: []
            ),
            makeHole(
                number: 15, par: 5, strokeIndex: 4, yardage: 550,
                tee: offset(base, n: 4910, e: -87),
                greenCenter: offset(base, n: 5310, e: -60),
                greenFront: offset(base, n: 5292, e: -58),
                greenBack: offset(base, n: 5332, e: -62),
                pin: offset(base, n: 5313, e: -60),
                name: "Firethorn",
                fairwayWidth: 46, elevChange: -28, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.6, offsetYards: 20)],
                hazards: [
                    makeHazard(.water, center: offset(base, n: 5295, e: -60), radius: 25, desc: "Pond Front of Green"),
                    makeHazard(.bunker, center: offset(base, n: 5315, e: -80), radius: 10, desc: "Left Greenside Bunker")
                ]
            ),
            makeHole(
                number: 16, par: 3, strokeIndex: 14, yardage: 170,
                tee: offset(base, n: 5340, e: -62),
                greenCenter: offset(base, n: 5480, e: -90),
                greenFront: offset(base, n: 5462, e: -88),
                greenBack: offset(base, n: 5502, e: -92),
                pin: offset(base, n: 5483, e: -90),
                name: "Redbud",
                fairwayWidth: 25, elevChange: -5, terrain: .parkland,
                doglegs: [],
                hazards: [
                    makeHazard(.water, center: offset(base, n: 5450, e: -78), radius: 22, desc: "Pond"),
                    makeHazard(.bunker, center: offset(base, n: 5478, e: -110), radius: 9, desc: "Left Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 5482, e: -68), radius: 9, desc: "Right Bunker")
                ]
            ),
            makeHole(
                number: 17, par: 4, strokeIndex: 12, yardage: 440,
                tee: offset(base, n: 5510, e: -92),
                greenCenter: offset(base, n: 5820, e: -55),
                greenFront: offset(base, n: 5802, e: -53),
                greenBack: offset(base, n: 5842, e: -57),
                pin: offset(base, n: 5823, e: -55),
                name: "Nandina",
                fairwayWidth: 36, elevChange: 20, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.55, offsetYards: 25)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 5810, e: -38), radius: 12, desc: "Right Greenside Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 5812, e: -75), radius: 12, desc: "Left Greenside Bunker")
                ]
            ),
            makeHole(
                number: 18, par: 4, strokeIndex: 8, yardage: 465,
                tee: offset(base, n: 5850, e: -57),
                greenCenter: offset(base, n: 6185, e: -30),
                greenFront: offset(base, n: 6167, e: -28),
                greenBack: offset(base, n: 6207, e: -32),
                pin: offset(base, n: 6188, e: -30),
                name: "Holly",
                fairwayWidth: 42, elevChange: 35, terrain: .parkland,
                doglegs: [DoglegsPoint(fractionFromTee: 0.4, offsetYards: -15)],
                hazards: [
                    makeHazard(.bunker, center: offset(base, n: 5990, e: -15), radius: 20, desc: "Right Fairway Bunkers"),
                    makeHazard(.bunker, center: offset(base, n: 6178, e: -52), radius: 11, desc: "Left Greenside Bunker"),
                    makeHazard(.bunker, center: offset(base, n: 6180, e: -8), radius: 11, desc: "Right Greenside Bunker")
                ]
            )
        ]
    }

    // MARK: - Pebble Beach Golf Links

    static let pebbleBeach: GolfCourse = {
        GolfCourse(
            id: UUID(uuidString: "A0000002-0000-0000-0000-000000000002")!,
            name: "Pebble Beach Golf Links",
            location: "Pebble Beach, California",
            country: "USA",
            courseRating: 75.5,
            slopeRating: 145,
            holes: pebbleBeachHoles()
        )
    }()

    private static func pebbleBeachHoles() -> [GolfHole] {
        let base = GolfCoordinate(latitude: 36.5683, longitude: -121.9503)
        let holeDefs: [(Int,Int,Int,Int,Double,Double,Double,Double,Double)] = [
            // (number, par, si, yards, teeN, teeE, greenN, greenE, elevChg)
            (1, 4, 11, 380, 0, 0, 320, 18, 5),
            (2, 5, 5, 502, 340, 20, 750, 55, -8),
            (3, 4, 15, 390, 775, 58, 1090, 80, 10),
            (4, 4, 9, 331, 1110, 82, 1360, 60, -5),
            (5, 3, 17, 195, 1385, 62, 1540, 45, 12),
            (6, 5, 1, 523, 1565, 47, 1980, -20, 25),
            (7, 3, 13, 109, 2005, -18, 2095, -60, -8),
            (8, 4, 7, 428, 2120, -62, 2470, -110, 22),
            (9, 4, 3, 505, 2495, -112, 2870, -95, 15),
            (10, 4, 12, 495, 2895, -97, 3260, -70, -12),
            (11, 4, 8, 390, 3285, -72, 3580, -45, 8),
            (12, 3, 18, 202, 3605, -47, 3775, -30, 20),
            (13, 4, 4, 445, 3800, -32, 4140, 10, -5),
            (14, 5, 6, 580, 4165, 12, 4610, 50, 18),
            (15, 4, 14, 397, 4635, 52, 4940, 30, -10),
            (16, 4, 16, 403, 4965, 32, 5270, 8, 5),
            (17, 3, 2, 178, 5295, 10, 5445, -15, 12),
            (18, 5, 10, 543, 5470, -13, 5900, -55, 15)
        ]
        return holeDefs.map { d in
            let tee = offset(base, n: Double(d.4), e: Double(d.5))
            let gC  = offset(base, n: Double(d.6), e: Double(d.7))
            return makeHole(
                number: d.0, par: d.1, strokeIndex: d.2, yardage: d.3,
                tee: tee,
                greenCenter: gC,
                greenFront:  offset(gC, n: -12, e: 0),
                greenBack:   offset(gC, n:  12, e: 0),
                pin: offset(gC, n: 2, e: -2),
                name: "Hole \(d.0)",
                fairwayWidth: 36, elevChange: d.8, terrain: .coastal,
                doglegs: [],
                hazards: pebbleHazards(hole: d.0, base: base, tee: tee, green: gC)
            )
        }
    }

    private static func pebbleHazards(hole: Int, base: GolfCoordinate, tee: GolfCoordinate, green: GolfCoordinate) -> [HoleHazard] {
        switch hole {
        case 7:
            return [makeHazard(.water, center: offset(tee, n: 40, e: -10), radius: 30, desc: "Pacific Ocean Left")]
        case 8:
            return [makeHazard(.water, center: offset(tee, n: 200, e: -60), radius: 40, desc: "Pacific Cliffs")]
        case 17:
            return [makeHazard(.bunker, center: offset(green, n: 0, e: -8), radius: 12, desc: "Famous Bunker")]
        case 18:
            return [makeHazard(.water, center: offset(tee, n: 250, e: -40), radius: 50, desc: "Stillwater Cove")]
        default:
            return [makeHazard(.bunker, center: offset(green, n: 5, e: 15), radius: 10, desc: "Greenside Bunker")]
        }
    }

    // MARK: - The Old Course at St Andrews

    static let stAndrews: GolfCourse = {
        GolfCourse(
            id: UUID(uuidString: "A0000003-0000-0000-0000-000000000003")!,
            name: "The Old Course at St Andrews",
            location: "St Andrews, Fife",
            country: "Scotland",
            courseRating: 72.1,
            slopeRating: 132,
            holes: stAndrewsHoles()
        )
    }()

    private static func stAndrewsHoles() -> [GolfHole] {
        let base = GolfCoordinate(latitude: 56.3436, longitude: -2.8022)
        let holeDefs: [(Int,Int,Int,Int,Double,Double,Double,Double,Double)] = [
            (1,  4,  7, 376,    0,    0,  320,  12, 0),
            (2,  4, 11, 453,  325,   14,  695,  -8, 2),
            (3,  4, 15, 371,  700,  -10,  985, -25, 0),
            (4,  4,  3, 480,  990,  -27, 1330, -10, 5),
            (5,  5,  9, 568, 1335,  -12, 1780,  20, 8),
            (6,  4,  5, 412, 1785,   18, 2085,  45, 5),
            (7,  4, 13, 371, 2090,   47, 2360,  30, 0),
            (8,  3, 17, 175, 2365,   32, 2510,  18, 3),
            (9,  4, 15, 352, 2515,   20, 2760,  -5, 0),
            (10, 4,  1, 386, 2765,   -7, 3060, -20, 0),
            (11, 3, 17, 174, 3065,  -22, 3208, -35, 5),
            (12, 4, 13, 348, 3213,  -37, 3465, -22, 0),
            (13, 4,  7, 465, 3470,  -24, 3820,  10, 5),
            (14, 5,  3, 618, 3825,    8, 4310,  38, 2),
            (15, 4, 11, 456, 4315,   36, 4660,  18, 0),
            (16, 4,  5, 424, 4665,   20, 4970,  -5, 0),
            (17, 4,  1, 495, 4975,   -7, 5320, -28, 3),
            (18, 4,  9, 357, 5325,  -30, 5570,  -5, 0)
        ]
        return holeDefs.map { d in
            let tee = offset(base, n: Double(d.4), e: Double(d.5))
            let gC  = offset(base, n: Double(d.6), e: Double(d.7))
            return makeHole(
                number: d.0, par: d.1, strokeIndex: d.2, yardage: d.3,
                tee: tee,
                greenCenter: gC,
                greenFront:  offset(gC, n: -10, e: 0),
                greenBack:   offset(gC, n:  10, e: 0),
                pin: offset(gC, n: 1, e: -1),
                name: "Hole \(d.0)",
                fairwayWidth: 50, elevChange: d.8, terrain: .links,
                doglegs: [],
                hazards: stAndrewsHazards(hole: d.0, tee: tee, green: gC)
            )
        }
    }

    private static func stAndrewsHazards(hole: Int, tee: GolfCoordinate, green: GolfCoordinate) -> [HoleHazard] {
        switch hole {
        case 11:
            return [makeHazard(.bunker, center: offset(green, n: 5, e: 0), radius: 8, desc: "Strath Bunker"),
                    makeHazard(.water, center: offset(tee, n: 80, e: -15), radius: 15, desc: "Eden Estuary")]
        case 14:
            return [makeHazard(.bunker, center: offset(tee, n: 280, e: 0), radius: 12, desc: "Beardies"),
                    makeHazard(.bunker, center: offset(tee, n: 300, e: -5), radius: 12, desc: "Hell Bunker")]
        case 17:
            return [makeHazard(.bunker, center: offset(green, n: -20, e: 8), radius: 10, desc: "Road Bunker"),
                    makeHazard(.outOfBounds, center: offset(green, n: 10, e: 15), radius: 15, desc: "Road")]
        default:
            return [makeHazard(.bunker, center: offset(green, n: 0, e: 12), radius: 9, desc: "Greenside Bunker")]
        }
    }

    // MARK: - Helpers

    private static func offset(_ base: GolfCoordinate, n northYards: Double, e eastYards: Double) -> GolfCoordinate {
        DistanceCalculator.coordinate(from: base, northMeters: northYards * 0.9144, eastMeters: eastYards * 0.9144)
    }

    private static func makeHole(
        number: Int,
        par: Int,
        strokeIndex: Int,
        yardage: Int,
        tee: GolfCoordinate,
        greenCenter: GolfCoordinate,
        greenFront: GolfCoordinate,
        greenBack: GolfCoordinate,
        pin: GolfCoordinate,
        name: String,
        fairwayWidth: Double,
        elevChange: Double,
        terrain: HoleGeometry.TerrainType,
        doglegs: [DoglegsPoint],
        hazards: [HoleHazard]
    ) -> GolfHole {
        GolfHole(
            id: UUID(),
            number: number,
            par: par,
            strokeIndex: strokeIndex,
            yardage: yardage,
            teeBox: tee,
            greenCenter: greenCenter,
            greenFront: greenFront,
            greenBack: greenBack,
            pin: pin,
            hazards: hazards,
            geometry: HoleGeometry(
                fairwayWidth: fairwayWidth,
                fairwayLength: Double(yardage),
                doglegs: doglegs,
                greenRadius: 12.0,
                elevationChange: elevChange,
                terrain: terrain
            )
        )
    }

    private static func makeHazard(
        _ type: HoleHazard.HazardType,
        center: GolfCoordinate,
        radius: Double,
        desc: String
    ) -> HoleHazard {
        HoleHazard(id: UUID(), type: type, center: center, radiusYards: radius, description: desc)
    }
}
