import AVFoundation
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

@available(iOS 17.0, macOS 14.0, *)
enum LiveStickerRenderer {
  private struct Frame {
    let image: CGImage
    let mask: Data
    let bounds: CGRect
  }

  static func render(movie: URL) throws -> Data? {
    let asset = AVURLAsset(url: movie)
    let seconds = CMTimeGetSeconds(asset.duration)
    guard seconds.isFinite, seconds >= 0.3, seconds <= 15 else { return nil }
    let duration = min(3.0, seconds)
    let start = (seconds - duration) / 2
    let count = max(2, Int((duration * 6).rounded()))
    let interval = duration / Double(count)
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.maximumSize = CGSize(width: 240, height: 240)
    generator.requestedTimeToleranceBefore = CMTime(seconds: interval / 3, preferredTimescale: 600)
    generator.requestedTimeToleranceAfter = generator.requestedTimeToleranceBefore

    var frames = [CGImage]()
    var previous: Data?
    var union = CGRect.null
    for index in 0..<count {
      let when = CMTime(seconds: start + (Double(index) + 0.5) * interval, preferredTimescale: 600)
      let frame = try autoreleasepool { () -> Frame? in
        let image = try generator.copyCGImage(at: when, actualTime: nil)
        if let first = frames.first, first.width != image.width || first.height != image.height {
          return nil
        }
        return try cutout(image, previous: previous)
      }
      // Never stitch two unrelated subjects or insert an opaque/blank frame.
      guard let frame else { return nil }
      frames.append(frame.image)
      previous = frame.mask
      union = union.union(frame.bounds)
    }
    guard let first = frames.first else { return nil }
    let full = CGRect(x: 0, y: 0, width: first.width, height: first.height)
    let crop = union.insetBy(dx: -3, dy: -3).intersection(full)
    for step in [1, 2] {
      let chosen = frames.enumerated().compactMap {
        $0.offset % step == 0 ? $0.element.cropping(to: crop) : nil
      }
      guard chosen.count >= 2 else { continue }
      if let png = encode(chosen, interval: duration / Double(chosen.count)),
        png.count <= 2 * 1024 * 1024
      {
        return png
      }
    }
    return nil
  }

  private static func cutout(_ image: CGImage, previous: Data?) throws -> Frame? {
    let w = image.width
    let h = image.height
    guard (1...240).contains(w), (1...240).contains(h) else { return nil }
    let color = CGColorSpaceCreateDeviceRGB()
    let info = CGImageAlphaInfo.premultipliedLast.rawValue
    var rgba = Data(count: w * h * 4)
    let drawn = rgba.withUnsafeMutableBytes { buf -> Bool in
      guard
        let context = CGContext(
          data: buf.baseAddress, width: w, height: h,
          bitsPerComponent: 8, bytesPerRow: 4 * w, space: color, bitmapInfo: info)
      else { return false }
      context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
      return true
    }
    guard drawn,
      let mask = try StickerSubject.coverage(
        rgba: rgba, width: w, height: h, at: nil, following: previous
      )
    else { return nil }
    var x0 = w
    var y0 = h
    var x1 = -1
    var y1 = -1
    rgba.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) in
      let pixels = buffer.bindMemory(to: UInt8.self)
      for i in 0..<(w * h) {
        let a = Int(mask[i])
        let p = 4 * i
        for c in 0..<4 { pixels[p + c] = UInt8((Int(pixels[p + c]) * a + 127) / 255) }
        if a > 8 {
          x0 = min(x0, i % w)
          x1 = max(x1, i % w)
          y0 = min(y0, i / w)
          y1 = max(y1, i / w)
        }
      }
    }
    guard x1 >= x0, y1 >= y0,
      let provider = CGDataProvider(data: rgba as CFData),
      let art = CGImage(
        width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
        space: color, bitmapInfo: CGBitmapInfo(rawValue: info), provider: provider,
        decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    else { return nil }
    return Frame(
      image: art, mask: mask, bounds: CGRect(x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1))
  }

  private static func encode(_ images: [CGImage], interval: Double) -> Data? {
    let data = NSMutableData()
    guard
      let writer = CGImageDestinationCreateWithData(
        data, UTType.png.identifier as CFString, images.count, nil)
    else { return nil }
    CGImageDestinationSetProperties(
      writer, [kCGImagePropertyPNGDictionary: [kCGImagePropertyAPNGLoopCount: 0]] as CFDictionary)
    let timing =
      [kCGImagePropertyPNGDictionary: [kCGImagePropertyAPNGDelayTime: interval]] as CFDictionary
    for image in images { CGImageDestinationAddImage(writer, image, timing) }
    guard CGImageDestinationFinalize(writer) else { return nil }
    return data as Data
  }
}
