// TerrainGenerator.swift
// GolfShot3D
// Generates procedural terrain mesh with elevation and color using SCNGeometry

import Foundation
import SceneKit

// MARK: - Terrain Configuration

struct TerrainConfig {
    var gridWidth: Int = 50          // vertices in X direction
    var gridLength: Int = 80         // vertices in Z direction
    var widthScale: Float = 0.12     // world units per grid cell (X)
    var lengthScale: Float = 0.12    // world units per grid cell (Z)
    var heightScale: Float = 0.4     // amplitude of elevation variation
    var terrainType: HoleGeometry.TerrainType = .parkland
    var elevationChange: Float = 0.0 // total elevation change across hole (scene units)
    var fairwayWidthFraction: Float = 0.35  // fraction of total width that is fairway
}

// MARK: - Terrain Generator

struct TerrainGenerator {

    // MARK: - Public API

    /// Generate a terrain SCNNode with vertex-colored elevation mesh
    static func generateTerrain(config: TerrainConfig) -> SCNNode {
        let geometry = buildGeometry(config: config)
        let node = SCNNode(geometry: geometry)
        node.name = "terrain"
        return node
    }

    // MARK: - Geometry Construction

    private static func buildGeometry(config: TerrainConfig) -> SCNGeometry {
        let W = config.gridWidth
        let L = config.gridLength
        let totalVerts = W * L

        var vertices  = [SCNVector3](repeating: .init(0,0,0), count: totalVerts)
        var normals   = [SCNVector3](repeating: .init(0,1,0), count: totalVerts)
        var colors    = [SCNVector4](repeating: .init(0,1,0,1), count: totalVerts)
        var uvs       = [CGPoint](repeating: .zero, count: totalVerts)
        var indices   = [Int32]()

        let heightMap = generateHeightMap(width: W, length: L, config: config)

        // Build vertex data
        for z in 0..<L {
            for x in 0..<W {
                let idx = z * W + x

                let fx = Float(x) / Float(W - 1)
                let fz = Float(z) / Float(L - 1)

                let worldX = (fx - 0.5) * Float(W - 1) * config.widthScale
                let worldZ = (fz - 0.5) * Float(L - 1) * config.lengthScale
                let h = heightMap[idx]
                // Add overall elevation change (tee is flat, green is elevated/depressed)
                let slopeContrib = fz * config.elevationChange
                let worldY = h + slopeContrib

                vertices[idx] = SCNVector3(worldX, worldY, worldZ)
                uvs[idx] = CGPoint(x: CGFloat(fx), y: CGFloat(fz))
                colors[idx] = terrainColor(height: worldY, widthFrac: fx, lengthFrac: fz, config: config)
            }
        }

        // Compute smooth normals
        for z in 0..<L {
            for x in 0..<W {
                normals[z * W + x] = computeNormal(x: x, z: z, W: W, L: L, vertices: vertices)
            }
        }

        // Build triangle indices
        indices.reserveCapacity((W - 1) * (L - 1) * 6)
        for z in 0..<(L - 1) {
            for x in 0..<(W - 1) {
                let tl = Int32(z * W + x)
                let tr = Int32(z * W + x + 1)
                let bl = Int32((z + 1) * W + x)
                let br = Int32((z + 1) * W + x + 1)
                // Two triangles per quad
                indices += [tl, bl, tr, tr, bl, br]
            }
        }

        // Create SCNGeometrySources
        let vertexSource = SCNGeometrySource(vertices: vertices)
        let normalSource = SCNGeometrySource(normals: normals)
        let colorSource  = makeColorSource(colors: colors)
        let uvSource     = SCNGeometrySource(textureCoordinates: uvs)

        // Create SCNGeometryElement
        let element = SCNGeometryElement(
            indices: indices,
            primitiveType: .triangles
        )

        let geometry = SCNGeometry(sources: [vertexSource, normalSource, colorSource, uvSource],
                                   elements: [element])

        // Material: use vertex colors, no texture
        let material = SCNMaterial()
        material.diffuse.contents = UIColor.white
        material.lightingModel = .lambert
        material.isDoubleSided = false
        geometry.materials = [material]

        return geometry
    }

    // MARK: - Height Map (Perlin-like noise)

    private static func generateHeightMap(width: Int, length: Int, config: TerrainConfig) -> [Float] {
        var map = [Float](repeating: 0, count: width * length)
        let scale: Float = config.heightScale

        for z in 0..<length {
            for x in 0..<width {
                let fx = Float(x) / Float(width - 1)
                let fz = Float(z) / Float(length - 1)

                // Multi-octave noise approximation
                let n1 = smoothNoise(x: fx * 3.0, y: fz * 3.0)
                let n2 = smoothNoise(x: fx * 7.0 + 1.3, y: fz * 7.0 + 0.8) * 0.4
                let n3 = smoothNoise(x: fx * 15.0 + 2.1, y: fz * 15.0 + 3.7) * 0.15

                // Suppress height near fairway center
                let distFromCenter = abs(fx - 0.5)
                let fairwaySuppression: Float = max(0, 1.0 - distFromCenter / 0.3)
                let fairwayFlat = fairwaySuppression * fairwaySuppression

                let rawNoise = (n1 + n2 + n3) * scale
                map[z * width + x] = rawNoise * (1.0 - fairwayFlat * 0.7)
            }
        }
        return map
    }

