# ClawdNook

<p>
  <img src="Logo.png" width="140" alt="ClawdNook logo">
  <img src="Screenshots/parachute.png" height="140" alt="Clawd with his parachute">
</p>

Clawd living on your Mac desktop. He walks on the Dock, changes outfits and comes down with a parachute
(click on it while he's flying).

You can drag him around, click him, or right-click for the menu. Open the app again to get the settings:
outfits, size, speed, app logo, light/dark theme.

<p>
  <img src="Screenshots/styles.png" width="250" alt="Outfits">
  <img src="Screenshots/logos.png" width="250" alt="App logos">
  <img src="Screenshots/settings.png" width="250" alt="Settings">
</p>

## Install

You need macOS 13+ and the Xcode command line tools (`xcode-select --install`).

```bash
git clone https://github.com/Mx-huntr/ClawdNook.git
cd ClawdNook
./build.sh install
```

It builds the app and puts it in your Applications folder.

To add an outfit, copy one from `Sources/Outfits`, change it and add it to the list in `Outfit.swift`.

## Known issues

- if your Dock is on the left or right, Clawd ignores it and walks at the bottom of the screen

## License

MIT, see [LICENSE](LICENSE). Clawd himself belongs to Anthropic, this is just a fan project and it's not affiliated with them.
