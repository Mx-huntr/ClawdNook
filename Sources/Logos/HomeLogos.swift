import Foundation

/// Logos where Clawd has found a cozy place.
extension AppLogo {
    // MARK: Nook

    static let nook = AppLogo(id: "nook", name: "Nook", x: 17, y: 30, side: 54) { canvas in
        let floor = 74.0
        // Wall, with a few bricks showing through the plaster
        canvas.fill(Palette.cream)
        for brick in [(19.0, 34.0), (62, 35), (66, 39)] {
            canvas.rect(brick.0, brick.1, 5, 2, 0xF0CDA4)
        }
        // Opening
        canvas.arch(centerX: 44, centerY: 57, radius: 25, floor: floor, 0xB5532F)
        canvas.arch(centerX: 44, centerY: 57, radius: 24, floor: floor, 0xE08A5A)
        canvas.arch(centerX: 44, centerY: 57, radius: 22, floor: floor, color: lampLight)
        // Lamp
        canvas.rect(44, 35, 1, 3, 0x2A1916)
        canvas.rows(44, 38, [(-1, 3), (-2, 5), (-3, 7), (-4, 9)], 0x3F8F8A)
        canvas.rect(42, 42, 5, 2, 0xFFE9A0)
        // Floor and rug
        canvas.rect(0, floor, 88, 1, 0xE08A5A)
        canvas.rect(0, floor + 1, 88, 9, 0xB5532F)
        canvas.rect(0, floor + 5, 88, 1, 0x96411F)
        canvas.rect(26, floor - 1, 37, 1, 0x57AFA8)
        canvas.rect(24, floor, 41, 2, 0x3F8F8A)
        canvas.clawd(feet: floor)
    }

    /// The back of the nook gets darker away from the lamp.
    private static func lampLight(_ x: Double, _ y: Double) -> UInt32 {
        switch hypot(x - 44, y - 42) {
        case ..<8: return 0xB8713A
        case ..<14: return 0x8A4E30
        case ..<21: return 0x653828
        default: return 0x472822
        }
    }

    // MARK: Tree

    static let tree = AppLogo(id: "tree", name: "Tree", x: 10, y: 14, side: 68) { canvas in
        let bark: UInt32 = 0x8A5A3A
        let darkBark: UInt32 = 0x6E4429
        let lightBark: UInt32 = 0xB57A4E
        canvas.fill(0xBFE8D2)
        // Trunk
        canvas.rect(14, 30, 60, 54, bark)
        canvas.rect(14, 30, 4, 54, darkBark)
        canvas.rect(70, 30, 4, 54, darkBark)
        for groove in [(20.0, 44.0, 8.0), (67, 40, 9), (20, 66, 9), (68, 66, 8)] {
            canvas.rect(groove.0, groove.1, 1, groove.2, darkBark)
        }
        // Hollow
        canvas.disc(44, 54, 24, lightBark)
        canvas.disc(44, 54, 22, 0x3A231A)
        canvas.rect(20, 72, 48, 4, lightBark)
        canvas.rect(14, 76, 60, 8, bark)
        canvas.clawd(feet: 72)
        // Leaves
        for (index, leaf) in [(12.0, 24.0), (28, 19), (46, 17), (63, 20), (77, 26)].enumerated() {
            canvas.disc(leaf.0, leaf.1, 11, index % 2 == 0 ? 0x4FA65B : 0x62BC6B)
        }
        for glint in [(18.0, 22.0), (36, 20), (52, 18), (66, 24)] {
            canvas.rect(glint.0, glint.1, 3, 1, 0x8AD678)
        }
    }

    // MARK: House

    static let house = AppLogo(id: "house", name: "House", x: 12, y: 18, side: 64) { canvas in
        canvas.fill(0xA9DDF5)
        canvas.cloud(13, 24)
        // Chimney
        canvas.rect(58, 24, 6, 14, 0x96411F)
        canvas.rect(57, 23, 8, 2, 0xB5532F)
        // Wall and roof
        canvas.rect(18, 44, 52, 32, Palette.cream)
        for line in 0..<22 {
            let width = Double(line) * 2.6 + 4
            canvas.rect(44 - width / 2, 24 + Double(line), width, 1, line % 4 == 3 ? 0x2F6F6B : 0x3F8F8A)
        }
        canvas.disc(44, 37, 3, 0xFFE9A0)
        // Door
        canvas.block(20, 47, 48, 30, 0xB5532F)
        canvas.block(22, 49, 44, 28, 0x472822)
        // Grass
        canvas.rect(0, 76, 88, 8, 0x6CBF5B)
        canvas.rect(0, 76, 88, 1, 0x8AD678)
        canvas.clawd(feet: 76)
    }

    // MARK: Camping

