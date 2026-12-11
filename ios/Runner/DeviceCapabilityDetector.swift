import Foundation
import ARKit
#if canImport(RoomPlan)
import RoomPlan
#endif

struct DeviceCapabilityDetector {
    static func detect() -> [String: Any] {
        let arSupported = ARWorldTrackingConfiguration.isSupported
        let hasLidar = ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh)
        let hasArDepth = ARWorldTrackingConfiguration.supportsFrameSemantics(.sceneDepth)

        var hasRoomPlan = false
        #if canImport(RoomPlan)
        if #available(iOS 16.0, *) {
            hasRoomPlan = RoomCaptureSession.isSupported
        }
        #endif

        return [
            "platform": "ios",
            "arSupported": arSupported,
            "hasLidar": hasLidar,
            "hasArDepth": hasArDepth,
            "hasRoomPlan": hasRoomPlan
        ]
    }
}