    // Smooth noise using a simple hash + bilinear interpolation
    private static func smoothNoise(x: Float, y: Float) -> Float {
        let ix = Int(floor(x))
        let iy = Int(floor(y))
        let fx = x - floor(x)
        let fy = y - floor(y)

        let v00 = hash(ix,     iy    )
        let v10 = hash(ix + 1, iy    )
        let v01 = hash(ix,     iy + 1)
        let v11 = hash(ix + 1, iy + 1)

        let ux = smoothstep(fx)
        let uy = smoothstep(fy)

        return lerp(lerp(v00, v10, ux), lerp(v01, v11, ux), uy)
    }

    private static func hash(_ x: Int, _ y: Int) -> Float {
        var v = x &* 374761397 &+ y &* 668265263
        v = (v ^ (v >> 13)) &* 1274126177
        return Float((v ^ (v >> 16)) & 0x7FFFFFFF) / Float(0x7FFFFFFF) * 2.0 - 1.0
    }

    private static func smoothstep(_ t: Float) -> Float { t * t * (3 - 2 * t) }
    private static func lerp(_ a: Float, _ b: Float, _ t: Float) -> Float { a + (b - a) * t }

    // MARK: - Normal Computation

    private static func computeNormal(x: Int, z: Int, W: Int, L: Int, vertices: [SCNVector3]) -> SCNVector3 {
        let idx = z * W + x
        let v = vertices[idx]

        let left  = x > 0     ? vertices[z * W + x - 1] : v
        let right = x < W - 1 ? vertices[z * W + x + 1] : v
        let down  = z > 0     ? vertices[(z-1) * W + x] : v
        let up    = z < L - 1 ? vertices[(z+1) * W + x] : v

        let dx = SCNVector3(right.x - left.x, right.y - left.y, right.z - left.z)
        let dz = SCNVector3(up.x - down.x, up.y - down.y, up.z - down.z)

        // Cross product dz × dx for outward normal
        let nx = dz.y * dx.z - dz.z * dx.y
        let ny = dz.z * dx.x - dz.x * dx.z
        let nz = dz.x * dx.y - dz.y * dx.x
        let len = sqrt(nx*nx + ny*ny + nz*nz)
        guard len > 0 else { return SCNVector3(0, 1, 0) }
        return SCNVector3(-nx/len, ny/len, -nz/len)
    }

    // MARK: - Vertex Color

    private static func terrainColor(
        height: Float,
        widthFrac: Float,
        lengthFrac: Float,
        config: TerrainConfig
    ) -> SCNVector4 {
        let distFromCenter = abs(widthFrac - 0.5)
        let fairwayHalf = config.fairwayWidthFraction / 2
        let inFairway = distFromCenter < fairwayHalf
        let inRough = distFromCenter >= fairwayHalf && distFromCenter < fairwayHalf + 0.15

        if inFairway {
            // Bright fairway green, slightly varied
            return blendColor(
                SCNVector4(0.27, 0.65, 0.18, 1.0),
                SCNVector4(0.32, 0.70, 0.22, 1.0),
                t: abs(height) * 2.0
            )
        } else if inRough {
            // Darker rough green
            return blendColor(
                SCNVector4(0.18, 0.50, 0.12, 1.0),
                SCNVector4(0.22, 0.55, 0.15, 1.0),
                t: abs(height) * 2.0
            )
        } else {
            // Deep rough / native – vary by elevation
            let t = clamp((height + config.heightScale) / (2 * config.heightScale), lo: 0, hi: 1)
            // Low: dark green, mid: olive/yellow, high: brown
            if t < 0.5 {
                return blendColor(
                    SCNVector4(0.15, 0.40, 0.10, 1.0),
                    SCNVector4(0.55, 0.60, 0.15, 1.0),
                    t: t * 2
                )
            } else {
                return blendColor(
                    SCNVector4(0.55, 0.60, 0.15, 1.0),
                    SCNVector4(0.60, 0.42, 0.18, 1.0),
                    t: (t - 0.5) * 2
                )
            }
        }
    }

    private static func blendColor(_ a: SCNVector4, _ b: SCNVector4, t: Float) -> SCNVector4 {
        let ct = clamp(t, lo: 0, hi: 1)
        return SCNVector4(
            a.x + (b.x - a.x) * ct,
            a.y + (b.y - a.y) * ct,
            a.z + (b.z - a.z) * ct,
            1.0
        )
    }

    private static func clamp(_ v: Float, lo: Float, hi: Float) -> Float {
        Swift.max(lo, Swift.min(hi, v))
    }

    // MARK: - Color Source Builder

    private static func makeColorSource(colors: [SCNVector4]) -> SCNGeometrySource {
        var floatColors = [Float]()
        floatColors.reserveCapacity(colors.count * 4)
        for c in colors {
            floatColors += [c.x, c.y, c.z, c.w]
        }
        let data = Data(bytes: floatColors, count: floatColors.count * MemoryLayout<Float>.size)
        return SCNGeometrySource(
            data: data,
            semantic: .color,
            vectorCount: colors.count,
            usesFloatComponents: true,
            componentsPerVector: 4,
            bytesPerComponent: MemoryLayout<Float>.size,
            dataOffset: 0,
            dataStride: MemoryLayout<Float>.size * 4
        )
    }
}
