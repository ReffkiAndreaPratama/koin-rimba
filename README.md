# Koin Rimba

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS%20%7C%20Android-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

A light arcade catch-'em-up and spin-off of the BURU universe: move the basket, catch falling coins and tusks, dodge bombs, and keep your lives.

![Title](shots/title.png)
![Gameplay](shots/game.png)

## Features

- Catch coins and tusks for points; consecutive catches build a combo multiplier (up to x5).
- Bombs cost a life, reset the combo and shake the screen.
- Hearts restore a life (up to 5); hourglasses slow everything down for 4 seconds.
- Falling speed and bomb chance increase over time.
- Best score saved between sessions (via the `Scores` autoload).
- Animated title screen, pause menu and a game-over panel with instant retry.
- Procedural sound effects (via the `Sfx` autoload) - no audio files.
- 1280x720 landscape layout with keyboard and touch/drag controls.

## Controls

| Action | Control |
| --- | --- |
| Move the basket | `A` / `D` or left / right arrow |
| Move (touch) | Drag a finger across the screen |
| Move (mouse) | Hold the left mouse button and drag |
| Pause | `Esc` or the `II` button |

## Running

1. Open Godot 4.7, choose **Import**, then select `koin-rimba/project.godot`.
2. Press **F5**.

Or from the terminal:

```powershell
godot --path koin-rimba
```

## Project structure

```
koin-rimba/
├─ project.godot
├─ scenes/
│  ├─ title.tscn          # animated title screen
│  └─ game.tscn           # gameplay scene
├─ scripts/
│  ├─ title.gd            # falling coins, wobbling title, menu
│  ├─ game.gd             # basket, spawning, scoring, HUD, pause & game over
│  └─ autoload/
│     ├─ sfx.gd           # procedural sound effects
│     └─ scores.gd        # best score persistence
├─ assets/sprites/        # pixel-art basket, coin, tusk, bomb, heart, hourglass
└─ shots/                 # screenshots used in this README
```

## Credits

- Pixel-art sprites in `assets/sprites/` are original art made for this project.
- Sound effects are synthesized procedurally at runtime; the UI font is Godot's built-in font.
- Made with Godot Engine 4.7 (MIT License, (c) Juan Linietsky, Ariel Manzur and the Godot community). Not an official Godot product.

## License

MIT - see [LICENSE](LICENSE).
