import CoreGraphics
import CoreVideo
import Foundation
import Vision

@available(iOS 17.0, macOS 14.0, *)
enum StickerSubject {
  static func coverage(
    rgba: Data, width: Int, height: Int, at point: CGPoint?, following previous: Data? = nil
  ) throws -> Data? {
    guard (1...512).contains(width), (1...512).contains(height),
      rgba.count == 4 * width * height,
      let provider = CGDataProvider(data: rgba as CFData),
      let image = CGImage(
        width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
        provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent
      )
    else { return nil }

    let request = VNGenerateForegroundInstanceMaskRequest()
    let handler = VNImageRequestHandler(cgImage: image)
    try handler.perform([request])
    guard let observation = request.results?.first,
      let instance = instance(
        in: observation, at: point, following: previous,
        previousWidth: width, previousHeight: height)
    else { return nil }
    let mask = try observation.generateScaledMaskForImage(forInstances: [instance], from: handler)
    guard CVPixelBufferGetWidth(mask) == width, CVPixelBufferGetHeight(mask) == height,
      CVPixelBufferLockBaseAddress(mask, .readOnly) == kCVReturnSuccess
    else { return nil }
    defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(mask) else { return nil }
    let stride = CVPixelBufferGetBytesPerRow(mask)
    let format = CVPixelBufferGetPixelFormatType(mask)
    guard
      format == kCVPixelFormatType_OneComponent8 || format == kCVPixelFormatType_OneComponent32Float
    else { return nil }
    var result = Data(count: width * height)
    result.withUnsafeMutableBytes { (storage: UnsafeMutableRawBufferPointer) in
      let target = storage.bindMemory(to: UInt8.self)
      for y in 0..<height {
        let row = base.advanced(by: y * stride)
        if format == kCVPixelFormatType_OneComponent8 {
          memcpy(target.baseAddress!.advanced(by: y * width), row, width)
        } else {
          let values = row.assumingMemoryBound(to: Float.self)
          for x in 0..<width {
            target[y * width + x] = UInt8((min(1, max(0, values[x])) * 255).rounded())
          }
        }
      }
    }
    return result
  }

  private static func instance(
    in observation: VNInstanceMaskObservation, at point: CGPoint?, following previous: Data?,
    previousWidth: Int, previousHeight: Int
  ) -> Int? {
    let labels = observation.instanceMask
    guard !observation.allInstances.isEmpty,
      CVPixelBufferGetPixelFormatType(labels) == kCVPixelFormatType_OneComponent8,
      CVPixelBufferLockBaseAddress(labels, .readOnly) == kCVReturnSuccess
    else { return nil }
    defer { CVPixelBufferUnlockBaseAddress(labels, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(labels)?.assumingMemoryBound(to: UInt8.self)
    else { return nil }
    let width = CVPixelBufferGetWidth(labels)
    let height = CVPixelBufferGetHeight(labels)
    let stride = CVPixelBufferGetBytesPerRow(labels)
    if let point {
      guard point.x >= 0, point.x < 1, point.y >= 0, point.y < 1 else { return nil }
      let x = Int(point.x * CGFloat(width))
      let y = Int(point.y * CGFloat(height))
      let label = Int(base[y * stride + x])
      return observation.allInstances.contains(label) ? label : nil
    }
    if previous == nil && observation.allInstances.count == 1 {
      return observation.allInstances.first
    }
    var counts = [Int](repeating: 0, count: 256)
    var overlaps = counts
    var oldArea = 0
    for y in 0..<height {
      for x in 0..<width {
        let label = Int(base[y * stride + x])
        counts[label] += 1
        if let previous,
          previous[(y * previousHeight / height) * previousWidth + x * previousWidth / width] > 127
        {
          overlaps[label] += 1
          oldArea += 1
        }
      }
    }
    if previous != nil {
      func score(_ label: Int) -> Double {
        Double(overlaps[label]) / Double(max(1, oldArea + counts[label] - overlaps[label]))
      }
      guard let best = observation.allInstances.max(by: { score($0) < score($1) }),
        score(best) > 0.08
      else { return nil }
      return best
    }
    return observation.allInstances.max { counts[$0] < counts[$1] }
  }
}
