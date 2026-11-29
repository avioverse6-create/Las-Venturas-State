# Las Venturas State

Mobile-first 3D winter open-world prototype built with Godot 4.3+.

## Imported winter textures
All image textures currently used for the winter road test area are original PNGs from `paksisoma/mta-winter`:

| Local file | Source image hash | Current use |
|---|---|---|
| `assets/textures/winter/mta_road_tracks.png` | `80c134a56716a49d87677c32b7569d884340a5c2` | Main road surface with snowy tire tracks |
| `assets/textures/winter/mta_winter_gravel.png` | `59f624e9c6f0f5995587aaab23b4bbc730b2a714` | Terrain, road shoulders and hills |
| `assets/textures/winter/mta_winter_fence.png` | `565a2e33fcab220b2fa585e34a978cb48b638dc5` | Roadside fence panels |
| `assets/textures/winter/mta_winter_rail.png` | `8afd58b2005121242f1acdba69503bba9539b44b` | Imported original metal/rail texture; not yet mapped onto a mesh |

No outside image pack or generated substitute is used for these surfaces.

## First map pass
- Small rolling snowy terrain.
- Curved road mesh with UV mapping.
- Road, terrain, shoulders and roadside barriers have collision.
- Third-person camera and basic player movement.
- Mobile joystick and compact status HUD.
- Custom winter loading screen instead of the default Godot splash.

## Still incomplete
- Player is currently a temporary placeholder; the rigged human and sourced walk/idle animations are not integrated yet.
- The full MTA winter image collection has not been imported or classified yet.
- This is a first test area, not the finished open world.
- The project has not yet been run in Godot or validated on an Android device.

## Open
Open this folder in Godot 4.3 or newer. Main scene: `res://scenes/boot.tscn`.

## Android
Godot Android export templates and Android SDK/JDK are required to export an APK. GitHub stores the source project; it does not itself run the game on a phone.

Source texture repository: https://github.com/paksisoma/mta-winter
