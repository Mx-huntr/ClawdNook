/// Logos with few details, easy to recognize even when tiny.
extension AppLogo {
    static let closeUp = AppLogo(id: "closeUp", name: "Close-up", x: 30, y: 30, side: 28) { canvas in
        canvas.fill(Palette.body)
        canvas.rect(32, 30, 26, 1, 0xFF9A78)
        canvas.rect(30, 30, 2, 28, Palette.bodyShade)
        canvas.rect(30, 54, 28, 4, Palette.bodyShade)
        for x in [36.0, 48] {
            canvas.rect(x, 39, 4, 8, Palette.ink)
            canvas.rect(x + 1, 40, 1, 2, Palette.white)
        }
    }

    static let peekaboo = AppLogo(id: "peekaboo", name: "Peekaboo", x: 21, y: 34, side: 46) { canvas in
        canvas.fill(0x57AFA8)
        canvas.disc(44, 60, 21, 0x7CC9C0)
        canvas.clawd(feet: 72, eyes: .wide) { pose in
            pose.showsLegs = false
            // The arms go down behind the ledge.
            pose.leftHand = (-3, 40)
            pose.rightHand = (1, 40)
        }
        // Ledge
        canvas.rect(21, 66, 46, 14, Palette.cream)
        canvas.rect(21, 66, 46, 1, 0xFFF4E2)
        canvas.rect(21, 70, 46, 1, 0xE8C79F)
        canvas.grippingHands([27, 55], y: 63)
    }

    /// The arch is the "n" of Nook.
    static let letterN = AppLogo(id: "letterN", name: "Letter N", x: 14, y: 24, side: 60) { canvas in
        let background: UInt32 = 0x24504E
        canvas.fill(background)
        canvas.arch(centerX: 44, centerY: 58, radius: 25, floor: 76, Palette.cream)
        canvas.arch(centerX: 44, centerY: 60, radius: 21, floor: 76, background)
        canvas.clawd(feet: 76)
    }

    static let shadow = AppLogo(id: "shadow", name: "Shadow", x: 15, y: 27, side: 57) { canvas in
        let shadow: UInt32 = 0x2B1712
        canvas.bands(from: 20, [(17, 0xF9754F), (11, 0xFB8F55), (10, 0xFDAA5E), (10, 0xFFC56C), (16, shadow)])

        // Clawd is drawn apart, then copied in a single color.
        let model = PixelCanvas()
        model.clawd(feet: 68, eyes: .hidden)
        for y in 0..<PixelCanvas.height {
            for x in 0..<PixelCanvas.width where model.isOpaque(x, y) {
                canvas.dot(Double(x), Double(y), shadow)
            }
        }
        for x in [35.0, 48] {
            canvas.sprite(["..##..", ".####.", "##..##"], x, 50, 0xFFE9A0)
        }
    }
}
