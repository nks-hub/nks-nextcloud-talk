import Flutter
import ImageIO
import Photos
import PhotosUI
import UIKit
import UniformTypeIdentifiers

final class StickerPhotoPicker: NSObject, PHPickerViewControllerDelegate,
  UIAdaptivePresentationControllerDelegate
{
  private let channel: FlutterMethodChannel
  private let presenter: () -> UIViewController?
  private var pending: FlutterResult?
  private var motion: (String, NSItemProvider)?
  private let renderQueue = DispatchQueue(
    label: "com.nkshub.nextcloudtalk.live-sticker", qos: .userInitiated)

  init(messenger: FlutterBinaryMessenger, presenter: @escaping () -> UIViewController?) {
    channel = FlutterMethodChannel(
      name: "com.nkshub.nextcloudtalk/sticker_photo", binaryMessenger: messenger)
    self.presenter = presenter
    super.init()
    channel.setMethodCallHandler { [weak self] call, reply in
      guard let self else {
        reply(nil)
        return
      }
      switch call.method {
      case "pick": self.pick(reply)
      case "motion": self.render(token: call.arguments as? String, reply: reply)
      default: reply(FlutterMethodNotImplemented)
      }
    }
  }

  func dispose() {
    channel.setMethodCallHandler(nil)
    finish(nil)
    motion = nil
  }

  private func pick(_ reply: @escaping FlutterResult) {
    guard pending == nil, let host = presenter() else {
      reply(FlutterError(code: "unavailable", message: "Photo picker unavailable", details: nil))
      return
    }
    var config = PHPickerConfiguration()
    config.selectionLimit = 1
    config.filter = .any(of: [.images, .livePhotos])
    config.preferredAssetRepresentationMode = .current
    let picker = PHPickerViewController(configuration: config)
    picker.delegate = self
    picker.presentationController?.delegate = self
    pending = reply
    host.present(picker, animated: true)
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    finish(nil)
  }

  private func finish(_ value: Any?) {
    let reply = pending
    pending = nil
    reply?(value)
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let provider = results.first?.itemProvider else {
      finish(nil)
      return
    }
    let imageType = provider.registeredTypeIdentifiers.first {
      UTType($0)?.conforms(to: .image) == true
    }
    let deliver: (Data?) -> Void = { [weak self] png in
      DispatchQueue.main.async {
        guard let self, self.pending != nil else { return }
        guard let png else {
          self.finish(self.readError)
          return
        }
        var value: [String: Any] = ["photo": FlutterStandardTypedData(bytes: png)]
        if provider.canLoadObject(ofClass: PHLivePhoto.self) {
          let token = UUID().uuidString
          self.motion = (token, provider)
          value["motion"] = token
        }
        self.finish(value)
      }
    }
    if let imageType {
      provider.loadFileRepresentation(forTypeIdentifier: imageType) { file, _ in
        if let file, let source = CGImageSourceCreateWithURL(file as CFURL, nil),
          let photo = Self.thumbnail(source)
        {
          deliver(photo)
        } else {
          Self.livePhotoStill(provider, deliver: deliver)
        }
      }
    } else {
      Self.livePhotoStill(provider, deliver: deliver)
    }
  }

  private var readError: FlutterError {
    FlutterError(
      code: "invalid_image", message: "The selected photo could not be read", details: nil)
  }

  private static func livePhotoStill(_ provider: NSItemProvider, deliver: @escaping (Data?) -> Void)
  {
    guard provider.canLoadObject(ofClass: PHLivePhoto.self) else {
      deliver(nil)
      return
    }
    provider.loadObject(ofClass: PHLivePhoto.self) { item, _ in
      guard let live = item as? PHLivePhoto else {
        deliver(nil)
        return
      }
      let resources = PHAssetResource.assetResources(for: live)
      guard
        let photo = resources.first(where: { $0.type == .fullSizePhoto })
          ?? resources.first(where: { $0.type == .photo })
      else {
        deliver(nil)
        return
      }
      read(photo) { data in
        guard let data, let source = CGImageSourceCreateWithData(data as CFData, nil) else {
          deliver(nil)
          return
        }
        deliver(thumbnail(source))
      }
    }
  }

  private static func thumbnail(_ source: CGImageSource) -> Data? {
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: 512,
    ]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
      return nil
    }
    let data = NSMutableData()
    guard
      let writer = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)
    else { return nil }
    CGImageDestinationAddImage(writer, image, nil)
    return CGImageDestinationFinalize(writer) ? data as Data : nil
  }

  private func render(token: String?, reply: @escaping FlutterResult) {
    guard let (key, provider) = motion, key == token else {
      reply(nil)
      return
    }
    motion = nil
    guard #available(iOS 17, *) else {
      reply(nil)
      return
    }
    provider.loadObject(ofClass: PHLivePhoto.self) { item, _ in
      guard let live = item as? PHLivePhoto else {
        DispatchQueue.main.async { reply(nil) }
        return
      }
      let resources = PHAssetResource.assetResources(for: live)
      guard
        let movie = resources.first(where: { $0.type == .fullSizePairedVideo })
          ?? resources.first(where: { $0.type == .pairedVideo })
      else {
        DispatchQueue.main.async { reply(nil) }
        return
      }
      Self.read(movie) { data in
        self.renderQueue.async {
          var result: Data?
          if let data {
            let file = FileManager.default.temporaryDirectory.appendingPathComponent(
              UUID().uuidString + ".mov")
            defer { try? FileManager.default.removeItem(at: file) }
            do {
              try data.write(to: file, options: .withoutOverwriting)
              result = try LiveStickerRenderer.render(movie: file)
            } catch { result = nil }
          }
          let output = result
          DispatchQueue.main.async { reply(output.map(FlutterStandardTypedData.init(bytes:))) }
        }
      }
    }
  }

  private static func read(_ resource: PHAssetResource, completion: @escaping (Data?) -> Void) {
    let options = PHAssetResourceRequestOptions()
    options.isNetworkAccessAllowed = true
    let buffer = BoundedMotionData()
    let manager = PHAssetResourceManager.default()
    let id = manager.requestData(
      for: resource, options: options,
      dataReceivedHandler: { chunk in
        buffer.append(chunk)
      },
      completionHandler: { error in
        completion(error == nil ? buffer.finish() : nil)
      })
    buffer.attach { manager.cancelDataRequest(id) }
  }
}

private final class BoundedMotionData {
  private var data: Data? = Data()
  private var cancel: (() -> Void)?
  private let lock = NSLock()

  func append(_ chunk: Data) {
    lock.lock()
    guard let size = data?.count else {
      lock.unlock()
      return
    }
    if chunk.count <= 64 * 1024 * 1024 - size {
      data?.append(chunk)
      lock.unlock()
      return
    }
    data = nil
    let action = cancel
    lock.unlock()
    action?()
  }

  func attach(_ callback: @escaping () -> Void) {
    lock.lock()
    cancel = callback
    let oversized = data == nil
    lock.unlock()
    if oversized { callback() }
  }

  func finish() -> Data? {
    lock.lock()
    defer { lock.unlock() }
    return data
  }
}
