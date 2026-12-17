#!/bin/bash
set -euxo pipefail

export ONNXRUNTIME_ROOT_DIR="${PREFIX}"
export INTEL_OPENVINO_DIR="${PREFIX}"

cmake -G Ninja -B build ${CMAKE_ARGS} \
    -DCMAKE_BUILD_TYPE=Release \
    -DOVEP_PLUGIN_BUILD_TESTS=OFF \
    -DOVEP_PLUGIN_BUILD_TOOLS=OFF \
    -DOVEP_PLUGIN_BUNDLE_RUNTIME=OFF \
    -DOVEP_PLUGIN_PRODUCTION_BUILD=ON \
    -DGIT_COMMIT_ID="v${PKG_VERSION}" \
    -DFETCHCONTENT_FULLY_DISCONNECTED=ON
cmake --build build --target onnxruntime_providers_openvino_plugin --parallel "${CPU_COUNT}"

mkdir -p "${PREFIX}/lib"
cp -P build/plugin/libonnxruntime_providers_openvino_plugin.so* "${PREFIX}/lib/"

mkdir -p "${PREFIX}/share/onnxruntime/ep_plugins"
cat > "${PREFIX}/share/onnxruntime/ep_plugins/onnxruntime-ep-openvino.json" <<JSON
{
  "registration_name": "OpenVINOExecutionProvider",
  "library_path": "${PREFIX}/lib/libonnxruntime_providers_openvino_plugin.so",
  "ep_names": ["OpenVINOExecutionProvider", "OpenVINOExecutionProvider.AUTO"]
}
JSON
