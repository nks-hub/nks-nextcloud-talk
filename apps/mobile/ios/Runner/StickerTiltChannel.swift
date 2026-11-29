import CoreMotion
import Flutter
import UIKit

final class StickerTiltChannel: NSObject, FlutterStreamHandler {
  private let channel: FlutterEventChannel
  private let motion = CMMotionManager()
  private var sink: FlutterEventSink?
  private var active: Bool

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterEventChannel(
      name: "com.nkshub.nextcloudtalk/sticker_tilt", binaryMessenger: messenger)
    active = UIApplication.shared.applicationState == .active
    super.init()
    channel.setStreamHandler(self)
    let center = NotificationCenter.default
    center.addObserver(
      self, selector: #selector(resume), name: UIApplication.didBecomeActiveNotification,
      object: nil)
    center.addObserver(
      self, selector: #selector(pause), name: UIApplication.willResignActiveNotification,
      object: nil)
  }

  func dispose() {
    NotificationCenter.default.removeObserver(self)
    channel.setStreamHandler(nil)
    sink = nil
    motion.stopDeviceMotionUpdates()
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    sink = events
    startIfVisible()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    motion.stopDeviceMotionUpdates()
    return nil
  }

  @objc private func resume() {
    active = true
    startIfVisible()
  }

  @objc private func pause() {
    active = false
    motion.stopDeviceMotionUpdates()
  }

  private func startIfVisible() {
    guard active, sink != nil, motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else {
      return
    }
    motion.deviceMotionUpdateInterval = 1.0 / 15.0
    motion.startDeviceMotionUpdates(to: .main) { [weak self] sample, _ in
      guard let self, self.active, let gravity = sample?.gravity else { return }
      self.sink?([max(-1.0, min(1.0, gravity.x)), max(-1.0, min(1.0, -gravity.y))])
    }
  }
}
