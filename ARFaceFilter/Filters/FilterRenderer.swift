//
//  FilterRenderer.swift
//  ARFaceFilter
//

import ARKit

/// `nonisolated` because `update(with:)` is called from the ARSCNViewDelegate
/// render callbacks, which run off the main thread.
nonisolated protocol FilterRenderer {
    func apply(_ filter: FaceFilter)
    func update(with: ARFaceAnchor)
}
