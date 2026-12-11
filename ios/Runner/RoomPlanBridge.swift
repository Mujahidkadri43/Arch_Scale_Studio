import Foundation
#if canImport(RoomPlan)
import RoomPlan
#endif

/// Guards Apple RoomPlan (iOS 16+ with LiDAR) for parametric room scanning & USDZ export.
struct RoomPlanBridge {
    static var isAvailable: Bool {
        #if canImport(RoomPlan)
        if #available(iOS 16.0, *) {
            return RoomCaptureSession.isSupported
        }
        #endif
        return false
    }
}
