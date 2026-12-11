# Atmosphere

<p align="center">
  <img src="docs/hero.jpg" width="760" alt="A four-point color field rendered by Atmosphere at its default settings">
</p>

A gradient and color-field studio inspired by the work of Ana Montiel and the subjective experience of weather.

The idea is to work with gradients at two levels:

- **Primitive layer:** fine control over colors, mesh geometry, diffusion, falloff, blending, distortion, and grain.
- **Atmospheric layer:** an abstraction of these parameters into more intuitive qualities like haze, fog, mist, and shadows.

The goal is to design gradients as much by how they feel as by their underlying mathematical properties.

## Weather

The same four color points with one atmospheric control turned up at a time. Every image is real output from the `FieldRenderer` engine.

<p align="center">
  <img src="docs/weather.jpg" width="760" alt="The same gradient four ways: clear, haze, fog, and mist">
</p>

## What you can do

- **Place color sources** by dragging points on the canvas. Each one has its own radius, strength, stretch, rotation, and falloff.
- **Stack layers** with Normal, Screen, Multiply, Overlay, Add, or Lighten blending, and set each layer's opacity, softness, and domain warp.
- **Pick the interpolation space** per layer: sRGB, linear RGB, OKLab, or OKLCH.
- **Add weather:** haze, fog, mist, and shadows, tinted by one atmospheric color, at an adjustable scale.
- **Finish the surface** with grain and dithering, using a seed so every render is reproducible.
- **Export** an 8-bit PNG (up to 8K) or a 16-bit TIFF (up to 16K). Projects save and open as JSON.

## Running it

Requires macOS 13 or newer and the Apple command line tools (`xcode-select --install`).

```bash
./build.command
```

This builds a release binary, wraps it in `Atmosphere.app`, and opens it.

## Layout

```
Sources/Atmosphere/      SwiftUI app: studio UI, project model, PNG/TIFF export
Sources/FieldRenderer/   C++ renderer: color-field math, OKLab, weather, grain (multithreaded)
Tests/renderer_test.cpp  determinism, source placement, interpolation modes, weather response
```
