# ClawdNook

Clawd, a small pixel art companion, finds his nook on your Mac. He walks along the Dock, jumps on it,
comes down with a parachute, and changes outfits.

<img src="Logo.png" width="160" alt="ClawdNook logo">

Made by [Mx-huntr](https://github.com/Mx-huntr). Unofficial fan project, not affiliated with Anthropic.

## Use

Open ClawdNook from your Applications. The control panel lets you pick a style and a logo, and change his size, speed and habits.
Closing the panel leaves Clawd on screen. Open the app again to bring the panel back.

- Drag him to move him
- Click to make him hop, double-click for the next style
- Click his parachute in flight to pop it. He survives.
- Right-click for the menu

## Build

Requires macOS 13 or later and the Xcode command line tools.

```bash
./build.sh install
```

This builds the app, moves it to your Applications folder and opens it.
Without `install`, `ClawdNook.app` stays in this folder.

## Code

| Folder | What it contains |
| --- | --- |
| `Sources/App` | Start of the app, menus, icon, name and author |
| `Sources/Settings` | Saved preferences, opening at login |
| `Sources/Pet` | Clawd's behavior: walking, falling, Dock, mouse |
| `Sources/Drawing` | Pixel canvas, body, parachute |
| `Sources/Outfits` | One file per style |
| `Sources/Logos` | The logos to choose from |
| `Sources/Panel` | The control panel, in SwiftUI |
| `Sources/Tools` | Command line rendering |

### Add a style

1. Copy a file in `Sources/Outfits`, such as `ClawdOutfit.swift`, and change its `id` and `name`.
2. Draw the clothes in `drawWorn` and the animation in `drawActivity`.
3. Add it to `Outfit.all` in `Outfit.swift`. It then appears in the panel and the menu.

### Add a logo

1. Draw it in one of the files of `Sources/Logos`, such as `SimpleLogos.swift`.
2. Add it to `AppLogo.all` in `AppLogo.swift`. The one named `standard` is built into the app.

## License

The code is under the [MIT License](LICENSE). The license does not cover the Clawd character,
which belongs to Anthropic.
