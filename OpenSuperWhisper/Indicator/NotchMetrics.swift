import AppKit

/// Notch geometry for the menu-bar indicator. On Macs with a notch it reports the physical
/// notch size (so the pill aligns with it); on Macs without one it reports a simulated size so
/// the same "notch" pill can be drawn. Mirrors the approach used by MewNotch / boring.notch.
enum NotchMetrics {
    static func hasNotch(_ screen: NSScreen) -> Bool {
        screen.safeAreaInsets.top > 0
    }

    /// Below this, the "notch" is the small camera cutout of newer Macs (M5 MacBook Pro on
    /// macOS 27 reports 59pt; the classic notch is ~185pt).
    static let smallNotchThreshold: CGFloat = 120

    /// On small-cutout Macs, macOS draws its own black mic-in-use capsule around the camera
    /// whenever a mic is live (~142pt wide, measured from a 2x screenshot, Dec 2026) — i.e.
    /// during every Osier recording. A pill sized to the 59pt cutout hides behind it and only
    /// the lock tab pokes out below. Widen the pill past the capsule so the two black shapes
    /// read as one, with Osier's content in the chin underneath. (#notch-small-cutout)
    static let systemMicCapsuleWidth: CGFloat = 156

    private static var loggedSmallNotch = false

    /// Width/height of the physical notch, or a simulated size on Macs without one.
    static func notchSize(_ screen: NSScreen) -> CGSize {
        let menuBarHeight = max(screen.frame.maxY - screen.visibleFrame.maxY, 24)

        if hasNotch(screen),
           let left = screen.auxiliaryTopLeftArea?.width,
           let right = screen.auxiliaryTopRightArea?.width {
            let physical = screen.frame.width - left - right
            if physical < smallNotchThreshold {
                if !loggedSmallNotch {
                    loggedSmallNotch = true
                    Diag.mark("NotchMetrics: small camera cutout (\(Int(physical))pt), widening pill to \(Int(systemMicCapsuleWidth))pt to clear the system mic capsule")
                }
                return CGSize(width: max(physical, systemMicCapsuleWidth), height: screen.safeAreaInsets.top)
            }
            return CGSize(width: physical, height: screen.safeAreaInsets.top)
        }

        // No physical notch: a sensible faux-notch pill the height of the menu bar.
        return CGSize(width: 190, height: menuBarHeight)
    }

    static var mainScreenNotchSize: CGSize {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return .zero }
        return notchSize(screen)
    }
}