    static let camping = AppLogo(id: "camping", name: "Camping", x: 8, y: 12, side: 72) { canvas in
        canvas.bands(from: 0, [(30, 0x1E2A52), (16, 0x2C3E6E), (28, 0x3E5688), (12, 0x2F5D46)])
        canvas.stars([(14, 24), (24, 17), (66, 20), (74, 33), (58, 27), (16, 40)])
        // Tent
        for line in 0..<56 {
            let width = Double(line) * 1.2 + 2
            canvas.rect(44 - width / 2, 18 + Double(line), width, 1, 0xF2A93B)
            canvas.rect(44 - width / 2, 18 + Double(line), 3, 1, 0xC97F1F)
        }
        // Lit entrance
        for line in 0..<44 {
            let width = min(44, Double(line) * 1.7 + 2)
            canvas.rect(44 - width / 2, 30 + Double(line), width, 1, line < 14 ? 0xFFE9A0 : 0xFFD98A)
        }
        canvas.clawd(feet: 74)
        canvas.rect(0, 74, 88, 1, 0x4A8562)
    }

    // MARK: Box

    static let box = AppLogo(id: "box", name: "Box", x: 15, y: 25, side: 58) { canvas in
        canvas.fill(0xFFD166)
        canvas.rect(0, 74, 88, 10, 0xF2B63C)
        // Inside of the box, behind Clawd
        canvas.rect(22, 50, 44, 4, 0x6E4422)
        canvas.clawd(feet: 60) { pose in
            pose.showsLegs = false
            pose.leftHand = (-4, -7)
            pose.rightHand = (2, -7)
        }
        // Front of the box, with its tape and open flaps
        canvas.rect(22, 54, 44, 24, 0xC98A4B)
        canvas.rect(22, 54, 3, 24, 0xA86D36)
        canvas.rect(22, 76, 44, 2, 0xA86D36)
        canvas.rect(41, 54, 6, 24, 0xE3B57E)
        canvas.rows(0, 54, [(16, 9), (15, 9), (14, 9), (13, 9)], 0xDDA268)
        canvas.rows(0, 54, [(63, 9), (64, 9), (65, 9), (66, 9)], 0xDDA268)
    }

    // MARK: Coffee

    static let coffee = AppLogo(id: "coffee", name: "Coffee", x: 14, y: 22, side: 62) { canvas in
        canvas.fill(0x5B3A2E)
        canvas.disc(44, 50, 27, 0x6E4938)
        for steam in [(33.0, 26.0), (43, 28), (53, 26)] {
            canvas.rect(steam.0, steam.1, 2, 3, Palette.cream, 0.8)
            canvas.rect(steam.0 + 1, steam.1 + 3, 2, 3, Palette.cream, 0.6)
            canvas.rect(steam.0, steam.1 + 6, 2, 2, Palette.cream, 0.4)
        }
        canvas.clawd(feet: 66) { pose in
            pose.showsLegs = false
            pose.leftHand = (-1, 3)
            pose.rightHand = (-1, 3)
        }
        drawMug(canvas)
        canvas.grippingHands([27, 55], y: 54)
        canvas.rect(18, 78, 52, 2, 0xD8CBB9)
    }

    private static func drawMug(_ canvas: PixelCanvas) {
        let shade: UInt32 = 0xD8CBB9
        // Handle
        canvas.rect(62, 60, 9, 3, 0xF4EDE2)
        canvas.rect(68, 60, 3, 13, 0xF4EDE2)
        canvas.rect(60, 71, 11, 3, shade)
        // Cup, narrower at the bottom
        let rows = (0..<21).map { line -> (Double, Double) in
            let inset = Double(max(0, line - 15))
            return (inset, 41 - 2 * inset)
        }
        canvas.rows(23, 57, rows, 0xFFFDF8)
        canvas.rect(23, 57, 3, 16, shade)
        canvas.rect(23, 57, 41, 1, Palette.white)
        canvas.rect(26, 64, 38, 3, 0x57AFA8)
    }

    // MARK: Good night

    static let goodNight = AppLogo(id: "goodNight", name: "Good Night", x: 8, y: 9, side: 72) { canvas in
        let night: UInt32 = 0x141B3A
        canvas.fill(0x2B3A67)
        // Round window
        canvas.disc(44, 45, 33, 0x8A5A3A)
        canvas.disc(44, 45, 31, 0xC98A56)
        canvas.disc(44, 45, 28, night)
        // Moon
        canvas.disc(57, 27, 5, 0xFFE9A0)
        canvas.disc(60, 25, 4, night)
        canvas.stars([(30, 28), (41, 21), (22, 40), (46, 30), (67, 40), (36, 34)])
        // Windowsill
        canvas.rect(0, 70, 88, 14, 0x8A5A3A)
        canvas.rect(0, 69, 88, 2, 0xC98A56)
        canvas.clawd(feet: 69, outfit: .sleep, eyes: .closed)
    }
}
