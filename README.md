# Las Venturas State

Mobile-first 3D winter open-world prototype built with Godot 4.3+.

## First development pass
- Small procedural snowy terrain with rolling hills.
- Curved asphalt road with snow shoulders and collision.
- Third-person camera and basic player movement.
- On-screen virtual joystick and compact status panel.
- Custom original winter loading screen; no Godot splash screen.

## Asset status — important
The requested `paksisoma/mta-winter` project is an MTA:SA texture-replacement resource. Its README says it replaces San Andreas textures with image files (about 142 MB); it does not provide road meshes, mountain meshes, or a Godot-ready world. The repository has no clear license file, so its images are not bulk-copied into this project without redistribution permission and conversion checks.

The Winter HD Roads page is a road texture mod for GTA San Andreas, not a 3D road model pack. The current road is a prototype mesh and will be retextured when a permitted source texture is available.

The player visual is explicitly temporary. A properly rigged human character with sourced walk/idle animations has not yet been integrated. This prototype must not be presented as having that finished character until the model and animation files are added.

## Open
Open this folder in Godot 4.3 or newer. Main scene: `res://scenes/boot.tscn`.

## Android
Godot's Android export templates and Android SDK/JDK are required to export an APK. GitHub stores the source project; it does not itself run the game on a phone.
