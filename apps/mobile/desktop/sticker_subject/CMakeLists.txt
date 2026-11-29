cmake_minimum_required(VERSION 3.14)
project(owntalk_sticker_subject LANGUAGES CXX)

# These two downloads happen at build time. Installed clients work offline.
if(POLICY CMP0135)
  cmake_policy(SET CMP0135 NEW)
endif()
include(FetchContent)
FetchContent_Declare(sticker_ort
  URL https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/1.23.2/microsoft.ml.onnxruntime.1.23.2.nupkg
  URL_HASH SHA256=25fe172f7fcdf34f2b5b02c8b997f6b88abc282956849d4af4335af23d0c4e4a)
FetchContent_MakeAvailable(sticker_ort)
set(model "${CMAKE_CURRENT_BINARY_DIR}/u2netp.onnx")
file(DOWNLOAD https://github.com/danielgatis/rembg/releases/download/v0.0.0/u2netp.onnx
  "${model}" EXPECTED_HASH SHA256=309c8469258dda742793dce0ebea8e6dd393174f89934733ecc8b14c76f4ddd8 TLS_VERIFY ON)

set(arch x64)
if(CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64|ARM64)$" OR CMAKE_GENERATOR_PLATFORM STREQUAL "ARM64")
  set(arch arm64)
endif()
add_library(owntalk_sticker_subject SHARED subject.cpp)
target_compile_features(owntalk_sticker_subject PRIVATE cxx_std_17)
target_include_directories(owntalk_sticker_subject SYSTEM PRIVATE "${sticker_ort_SOURCE_DIR}/build/native/include")
if(WIN32)
  set(runtime "${sticker_ort_SOURCE_DIR}/runtimes/win-${arch}/native")
  install(TARGETS owntalk_sticker_subject RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}" COMPONENT Runtime)
  install(FILES "${runtime}/onnxruntime.dll" DESTINATION "${CMAKE_INSTALL_PREFIX}" RENAME owntalk_sticker_ort.dll COMPONENT Runtime)
else()
  set(runtime "${sticker_ort_SOURCE_DIR}/runtimes/linux-${arch}/native")
  install(TARGETS owntalk_sticker_subject LIBRARY DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" COMPONENT Runtime)
  install(FILES "${runtime}/libonnxruntime.so" DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" RENAME libowntalk_sticker_ort.so COMPONENT Runtime)
endif()
install(FILES "${model}" DESTINATION "${CMAKE_INSTALL_PREFIX}/data/stickers" COMPONENT Runtime)
install(FILES model-notice.txt "${CMAKE_CURRENT_SOURCE_DIR}/../../android/app/release-licenses/notices/apache-2.0.txt"
  "${sticker_ort_SOURCE_DIR}/LICENSE" "${sticker_ort_SOURCE_DIR}/ThirdPartyNotices.txt"
  DESTINATION "${CMAKE_INSTALL_PREFIX}/data/stickers/licenses" COMPONENT Runtime)
