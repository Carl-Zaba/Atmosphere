# Atmosphere 0.1 — native procedural color fields

An experimental SwiftUI macOS application with a separate C++17 multithreaded renderer. No external libraries, accounts, subscriptions, network access, or AI inference are needed. This source release requires a local build; it is not a precompiled Mac app.

## Build on a Mac (macOS 13+, Swift 5.9+)

1. Extract the ZIP. Open Terminal and change to the extracted Atmosphere directory (you can type `cd ` and drag that directory into Terminal).
2. If Apple's command-line tools are not installed: `xcode-select --install`. Complete Apple's installer first.
3. Run `bash build.command`. It builds a release executable, creates and ad-hoc signs `Atmosphere.app` inside the project, and opens it. You can move the resulting app to Applications. If the build fails, run `swift --version` and `swift build -c release` to obtain the diagnostic.

## Workflow

- Select a layer. Drag color points on the canvas. Add or remove points; use the native color picker or enter an sRGB hex code and press Return.
- Shape each source with diffusion radius, relative strength, stretch, rotation and falloff. Set layer softness, sinusoidal domain warp, blend mode, opacity and interpolation space (sRGB, linear RGB, OKLab or circular-mean OKLCH).
- Weather controls apply a procedural veil after layer compositing. Haze is a broad, low-frequency tinted veil; fog uses multiscale density noise; mist uses stretched, finer noise; shadows darken the field with broad noise. All share tint (except shadows), spatial scale and seed. These are fixed mappings in v0.1, not editable weather graphs.
- Grain amount and size are specified in output pixels. Dithering is expressed in quantization steps. Preview grain is not a pixel-for-pixel match at different resolutions; export is rendered natively.
- Save a JSON project to preserve parameters, layers and deterministic seed. Open it again for editing.
- Export opaque lossless 8-bit sRGB PNG (up to 8192 pixels per side) or lossless, uncompressed 16-bit RGB TIFF (up to 16384 per side) with an sRGB ICC profile if available. TIFF writes 32-row strips to avoid a full-size frame in RAM. Large exports can be CPU-intensive and produce large files (a 16K square TIFF is approximately 1.5 GiB). PNG uses a full-size image buffer.

## Validation and limitations

The C++ engine was compiled and tested on Linux: deterministic strip rendering, color-source placement, alpha, four interpolation modes and weather response. Swift source passed a syntax parse and SwiftPM recognized the targets. The full macOS SwiftUI build, native UI interactions, and ImageIO/TIFF export have not been executed or validated on macOS. This is an experimental first source release; local build errors may still require fixes. No Metal GPU acceleration, undo history, layer reordering, editable weather subparameters, custom falloff curves, independent weather layers, directional shadow casting, Display P3 support or actual Bézier mesh topology yet. OKLCH uses circular hue averaging with chroma weighting, not a configurable pairwise hue path. The color field uses normalized weighted radial sources rather than a traditional patch mesh. Dither and grain are simple procedural noise. The renderer supports hard limits only through the UI/export logic; use reasonable dimensions and finite values in projects.

Run the standalone engine test on a machine with a C++17 compiler:

```
c++ -std=c++17 -O2 -pthread -ISources/FieldRenderer/include Sources/FieldRenderer/Renderer.cpp Tests/renderer_test.cpp -o /tmp/atmosphere_test
/tmp/atmosphere_test
```
