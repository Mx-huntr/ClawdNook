import AppKit

// `build.sh` and developers can render pictures from the command line. Otherwise the app starts normally.
if !CommandLineTools.run(CommandLine.arguments) {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    // NSApplication does not keep its delegate alive.
    withExtendedLifetime(delegate) { app.run() }
}
