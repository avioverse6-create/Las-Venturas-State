# Las Venturas State

Mobile-first 3D winter open-world prototype built with Godot 4.3+.

## Winter surface integration
- The road surface uses the actual MTA Winter PNG `80c134a56716a49d87677c32b7569d884340a5c2.png` from `paksisoma/mta-winter`.
- The same source image is currently used on the snowy ground, road shoulders, and hill surfaces. No substitute road or snow image was generated or downloaded from another pack.
- The road mesh has UV coordinates mapped along its length and across its width.
- The road, terrain, and shoulder meshes have collision shapes.
- The source texture is stored at `assets/textures/winter/mta_road_tracks.png`.

Source: https://github.com/paksisoma/mta-winter  
The source config maps this image hash to San Andreas road texture names including `1linefreewyLOD` and `Tar_1line256HV_LOD`.

## Current prototype
- Small procedural snowy terrain with rolling hills.
- Curved road mesh with the MTA winter road texture.
- Third-person camera and basic player movement.
- On-screen virtual joystick and compact status panel.
- Custom original winter loading screen; no Godot splash screen.

## Still incomplete
- The player visual is temporary; the rigged human character and sourced walk/idle animations are not integrated yet.
- The map is a first small test area, not a finished open world.
- The complete MTA texture collection has not yet been imported; this first pass integrates the mapped road texture above.

## Open
Open this folder in Godot 4.3 or newer. Main scene: `res://scenes/boot.tscn`.

## Android
Godot's Android export templates and Android SDK/JDK are required to export an APK. GitHub stores the source project; it does not itself run the game on a phone.
