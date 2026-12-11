import Foundation
import ARKit
import simd

struct ArKitMeasurementBridge {
    static func prepareSession() -> [String: Any] {
        guard ARWorldTrackingConfiguration.isSupported else {
            return [
                "status": "unsupported",
                "reason": "ARKit World Tracking is not supported on this device. Use Photo Calibration Fallback."
            ]
        }
        let hasLidar = ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh)
        return [
            "status": "ready",
            "hasLidar": hasLidar,
            "trackingMode": hasLidar ? "ARKit LiDAR Scene Reconstruction" : "ARKit World Tracking"
        ]
    }

    static func distanceMeters(from a: SIMD3<Float>, to b: SIMD3<Float>) -> Float {
        return simd_distance(a, b)
    }
}
