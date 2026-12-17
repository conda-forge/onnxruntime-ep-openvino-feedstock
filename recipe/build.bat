@echo on

set "ONNXRUNTIME_ROOT_DIR=%LIBRARY_PREFIX%"
set "INTEL_OPENVINO_DIR=%LIBRARY_PREFIX%"

cmake -G Ninja -B build %CMAKE_ARGS% ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DOVEP_PLUGIN_BUILD_TESTS=OFF ^
    -DOVEP_PLUGIN_BUILD_TOOLS=OFF ^
    -DOVEP_PLUGIN_BUNDLE_RUNTIME=OFF ^
    -DOVEP_PLUGIN_PRODUCTION_BUILD=ON ^
    -DOVEP_PLUGIN_USE_MSVC_STATIC_RUNTIME=OFF ^
    -DGIT_COMMIT_ID=v%PKG_VERSION% ^
    -DFETCHCONTENT_FULLY_DISCONNECTED=ON
if errorlevel 1 exit 1
cmake --build build --target onnxruntime_providers_openvino_plugin --parallel %CPU_COUNT%
if errorlevel 1 exit 1

copy build\plugin\onnxruntime_providers_openvino_plugin.dll "%LIBRARY_BIN%\"
if errorlevel 1 exit 1

set "_MANIFEST_DIR=%LIBRARY_PREFIX%\share\onnxruntime\ep_plugins"
if not exist "%_MANIFEST_DIR%" mkdir "%_MANIFEST_DIR%"
if errorlevel 1 exit 1
set "_LIBRARY=%LIBRARY_BIN:\=/%/onnxruntime_providers_openvino_plugin.dll"
> "%_MANIFEST_DIR%\onnxruntime-ep-openvino.json" (
  echo {
  echo   "registration_name": "OpenVINOExecutionProvider",
  echo   "library_path": "%_LIBRARY%",
  echo   "ep_names": ["OpenVINOExecutionProvider", "OpenVINOExecutionProvider.AUTO"]
  echo }
)
if errorlevel 1 exit 1
type "%_MANIFEST_DIR%\onnxruntime-ep-openvino.json"
