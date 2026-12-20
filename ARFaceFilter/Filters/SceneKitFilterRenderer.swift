//
//  SceneKitFilterRenderer.swift
//  ARFaceFilter
//

import ARKit
import ImageIO
import os
import SceneKit

/// Draws a `FaceFilter` with SceneKit. The mask is the diffuse texture of an
/// `ARSCNFaceGeometry`; parts are added as child nodes of `faceNode`.
///
/// Threading: `update(with:)` runs on the SceneKit render thread and `apply(_:)`
/// may run on any thread, so nothing here touches UIKit. Textures are decoded with
/// ImageIO, and the current filter is guarded by a lock.
nonisolated final class SceneKitFilterRenderer: FilterRenderer, @unchecked Sendable {
    /// Return this from `renderer(_:nodeFor:)`.
    let faceNode: SCNNode

    let store: FilterStore

    private let faceGeometry: ARSCNFaceGeometry
    /// Holds the nodes of the current filter's parts, so they can be replaced together.
    private let partsNode = SCNNode()
    private let currentFilter = OSAllocatedUnfairLock<FaceFilter?>(initialState: nil)

    /// Returns `nil` if the device can't create face geometry.
    init?(device: MTLDevice, store: FilterStore) {
        guard let faceGeometry = ARSCNFaceGeometry(device: device) else { return nil }
        self.faceGeometry = faceGeometry
        self.store = store
        faceNode = SCNNode(geometry: faceGeometry)
        faceNode.addChildNode(partsNode)

        // Nothing is drawn until a filter is applied.
        faceGeometry.firstMaterial?.diffuse.contents = nil
        faceGeometry.firstMaterial?.transparency = 0
    }

    func apply(_ filter: FaceFilter) {
        currentFilter.withLock { $0 = filter }

        // Decode the 2048x2048 mask here, not lazily on the render thread, to avoid a dropped frame.
        // Call apply(_:) off the main thread if this blocks it for too long.
        let maskImage = Self.loadImage(at: store.url(for: filter.mask.texture))
        assert(maskImage != nil, "Missing mask texture: \(filter.mask.texture)")

        if let material = faceGeometry.firstMaterial {
            material.diffuse.contents = maskImage
            material.transparency = CGFloat(filter.mask.opacity)
            material.blendMode = filter.mask.blendMode?.scnBlendMode ?? .alpha
        }

        partsNode.childNodes.forEach { $0.removeFromParentNode() }
        // TODO: Build a node for each part in filter.parts and add it to partsNode.
        // Put the texture on an SCNPlane of widthM x heightM, and set positionM,
        // rotationDeg and the pivot. Parts with occludedByFace also need an occlusion mesh.
    }

    /// Removes the current filter so nothing is drawn on the face.
    func clear() {
        currentFilter.withLock { $0 = nil }
        faceGeometry.firstMaterial?.diffuse.contents = nil
        faceGeometry.firstMaterial?.transparency = 0
        partsNode.childNodes.forEach { $0.removeFromParentNode() }
    }

    func update(with anchor: ARFaceAnchor) {
        faceGeometry.update(from: anchor.geometry)

        guard let filter = currentFilter.withLock({ $0 }) else { return }
        // TODO: Evaluate filter.mask.drivers and each part's drivers from anchor.blendShapes.
        // Map the JSON names to ARFaceAnchor.BlendShapeLocation with a switch; mouthSmile is
        // the average of mouthSmileLeft and mouthSmileRight.
        _ = filter
    }

    /// Decodes an image file with ImageIO. Safe to call from any thread.
    private static func loadImage(at url: URL) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options = [kCGImageSourceShouldCacheImmediately: true] as CFDictionary
        return CGImageSourceCreateImageAtIndex(source, 0, options)
    }
}

private extension FilterBlendMode {
    nonisolated var scnBlendMode: SCNBlendMode {
        switch self {
        case .alpha: .alpha
        case .add: .add
        case .subtract: .subtract
        case .multiply: .multiply
        case .screen: .screen
        case .replace: .replace
        case .max: .max
        }
    }
}
