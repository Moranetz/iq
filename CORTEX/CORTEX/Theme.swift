import SwiftUI

enum P {
    static let field = Color(hex: 0xB1008B), fieldLow = Color(hex: 0xD1008D)
    static let yellow = Color(hex: 0xF6D050), lid = Color(hex: 0xEFC03E), edge = Color(hex: 0xD9981A)
    static let red = Color(hex: 0xC4001D), green = Color(hex: 0x0F7F37)
    static let cream = Color(hex: 0xFFF7E4), ink = Color(hex: 0x2A0A1E)
    static let faded = Color(hex: 0xF3C6E4), under = Color(hex: 0x7A0060)
}

extension Color {
    init(hex: UInt) {
        self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

extension Font {
    /// The lettering on the carton. Rockwell comes with iOS.
    static func slab(_ size: CGFloat) -> Font { .custom("Rockwell-Bold", size: size, relativeTo: .title2) }
}
