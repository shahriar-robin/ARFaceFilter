//
//  FaceFilter.swift
//  ARFaceFilter
//

import Foundation

// These models are `nonisolated` so they can be read from SceneKit's render
// thread. The target's default actor isolation is MainActor.

/// Root of `FaceFilterAssets/filters.json`.
nonisolated struct FilterCatalog: Codable, Sendable {
    let schemaVersion: Int
    let units: String?
    let blendShapeNotes: String?
    let filters: [FaceFilter]
}

nonisolated struct FaceFilter: Codable, Sendable, Hashable, Identifiable {
    let id: String
    let title: String
    let hint: String
    let mask: FilterMask
    let parts: [FilterPart]
    /// Path relative to the `FaceFilterAssets` folder.
    let thumbnail: String

    /// Every texture path the filter references: mask, parts and thumbnail.
    var texturePaths: [String] {
        [mask.texture] + parts.map(\.texture) + [thumbnail]
    }
}

/// Texture applied as the diffuse contents of the `ARSCNFaceGeometry`.
nonisolated struct FilterMask: Codable, Sendable, Hashable {
    /// Path relative to the `FaceFilterAssets` folder.
    let texture: String
    let opacity: Float
    /// `nil` means the default alpha blending.
    let blendMode: FilterBlendMode?
    let drivers: [FilterDriver]
}

/// A sprite placed on an `SCNPlane` that is a child of the face node.
nonisolated struct FilterPart: Codable, Sendable, Hashable {
    /// Path relative to the `FaceFilterAssets` folder.
    let texture: String
    let widthM: Float
    let heightM: Float
    /// Metres in ARKit face space.
    let positionM: SIMD3<Float>
    /// The point that stays fixed when the part scales or rotates.
    let pivot: FilterPivot
    let rotationDeg: SIMD3<Float>
    let drivers: [FilterDriver]
    let occludedByFace: Bool
}

/// Maps a blend shape value to a property: clamp to `input`, then interpolate to `output`.
nonisolated struct FilterDriver: Codable, Sendable, Hashable {
    /// The name used in the JSON. It is not always an ARKit raw value (for example `mouthSmile`).
    let blendShape: String
    let input: SIMD2<Float>
    let property: FilterDriverProperty
    let output: SIMD2<Float>
}

nonisolated enum FilterDriverProperty: String, Codable, Sendable, Hashable {
    // Multipliers.
    case scaleY
    case scaleUniform
    case opacity
    // Added to the base value.
    case positionY
    case rotationZDeg
}

nonisolated enum FilterPivot: String, Codable, Sendable, Hashable {
    case center, top, bottom, left, right
}

nonisolated enum FilterBlendMode: String, Codable, Sendable, Hashable {
    case alpha, add, subtract, multiply, screen, replace, max
}

// MARK: - Decoding defaults

// These keys may be missing from the JSON, so they're decoded with defaults.
// The initializers live in extensions so the memberwise initializers stay available.

extension FilterMask {
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        texture = try container.decode(String.self, forKey: .texture)
        opacity = try container.decodeIfPresent(Float.self, forKey: .opacity) ?? 1
        blendMode = try container.decodeIfPresent(FilterBlendMode.self, forKey: .blendMode)
        drivers = try container.decodeIfPresent([FilterDriver].self, forKey: .drivers) ?? []
    }
}

extension FilterPart {
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        texture = try container.decode(String.self, forKey: .texture)
        widthM = try container.decode(Float.self, forKey: .widthM)
        heightM = try container.decode(Float.self, forKey: .heightM)
        positionM = try container.decode(SIMD3<Float>.self, forKey: .positionM)
        pivot = try container.decodeIfPresent(FilterPivot.self, forKey: .pivot) ?? .center
        rotationDeg = try container.decodeIfPresent(SIMD3<Float>.self, forKey: .rotationDeg) ?? .zero
        drivers = try container.decodeIfPresent([FilterDriver].self, forKey: .drivers) ?? []
        occludedByFace = try container.decodeIfPresent(Bool.self, forKey: .occludedByFace) ?? false
    }
}
