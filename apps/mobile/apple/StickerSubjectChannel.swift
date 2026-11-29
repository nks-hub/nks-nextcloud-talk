import Foundation

#if os(macOS)
  import FlutterMacOS
#else
  import Flutter
#endif

final class StickerSubjectChannel {
  private let channel: FlutterMethodChannel
  private static let queue = DispatchQueue(
    label: "com.nkshub.nextcloudtalk.sticker-subject", qos: .userInitiated)

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "com.nkshub.nextcloudtalk/sticker_subject", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, reply in
      guard call.method == "lift" else {
        reply(FlutterMethodNotImplemented)
        return
      }
      guard #available(iOS 17.0, macOS 14.0, *),
        let args = call.arguments as? [String: Any],
        let pixels = args["rgba"] as? FlutterStandardTypedData,
        let width = args["width"] as? Int, let height = args["height"] as? Int
      else {
        reply(nil)
        return
      }
      let point = (args["point"] as? [Double]).flatMap { values in
        values.count == 2 ? CGPoint(x: values[0], y: values[1]) : nil
      }
      Self.queue.async {
        let mask = try? StickerSubject.coverage(
          rgba: pixels.data, width: width, height: height, at: point)
        DispatchQueue.main.async { reply(mask.map(FlutterStandardTypedData.init(bytes:))) }
      }
    }
  }

  func dispose() { channel.setMethodCallHandler(nil) }
}
