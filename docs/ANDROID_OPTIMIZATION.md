# Android optimization and 5 GB asset budget

## Hard size limit
The final Android install package and any required game-data pack must stay at or below **5 GB combined**. This is a ceiling, not a target to fill. Aim for about 4.0–4.5 GB maximum for the first full release, leaving room for updates.

The repository is currently a prototype foundation. No final APK size or performance result is claimed until Android export and device profiling are completed.

## Device and frame-rate goals

| Device class | Goal | Notes |
|---|---:|---|
| Weak Android phone, 4 GB RAM | 50–60 FPS | Low preset; 50 FPS is a target when hardware can sustain it |
| Mid-range phone | 60–90 FPS | Medium preset where supported |
| Powerful phone | 90–120 FPS | High preset if GPU and cooling allow |
| High-refresh flagship | 120–144+ FPS | Only when the display and hardware support it |

These are development targets, not guarantees. RAM capacity alone does not determine FPS: GPU, CPU, drivers, screen refresh, resolution and thermal limits all matter. Never advertise a device as meeting a target until it has been tested in a full match.

## Runtime performance manager

`scripts/performance_manager.gd` is registered as an autoload singleton. It provides:

- Low, Medium and High graphics presets.
- FPS choices: Auto, 30, 50, 60, 90, 120, 144, 165, 240 and uncapped.
- Auto FPS mode reads the active display refresh rate and caps rendering accordingly.
- Adaptive quality checks performance over several samples instead of changing settings every frame.
- In Auto mode, if quality reductions are not enough, the FPS cap steps down gradually (for example 120 → 90 → 60 → 50). Manual FPS caps are left unchanged.
- On Forward+/Mobile renderers, adaptive quality lowers the 3D render scale.
- On GL Compatibility, adaptive quality uses higher LOD thresholds, smaller positional shadow atlases and disables MSAA under load. Compatibility uses a different rendering path, so do not assume 3D scale adjustment is available there.
- Settings persist in `user://settings.cfg`.
- Rendering FPS can be above the fixed 60 Hz physics tick rate; physics remains at 60 Hz to control CPU load.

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
- Use Android-compatible GPU texture compression; ETC2 is a broad baseline. Use ASTC only with verified fallback behavior.
- Avoid uncompressed source textures in exported builds. Keep editable source assets outside exported runtime data where possible.
- Compress music and long ambience; reserve WAV for short effects where it is actually needed.
- Avoid duplicate audio, textures, meshes and materials across maps.
- Load only the active map and its required assets. Release map-specific resources when leaving a map.
- Keep shaders and visual effects mobile-friendly; avoid expensive screen-space effects by default.
- Prefer baked lighting; limit real-time lights and shadow-casting lights.
- Use simple collision shapes and avoid excessive physics bodies.
- Pool frequently spawned visual objects rather than constantly creating and freeing them.
- Use visibility culling and update distant/non-visible gameplay objects less frequently.
- Keep bot decision updates staggered rather than running expensive decisions on every frame.

## CPU, GPU, memory and heat

- Keep gameplay physics at a controlled fixed tick rate; do not run expensive AI decisions at render frequency.
- Limit active bots, physics bodies, particles, decals and dynamic lights per device profile.
- Avoid per-frame allocations; reuse arrays, nodes and visual objects where practical.
- Unload inactive maps and their resources after a scene transition.
- Track frame time, FPS, memory, loading time and thermal throttling during device tests.
- When a device sustains low FPS, lower rendering quality. Do not repeatedly change settings every frame.
- Thermal adaptation must be based on measured device behavior; this prototype does not yet read Android thermal status directly.

## Android controls and display

- Support ARM64 Android builds.
- Keep touch UI responsive and scale it for different aspect ratios.
- Keyboard and mouse input must remain available on devices that support it.
- Auto FPS mode follows the detected display refresh rate. Manual caps are available for battery and heat control.
- A 120/144 FPS cap does not force a display to run at 120/144 Hz; Android display mode and hardware must support it.

## Release checks

Before calling a build optimized, measure it on actual Android exports and devices:

1. Record APK/AAB size and total installed data size.
2. Test launch, menu, a full bot match and map transitions.
3. Measure average FPS, 1% low FPS, frame time, memory use, temperature and loading times on low-, mid- and high-tier devices.
4. Test 50/60/90/120/144 FPS caps only on displays that support those rates.
5. Confirm graphics presets actually change visual quality and reduce load.
6. Confirm the combined install/data footprint is below 5 GB.

Do not claim a size or FPS result until it has been measured on a real build and device.
