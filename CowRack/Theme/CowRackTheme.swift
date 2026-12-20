import SwiftUI

/// Modern Eurorack Obsidian & Brushed Aluminum studio palette matching CowRack Android.
enum CowRackColors {
    static let bgChassis     = Color(hex: 0x0C0E12)
    static let bgRail        = Color(hex: 0x1A1E26)
    static let bgPanel       = Color(hex: 0x151820)
    static let bgPanelHeader = Color(hex: 0x1C202B)
    static let bgCard        = Color(hex: 0x1F2430)
    static let bgJackBay     = Color(hex: 0x101319)
    static let bgOled        = Color(hex: 0x070B10)

    static let borderHairline = Color(hex: 0x2B3242)
    static let borderRail     = Color(hex: 0x394256)

    static let textPrimary   = Color(hex: 0xF4F4F6)
    static let textSecondary = Color(hex: 0xA1A8B8)
    static let textMuted     = Color(hex: 0x6B7280)

    static let turquoise = Color(hex: 0x4FD1C5)
    static let amber     = Color(hex: 0xF2A63B)
    static let rose      = Color(hex: 0xFB7185)
    static let violet    = Color(hex: 0xA78BFA)
    static let sky       = Color(hex: 0x38BDF8)
    static let emerald   = Color(hex: 0x34D399)
    static let redAlert  = Color(hex: 0xEF4444)

    static let cablePalette: [Color] = [
        Color(hex: 0x4FD1C5), // Turquoise
        Color(hex: 0xF2A63B), // Analog Amber
        Color(hex: 0xFB7185), // Eurorack Rose
        Color(hex: 0xA78BFA), // Violet CV
        Color(hex: 0x38BDF8), // Electric Sky
        Color(hex: 0x34D399), // Mint Gate
        Color(hex: 0xFBBF24), // Gold Braided
        Color(hex: 0xF472B6)  // Neon Magenta
    ]

    static func cableColor(at index: Int) -> Color {
        let count = cablePalette.count
        return cablePalette[((index % count) + count) % count]
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
