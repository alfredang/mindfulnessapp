import SwiftUI

/// Zen palette — soft sage, moss & warm stone. Change the look here, not inline.
enum Theme {
    // Core surfaces
    static let background = Color(red: 0.07, green: 0.12, blue: 0.10)   // deep moss charcoal
    static let header     = Color(red: 0.30, green: 0.42, blue: 0.34)   // muted sage
    static let surface    = Color.white.opacity(0.10)
    static let surfaceStrong = Color.white.opacity(0.17)   // main Start / Stop button
    static let card       = Color.white.opacity(0.06)

    // Text
    static let ink        = Color.white
    static let mutedInk   = Color.white.opacity(0.70)

    // Controls & accents
    static let control    = Color.white
    static let accent     = Color(red: 0.66, green: 0.78, blue: 0.55)   // soft sage-green accent (links, tab tint)
    static let progress   = Color(red: 0.80, green: 0.84, blue: 0.66)   // warm sand-green
    static let progressTrack = Color.white.opacity(0.14)

    // Animated zen backdrop
    static let auraTop    = Color(red: 0.12, green: 0.20, blue: 0.16)
    static let auraBottom = Color(red: 0.05, green: 0.09, blue: 0.08)
    static let glow       = Color(red: 0.55, green: 0.72, blue: 0.50)   // breathing-orb glow

    // Background-animation palettes (see Backdrops.swift)
    static let orbTop        = Color(red: 0.09, green: 0.16, blue: 0.17)
    static let orbBottom     = Color(red: 0.03, green: 0.07, blue: 0.08)
    static let orbCore       = Color(red: 0.86, green: 0.93, blue: 0.80)
    static let pondTop       = Color(red: 0.05, green: 0.13, blue: 0.16)
    static let pondBottom    = Color(red: 0.02, green: 0.06, blue: 0.08)
    static let ripple        = Color(red: 0.72, green: 0.88, blue: 0.86)
    static let nightTop      = Color(red: 0.02, green: 0.03, blue: 0.09)
    static let nightBottom   = Color(red: 0.08, green: 0.09, blue: 0.20)
    static let horizon       = Color(red: 0.36, green: 0.30, blue: 0.52)
    static let star          = Color(red: 0.96, green: 0.95, blue: 0.88)
    static let duskTop       = Color(red: 0.10, green: 0.13, blue: 0.24)
    static let duskBottom    = Color(red: 0.05, green: 0.15, blue: 0.20)
    static let moonGlow      = Color(red: 0.98, green: 0.88, blue: 0.72)
    static let waves: [Color] = [                                    // back -> front
        Color(red: 0.20, green: 0.33, blue: 0.42), Color(red: 0.14, green: 0.29, blue: 0.36),
        Color(red: 0.09, green: 0.24, blue: 0.30), Color(red: 0.06, green: 0.18, blue: 0.23),
        Color(red: 0.03, green: 0.12, blue: 0.16),
    ]
    static let forestTop     = Color(red: 0.04, green: 0.09, blue: 0.07)
    static let forestBottom  = Color(red: 0.01, green: 0.03, blue: 0.03)
    static let firefly       = Color(red: 0.88, green: 0.96, blue: 0.55)
}
