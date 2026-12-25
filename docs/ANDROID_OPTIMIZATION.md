# Android optimization and 5 GB asset budget

## Hard size limit
The final Android install package and any required game-data pack must stay at or below **5 GB combined**. This is a ceiling, not a target to fill. Keep a safety margin for future updates; aim for about 4.0–4.5 GB maximum for the first full release.

The current repository is only a prototype foundation. No final APK size is claimed until Android export produces a real package and it is measured.

## Initial content budget

| Content group | Maximum budget |
|---|---:|
| Maps and environment textures/meshes | 1.60 GB |
| Characters, equipment and animations | 0.85 GB |
| Cosmetic content | 0.45 GB |
| Audio and music | 0.35 GB |
| UI, effects and shared resources | 0.35 GB |
| Engine, shaders and other app data | 0.55 GB |
| Update/measurement reserve | 0.35 GB |
| **Total planning budget** | **4.50 GB** |

Budgets are planning limits, not measured sizes. If a category exceeds its allocation, reduce or stream content instead of increasing the 5 GB ceiling.

## Rules to apply whenever assets are added

- Prefer GLB/glTF for 3D models; remove hidden geometry and unused material slots.
- Use mesh LODs for large visible objects and simpler collision meshes.
- Reuse materials and texture atlases to reduce draw calls and duplicated data.
- Use 2K textures only for hero assets; use 1K or 512 px for ordinary props and smaller sizes for distant/small details.
- Import textures with GPU compression suitable for Android (ETC2 baseline; ASTC only when device support and fallback behavior are verified).
- Avoid uncompressed source textures in exported builds. Keep editable source assets outside exported runtime data where possible.
- Compress music and long ambience; reserve WAV for short effects where it is actually needed.
- Avoid duplicate audio, textures, meshes and materials across maps.
- Load only the active map and its required assets. Release map-specific resources when leaving a map.
- Keep shaders and visual effects mobile-friendly; avoid expensive screen-space effects by default.
- Use baked lighting where practical; limit real-time lights and shadow-casting lights.
- Use simple collision shapes and avoid excessive physics bodies.
- Pool frequently spawned visual objects rather than constantly creating and freeing them.

## Performance targets

- Renderer baseline: Godot GL Compatibility for broad Android support.
- Frame-rate target: 60 FPS on capable devices; provide a 30 FPS option for weaker devices.
- Graphics presets planned: Low, Medium and High.
- Low preset should reduce render scale, shadow quality, effects and view distance.
- Avoid forcing maximum resolution or high graphics settings on every phone.
- Keep touch UI responsive and scale it for different aspect ratios.
- Keyboard and mouse input must remain available without requiring touch controls.

## Release checks

Before calling a build optimized, measure it on actual Android exports and devices:
1. Record APK/AAB size and total installed data size.
2. Test launch, menu, one full bot match and map transitions.
3. Measure frame rate, memory use, temperature and loading times on low-, mid- and high-tier devices.
4. Test graphics presets and confirm the Low preset remains playable.
5. Confirm the combined install/data footprint is below 5 GB.

Do not claim a size or FPS result until it has been measured.


## Performance target: weak Android devices

- Minimum supported memory target: 4 GB RAM devices.
- Low graphics preset target: stable 50 FPS where the device GPU/CPU can sustain it; 30 FPS fallback on weaker hardware.
- Medium/high presets are quality options, not guaranteed 50 FPS targets.
- Add adaptive resolution and scalable shadow, effects, texture, and view-distance settings.
- Use object pooling, visibility culling, LOD, compressed textures, and conservative limits for active bots and effects.
- Profile CPU, GPU, memory, thermal throttling, and frame-time on real 4 GB devices before claiming performance support.
- Never promise 50 FPS on every 4 GB phone: chipset, GPU, cooling, Android version, and display refresh rate all matter.
