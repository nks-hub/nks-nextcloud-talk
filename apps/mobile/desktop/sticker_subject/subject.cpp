#define ORT_API_MANUAL_INIT
#include <onnxruntime_cxx_api.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <vector>

#if defined(_WIN32)
#define STICKER_API extern "C" __declspec(dllexport)
#else
#define STICKER_API extern "C" __attribute__((visibility("default")))
#endif

namespace {
constexpr int edge = 320;
constexpr int plane = edge * edge;

float sample(const uint8_t* rgba, int w, int h, float x, float y, int ch) {
  x = std::clamp(x, 0.f, static_cast<float>(w - 1));
  y = std::clamp(y, 0.f, static_cast<float>(h - 1));
  int x0 = static_cast<int>(x), y0 = static_cast<int>(y);
  int x1 = std::min(w - 1, x0 + 1), y1 = std::min(h - 1, y0 + 1);
  auto pixel = [&](int col, int row) { return rgba[4 * (row * w + col) + ch]; };
  float dx = x - x0, dy = y - y0;
  float top = (1.f - dx) * pixel(x0, y0) + dx * pixel(x1, y0);
  float bottom = (1.f - dx) * pixel(x0, y1) + dx * pixel(x1, y1);
  return (1.f - dy) * top + dy * bottom;
}

struct Detector {
  Ort::Env env{ORT_LOGGING_LEVEL_ERROR, "sticker"};
  Ort::SessionOptions options;
  Ort::Session session{nullptr};
  explicit Detector(const char* path) {
    options.SetIntraOpNumThreads(3);
    options.SetInterOpNumThreads(1);
    session = Ort::Session(env, std::filesystem::u8path(path).c_str(), options);
  }
};
}  // namespace

// Called on a Dart worker isolate. Buffers belong to the caller.
using GetRuntime = const OrtApiBase* (ORT_API_CALL*)();
STICKER_API int sticker_foreground(GetRuntime runtime, const char* path, const uint8_t* rgba, int w,
                                   int h, uint8_t* result) noexcept {
  if (!runtime || !path || !rgba || !result || w < 1 || h < 1 || w > 512 || h > 512) return 0;
  try {
    static const bool ready = [runtime]() {
      const OrtApi* api = runtime()->GetApi(ORT_API_VERSION);
      if (!api) return false;
      Ort::InitApi(api);
      return true;
    }();
    if (!ready) return 0;
    static Detector detector(path);
    std::vector<float> rgb(3 * plane);
    float peak = 1;
    for (int y = 0; y < edge; ++y) {
      for (int x = 0; x < edge; ++x) {
        for (int c = 0; c < 3; ++c) {
          float value = sample(rgba, w, h, (x + .5f) * w / edge - .5f,
                               (y + .5f) * h / edge - .5f, c);
          rgb[c * plane + y * edge + x] = value;
          peak = std::max(peak, value);
        }
      }
    }
    constexpr std::array<float, 3> mean{.485f, .456f, .406f}, sd{.229f, .224f, .225f};
    for (int c = 0; c < 3; ++c) {
      for (int i = 0; i < plane; ++i) {
        float& value = rgb[c * plane + i];
        value = (value / peak - mean[c]) / sd[c];
      }
    }
    auto mem = Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault);
    const std::array<int64_t, 4> shape{1, 3, edge, edge};
    auto tensor = Ort::Value::CreateTensor<float>(mem, rgb.data(), rgb.size(),
                                                   shape.data(), shape.size());
    Ort::AllocatorWithDefaultOptions alloc;
    auto input = detector.session.GetInputNameAllocated(0, alloc);
    auto output = detector.session.GetOutputNameAllocated(0, alloc);
    const char* inputs[]{input.get()}, *outputs[]{output.get()};
    auto predictions = detector.session.Run(Ort::RunOptions{nullptr}, inputs, &tensor, 1, outputs, 1);
    const auto& prediction = predictions.front();
    if (prediction.GetTensorTypeAndShapeInfo().GetElementCount() != plane) return 0;
    const float* mask = prediction.GetTensorData<float>();
    auto [low, high] = std::minmax_element(mask, mask + plane);
    const float span = *high - *low;
    if (!std::isfinite(span) || span < .15f || *high < .5f) return 0;
    for (int i = 0; i < plane; ++i) {
      result[i] = static_cast<uint8_t>(std::lround(255.f * (mask[i] - *low) / span));
    }
    return 1;
  } catch (const std::exception&) {
    return 0;
  }
}
