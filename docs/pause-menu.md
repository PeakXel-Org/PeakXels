# PeakXels pause menu

Open [pause_menu.tscn](../scenes/player/pause_menu.tscn) to edit the panel. Run the tutorial with F5 to test it. The preview gets its frames from the player at runtime, so it appears empty in the standalone scene editor.

[Astra 6.3 handoff, reference screenshot and verification steps](astra-pause-handoff.md)

## Script guide

Start with [pause_button.gd](../scripts/player/pause_button.gd) for pause, resume and Escape. These operations share the saved gameplay state. The feature scripts live in [scripts/player/pause](../scripts/player/pause/).

Three scripts attach directly to nodes inside PanelContainer. IdlePreview uses `preview.gd`, Actions uses `volume.gd` and Confirm uses `quit_confirmation.gd`. Godot connects their controls in each script's `_ready()`. The other files are helpers loaded by those scripts or the pause button.

### animations

| File | Responsibility |
| --- | --- |
| [entrance.gd](../scripts/player/pause/animations/entrance.gd) | Fade and slide the panel into view |
| [menu_tween.gd](../scripts/player/pause/animations/menu_tween.gd) | Create Tweens that run during pause |
| [idle.gd](../scripts/player/pause/animations/idle.gd) | Step through the idle frames |
| [spin.gd](../scripts/player/pause/animations/spin.gd) | Turn through four directional poses |
| [double_hop.gd](../scripts/player/pause/animations/double_hop.gd) | Animate two vertical hops |
| [sidestep.gd](../scripts/player/pause/animations/sidestep.gd) | Move left and right |
| [wiggle.gd](../scripts/player/pause/animations/wiggle.gd) | Tilt the character from side to side |

### effects

| File | Responsibility |
| --- | --- |
| [highlight.gd](../scripts/player/pause/effects/highlight.gd) | Animate focused buttons and play the chime |
| [gears.gd](../scripts/player/pause/effects/gears.gd) | Rotate the corner gears |
| [stars.gd](../scripts/player/pause/effects/stars.gd) | Loop the background twinkles |
| [star_burst.gd](../scripts/player/pause/effects/star_burst.gd) | Reuse ten sparks for each tap |

### controls

| File | Responsibility |
| --- | --- |
| [layout.gd](../scripts/player/pause/controls/layout.gd) | Center and scale the panel |
| [volume.gd](../scripts/player/pause/controls/volume.gd) | Update sliders, percentage labels and audio levels |
| [quit_confirmation.gd](../scripts/player/pause/controls/quit_confirmation.gd) | Open or cancel the quit prompt and emit accepted |
| [preview.gd](../scripts/player/pause/controls/preview.gd) | Select reactions, play sounds and return to idle |

## How the menu works

1. [player_body.tscn](../scenes/player/player_body.tscn) places PauseButton, TouchControls and SettingsPanel under UI. [pause_button.gd](../scripts/player/pause_button.gd) handles the button and Escape.
2. On pause, the script remembers the time scale, music state and touch control visibility. It pauses the scene tree, sets the time scale to zero, pauses the music and hides the movement controls.
3. SettingsPanel processes while paused. The button script always processes so Escape can close the menu. The `MenuTween.create()` helper uses TWEEN_PAUSE_PROCESS and set_ignore_time_scale(true) so the entrance, stars and character keep moving on real time.
4. Resume kills the active menu Tweens and restores the saved gameplay state. Quit asks for confirmation. The two return buttons remain disabled until their destinations are implemented.

## Building the tap reaction

1. Add an AnimatedSprite2D named IdlePreview under PanelContainer. Center it at (215, 207) to match the rings in [frame.svg](../assets/system/menus/pause/astral/frame.svg). The panel scales as a unit when the window changes size.
2. In _ready(), share the gameplay sprite's SpriteFrames with the preview. Each sprite has its own animation and frame index, so changing the preview leaves the gameplay sprite alone.
3. Add a transparent Button named TapPlayer above the character. Its rectangle covers the character from (128, 69) to (302, 335). Keep it visible with transparent self-modulation so it receives pointer input. Connect pressed to _react() once in _ready().
4. In `play_idle()`, loop through idle_south. Each frame lasts its relative duration divided by the animation speed. The Tween sets the frame and waits that interval because normal playback gets zero game time.
5. Each tap calls `_react()`. It triggers a star burst, cancels the current preview Tween and resets the sprite. A new tap can interrupt a reaction. Taps are ignored while the quit prompt is open.
6. The script copies the keys of `REACTIONS`, removes `last_reaction`, then calls `pick_random()`. The first tap can select any reaction. Later taps choose among the other three, even after reopening the menu with the same player instance.
7. Each reaction ends with the same `play_idle()` callback. It restores the original position, zero rotation and first idle frame before restarting the idle loop.

| Reaction | Motion | Duration |
| --- | --- | --- |
| Spin | Hop and turn east, north, west and south | 0.56 s |
| Double hop | Jump 42 pixels, then 24 pixels | 0.72 s |
| Sidestep | Face left and right while stepping across the ring | 0.66 s |
| Wiggle | Tilt from side to side and straighten up | 0.60 s |

## Stars, audio and frame

Each tap restarts `burst.play(rest)`. Ten reusable sprites share the star texture and travel outward from the preview in a random orientation. A parallel Tween fades them over the last 0.32 seconds of the 0.45-second burst. Resume stops the sound, kills the burst and hides its sprites.

The `REACTIONS` dictionary pairs each motion with a WAV in [the pause sound effects folder](../assets/audio/sfx/pause_menu/). Spin plays a rising arpeggio, double hop plays two rising notes, sidestep plays three short taps and wiggle alternates pitches. A separate ReactionSound player replaces the previous clip on each tap.

### Rotating brass gears

The four Sprite2D nodes under `PanelContainer/Gears` share [gear.svg](../assets/system/menus/pause/astral/gear.svg). Each rotates around its own center. Move these nodes in the scene editor to adjust the corner positions.

When the menu opens, `Gears.play(panel)` starts a looping parallel Tween using the same real-time clock as the stars. TopLarge and BottomSmall turn clockwise. Their partners turn counterclockwise. Each track travels one full turn from its starting angle, so the loop has no visible jump.

Change `GEAR_TURN_SECONDS` in `gears.gd` to adjust the speed. The default is 32 seconds per revolution. Resume kills the Tween and leaves the angles intact. Reopen the menu to check that the gears continue from those angles without speeding up.

## Customization and checks

- Edit PanelContainer/Goal to change the objective. Move TapPlayer with IdlePreview if you reposition the rings.
- To add a reaction, copy `wiggle.gd` to a new file and edit its static `play(preview, tween)` function. In `preview.gd`, add an entry to `REACTIONS` with the preloaded script under `motion` and the WAV under `sound`. Append motion to the supplied Tween so the shared idle callback runs last. Reset any new animated properties in `_reset_preview()`. Keep at least two reactions to prevent consecutive repeats.
- Music adjusts BackgroundMusic. SFX controls the shared `SFX` audio bus for footsteps, menu chimes and reactions. For future interactions, set the Bus property of each AudioStreamPlayer or AudioStreamPlayer2D to `SFX`. Use the node’s Volume dB to balance individual clips.
- Pause, tap the player and watch for the return to idle. Tap repeatedly, then resume mid-reaction and pause again. Check that the character is centered, the world stays frozen and the return buttons remain disabled.
- On a phone, check tap accuracy in landscape and confirm the touch controls return after Resume.
