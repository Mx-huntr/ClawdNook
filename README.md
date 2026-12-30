![ClawdNook, a tiny friend living on your Mac](Banner.png)

# ClawdNook

<p>
  <img src="Logo.png" width="130" alt="ClawdNook logo">
  <img src="Screenshots/logo-nook.png" width="130" alt="Nook logo">
  <img src="Screenshots/logo-parachute.png" width="130" alt="Parachute logo">
  <img src="Screenshots/logo-peekaboo.png" width="130" alt="Peekaboo logo">
  <img src="Screenshots/logo-dock.png" width="130" alt="On the Dock logo">
  <img src="Screenshots/logo-window.png" width="130" alt="Window logo">
</p>

Clawd living on your Mac desktop. He walks on the Dock, changes outfits and comes down with a parachute
(click on it while he's flying).

You can drag him around, click him, or right-click for the menu. Open the app again to get the settings:
outfits, size, speed, app logo, light/dark theme.

<img src="Demo.webp" width="100%" alt="ClawdNook demo">

[Download the video with sound](https://github.com/Mx-huntr/ClawdNook/raw/main/Demo.mp4)

<p>
  <img src="Screenshots/styles.png" width="250" alt="Outfits">
  <img src="Screenshots/logos.png" width="250" alt="App logos">
  <img src="Screenshots/settings.png" width="250" alt="Settings">
</p>

## Install

Download `ClawdNook.zip` from the [latest release](https://github.com/Mx-huntr/ClawdNook/releases/latest),
unzip it and drag ClawdNook into your Applications folder. It works on Apple Silicon and Intel, macOS 13+.

The first time, macOS will say it can't verify the app because I don't have a paid Apple developer account.
Go to System Settings > Privacy & Security, scroll down and click "Open Anyway". You only do it once.

## Build it yourself

You need the Xcode command line tools (`xcode-select --install`).

```bash
git clone https://github.com/Mx-huntr/ClawdNook.git
cd ClawdNook
./build.sh install
```

To add an outfit, copy one from `Sources/Outfits`, change it and add it to the list in `Outfit.swift`.

## Known issues

- if your Dock is on the left or right, Clawd ignores it and walks at the bottom of the screen

## License

MIT, see [LICENSE](LICENSE). Clawd himself belongs to Anthropic, this is just a fan project and it's not affiliated with them.
