# PeakXels pause menu handoff for Astra 6.3

## Prompt to give Astra

> Open the PeakXels Godot project. Read docs/astra-pause-handoff.md and docs/pause-menu.md. Use the supplied scenes, scripts, UIDs, artwork and WAVs as the source of truth. Preserve all paths, node names, settings, timings, colors, audio levels, and input behavior. Check for local changes before merging. Run the smoke test below and compare the menu against docs/pause-reference.png. Report any differences. Keep the two return buttons disabled and leave unrelated gameplay unchanged.

## Reproduce the project

The handoff ZIP is a patch for PeakXels at commit `c7d82d2fde7215dfdfd336d8a9a4c5b18921c281` on `feat/pea-143-buttons`. Use a separate clean checkout of that commit. Extract over its root alongside project.godot, retaining folder names, .uid and .import files. The package includes changes that were uncommitted when the handoff was prepared. If your copy already has the reorganized menu, skip extraction.

Use Godot 4.7.1 and open project.godot. Allow import to finish. The project supplies the tutorial, player SpriteFrames, TouchControls and BackgroundMusic autoload. Keep the 1800 × 800 canvas, expand stretch aspect and nearest sprite filtering. The reference was captured at 1080 × 480 on Windows. Install Georgia for the same serif text if available. System font fallback, random star positions, current animation frame and render timing can affect screenshots.

![Pause menu during a tap](pause-reference.png)

This capture shows a reaction with Music at 64% and SFX at 82%. These are test settings. The initial sliders normally show 100%.

## Integration points

- scripts/player/pause_button.gd remains attached to Player/UI/PauseButton. Its pressed signal opens the menu. Player/UI/SettingsPanel instances scenes/player/pause_menu.tscn.
- Keep the controller beside the pause directory. Under scripts/player/pause the folders are organized as follows.

- **animations** — `entrance.gd`, `menu_tween.gd`, `idle.gd`, `spin.gd`, `double_hop.gd`, `sidestep.gd`, `wiggle.gd`
- **effects** — `stars.gd`, `gears.gd`, `star_burst.gd`, `highlight.gd`
- **controls** — `preview.gd`, `layout.gd`, `volume.gd`, `quit_confirmation.gd`

- The HUD uses assets/system/controls/buttons/pause_button/pause_button.svg and the existing pressed texture. Preserve assets/system/menus/pause/astral for the panel, gem, sparks, gears, chime and four reaction sounds. The earlier observatory illustration and alternate pause icon are unused.
- See [the detailed guide](pause-menu.md) for the script map, Tween settings, interaction rules and timing.

## Verification

Run from the project root with the Godot executable on PATH.

```sh
godot --headless --import
godot --headless --max-fps 80 --quit-after 2400 --script tests/pause_menu_smoke.gd
```

Look for PASS and all four reaction names. A timeout alone does not count. The check exercises three pause cycles, gear directions, SFX levels, quit cancellation and 50 taps. It runs in an isolated process and does not save settings.

Press F5 and test the HUD button and Escape. Confirm the dark overlay, 0.2-second fade, 70-pixel upward entrance over 0.36 seconds, centered idle sprite, goal, two disabled return buttons, rotating corner gears and frozen world. Check slider audio by ear, rapid taps, Resume mid-reaction and reopening. The headless test cannot verify sound quality or physical touch input.

The original observatory interior scene references a grass texture with different capitalization and an outdated UID. Windows falls back to the path. On case-sensitive systems check the exact spelling of Astrologika_Dark_Grass_16px.png if the tutorial fails to load.
