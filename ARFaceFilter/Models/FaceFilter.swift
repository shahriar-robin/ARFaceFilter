//
//  FaceFilter.swift
//  ARFaceFilter
//

import UIKit

/// One selectable filter: an image drawn on a flat plane attached to the face.
///
/// All distances are in meters, in ARKit face-anchor space:
/// +x is the user's left, +y is up, +z points out of the face toward the camera.
/// Offsets are measured from the front of the face mesh (around the nose tip).
struct FaceFilter {
    let imageName: String
    /// Physical width of the plane. Height follows the image's aspect ratio,
    /// so artwork is never stretched.
    let width: CGFloat
    /// Vertical offset of the plane's center.
    let yOffset: Float
    /// Depth offset from the front of the face. Negative moves it toward the head.
    let zOffset: Float

    var image: UIImage? { UIImage(named: imageName) }

    // The values below are starting points chosen from the artwork layout.
    // Fine-tune them on a device.
    static let all: [FaceFilter] = [
        FaceFilter(imageName: "glasses0", width: 0.13, yOffset: 0.022, zOffset: -0.015),
        FaceFilter(imageName: "glasses1", width: 0.13, yOffset: 0.022, zOffset: -0.015),
        FaceFilter(imageName: "glasses2", width: 0.13, yOffset: 0.022, zOffset: -0.015),
        FaceFilter(imageName: "glasses3", width: 0.13, yOffset: 0.022, zOffset: -0.015),
        // Full-face artwork (1600x1280): ears at the top, nose near the bottom.
        // The plane is centered above the nose so the drawn nose lands on the real one.
        FaceFilter(imageName: "bunny", width: 0.24, yOffset: 0.048, zOffset: 0.005),
        FaceFilter(imageName: "cat", width: 0.24, yOffset: 0.038, zOffset: 0.005),
    ]
}
