/// Logos where Clawd lives on a screen.
extension AppLogo {
    static let onTheDock = AppLogo(id: "onTheDock", name: "On the Dock", x: 17, y: 30, side: 54) { canvas in
        canvas.bands(from: 30, [(9, 0x3B2A6B), (8, 0x5B3585), (8, 0x8E4391), (8, 0xC95C8D), (8, 0xF08A7E), (13, 0xF9B27C)])
        canvas.stars([(24, 35), (36, 39), (62, 34), (54, 41)], opacity: 0.8)
        // Dock and its icons
        canvas.block(20, 68, 48, 12, 0xF4E9F2)
        canvas.rect(21, 68, 46, 1, Palette.white)
        let iconColors: [UInt32] = [0x3F8CFF, 0x35C26B, 0xFFC02E, 0xFF5D5D, 0x9B6BFF]
        for (index, color) in iconColors.enumerated() {
            let x = 23 + Double(index) * 9
            canvas.block(x, 71, 6, 6, color)
            canvas.rect(x + 2, 73, 2, 2, Palette.white)
        }
        canvas.clawd(feet: 68) { pose in
            pose.leftHand = (-4, -7)
            pose.rightHand = (2, -7)
        }
    }

    /// Clawd holds on to the menu bar.
    static let hanging = AppLogo(id: "hanging", name: "Hanging", x: 13, y: 16, side: 62) { canvas in
        canvas.bands(from: 0, [(40, 0x4FB3E8), (16, 0x6FC4EE), (28, 0x93D5F3)])
        canvas.cloud(15, 58)
        canvas.cloud(58, 66)
        canvas.clawd(feet: 66, eyes: .wide) { pose in
            pose.legSwing = 2
            pose.leftHand = (-4, -23)
            pose.rightHand = (2, -23)
        }
        // Menu bar
        canvas.rect(0, 16, 88, 14, Palette.white)
        canvas.rect(0, 29, 88, 1, 0xCFE0EA)
        canvas.disc(33, 23, 2, 0x2A2A2E)
        canvas.rect(38, 22, 8, 3, 0x2A2A2E)
        canvas.rect(49, 22, 6, 3, 0x9AA4AD)
        canvas.grippingHands([22, 59], y: 26)
    }

    static let window = AppLogo(id: "window", name: "Window", x: 17, y: 30, side: 54) { canvas in
        canvas.bands(from: 30, [(14, 0x5B8DEF), (14, 0x6F7DEB), (13, 0x8470E3), (13, 0x9B66D8)])
        // Shadow, window and title bar
        canvas.block(20, 37, 48, 41, 0x4A3FA0)
        canvas.block(20, 36, 48, 40, 0xFFF6EA)
        canvas.block(20, 36, 48, 7, 0x3A2E2A)
        canvas.rect(20, 41, 48, 2, 0x3A2E2A)
        let buttonColors: [UInt32] = [0xFF5F57, 0xFEBC2E, 0x28C840]
        for (index, color) in buttonColors.enumerated() {
            canvas.rect(23 + Double(index) * 4, 38, 2, 2, color)
        }
        canvas.rect(24, 72, 40, 1, 0xE8D3BA)
        // Open eyes are drawn here, because Clawd's own eyes blink.
        canvas.clawd(feet: 72, eyes: .hidden)
        for x in [36.0, 49] { canvas.rect(x, 53, 3, 5, Palette.ink) }
    }

    static let console = AppLogo(id: "console", name: "Console", x: 11, y: 18, side: 66) { canvas in
        let dark: UInt32 = 0x3A3557
        let shade: UInt32 = 0x9E93C9
        canvas.fill(0xF4A9B8)
        canvas.block(17, 23, 54, 58, shade)
        canvas.block(17, 22, 54, 57, 0xE9E4F5)
        // Screen
        canvas.block(20, 25, 48, 36, dark)
        canvas.rect(22, 27, 44, 32, 0xBFE3C0)
        canvas.rect(22, 55, 44, 4, 0x8CC48F)
        canvas.clawd(feet: 55)
        // Buttons
        canvas.rect(26, 65, 3, 9, dark)
        canvas.rect(23, 68, 9, 3, dark)
        canvas.disc(54, 72, 2, 0xE0476B)
        canvas.disc(62, 67, 2, 0xE0476B)
        canvas.rect(38, 74, 4, 1, shade)
        canvas.rect(44, 74, 4, 1, shade)
    }
}
