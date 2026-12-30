/// Logos where Clawd is out having fun.
extension AppLogo {
    static let parachute = AppLogo(id: "parachute", name: "Parachute", x: 2, y: 0, side: 84) { canvas in
        canvas.bands(from: 0, [(50, 0x8FD0F0), (18, 0xA9DDF5), (16, 0xC6EAFA)])
        canvas.cloud(4, 58)
        canvas.cloud(66, 66)
        canvas.cloud(62, 40)
        let body = canvas.clawd(feet: 78) { pose in
            pose.legSwing = 1
            pose.leftHand = (-6, -8)
            pose.rightHand = (4, -8)
        }
        ParachuteRenderer(canvas: canvas).draw(above: body, sway: 0)
    }

    static let moon = AppLogo(id: "moon", name: "Moon", x: 10, y: 14, side: 68) { canvas in
        canvas.fill(0x17143A)
        for index in 0..<22 {
            let x = 11 + pseudoRandom(index, 1) * 66
            let y = 15 + pseudoRandom(index, 2) * 42
            canvas.dot(x, y, Palette.white, 0.5 + pseudoRandom(index, 3) * 0.5)
        }
        // Earth
        canvas.disc(26, 29, 8, 0x3F8CFF)
        canvas.disc(23, 27, 3, 0x5CC96F)
        canvas.disc(29, 32, 2, 0x5CC96F)
        // Moon and its craters
        canvas.disc(44, 118, 48, 0xD9DAE6)
        for crater in [(24.0, 76.0, 8.0, 2.0), (52, 78, 10, 2), (38, 80, 5, 1)] {
            canvas.rect(crater.0, crater.1, crater.2, crater.3, 0xB4B6C9)
        }
        canvas.clawd(feet: 72, outfit: .astronaut)
    }

    static let skateboard = AppLogo(id: "skateboard", name: "Skateboard", x: 12, y: 20, side: 64) { canvas in
        let night: UInt32 = 0x2A1E5C
        let board: UInt32 = 0x4FD1C5
        canvas.fill(night)
        // Setting sun, cut by thicker and thicker lines
        canvas.disc(44, 48, 24, 0xFFC24B)
        for line in 0..<5 {
            canvas.rect(16, 56 + Double(line) * 4, 56, 1 + Double(line / 2), night)
        }
        canvas.clawd(feet: 73, outfit: .skateboard) { pose in
            pose.leftHand = (-4, -5)
            pose.rightHand = (2, -5)
        }
        // Board and wheels
        canvas.rect(22, 73, 44, 2, board)
        canvas.rect(19, 72, 4, 2, board)
        canvas.rect(65, 72, 4, 2, board)
        canvas.disc(29, 77, 2, Palette.white)
        canvas.disc(59, 77, 2, Palette.white)
        canvas.rect(12, 80, 64, 1, 0xE0569B)
    }
}
