# Audio Prism Fluid 2.0 (MVP)

The 3D Spatial Soundscape & Fluid Interaction Engine.

## Features
- **Fluid Surface**: Metal-based interactive ripple simulation.
- **3D Spatial Audio**: `AVAudioEnvironmentNode` integration for immersive sound.
- **Dynamic Attenuation**: Sound sources volume and panning adjust based on distance from the listener (screen center).
- **Reactive Visuals**: Ripple intensity is linked to real-time audio gain.

## Architecture
- `AudioEngine.swift`: Manages the `AVAudioEngine`, `AVAudioEnvironmentNode`, and spatial mapping.
- `FluidViewModel.swift`: Orchestrates the interaction between the visual surface and the audio engine.
- `MetalView.swift`: High-performance rendering of the fluid surface.
- `FluidShader.metal`: GPU-accelerated ripple effects.

## Quick Start
1. Open the project in Xcode.
2. Add your MP3 stems to the bundle named `stem_0.mp3`, `stem_1.mp3`, etc.
3. Run on a physical device or simulator (iPhone recommended).
4. Tap the surface to begin the session.
