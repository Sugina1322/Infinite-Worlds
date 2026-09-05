# World I Chronicle Shrine

The replacement uses the user's original FBX geometry and all four original PBR maps, not a newly generated design.

- Source: `D:\Downloads\d321ef9088ed288fd09e710cca509275.fbx`
- Source SHA-256: `cd61439e6f8ac1137ab85e637ceddf5f8c4895dce94970b423b4efef4548e772`
- Render mesh: 47,999 triangles, divided into three scenery sections and one floating cube.
- The scenery bounding-box center is X/Z `(0, 0)`, with its lowest point at Y `1.097286`.
- The entrance faces positive Z. The cube is separately aligned to X `0`.
- Original materials are preserved through shared color, normal, roughness, and metallic maps.
- The existing `WorldChroniclePrompt`, `ChronicleTablet`, and tutorial bindings are retained.

Run `scripts/install-chronicle-sanctuary.luau` through Studio's edit-mode scripting interface to restore the installation. It can reconstruct the model from the uploaded mesh assets. Previous visuals are retained in `ServerStorage.World1VisualBackups`.

The native model backup is `assets/world1/ChronicleSanctuary.rbxm`. It contains the scenery and functional Chronicle as separate roots; use the installer to restore the intended world hierarchy and spawn attributes.

`HasCustomChronicleSanctuary` prevents the old gray InitiateArch from respawning. `ChronicleSpawnPosition` keeps the spawn centered on the entrance approach. World II and its visuals are unchanged.

The original FBX contains 1,498,988 triangles. This version preserves the design and textures but is not a polygon-identical archival copy.

## Verification

Studio playtest on 2026-09-05 verified a grounded centered spawn, an unobstructed walk to the cube, the E-hold interaction, and tutorial progression from `chronicle` to `forge`. The cube remains at X `0` during rotation. The gray `InitiateArch` is absent after restarting play. No new gameplay errors appeared; existing Studio Assistant version warnings remain unrelated to this model.
