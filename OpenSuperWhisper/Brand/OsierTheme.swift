import AppKit
import SwiftUI
import os

/// Osier's brand palette — the single source of colour for the whole app.
///
/// An osier is the willow used for basket weaving, so the default ramp ("Willow") is willow
/// greens over wicker creams. Two rules make the identity work, and both are load-bearing:
///
/// 1. **One colour is reserved for the recording state.** It appears when the app is capturing
///    audio and nowhere else — never as an accent, a highlight or a warning. That's what makes a
///    flash of it in the corner of the screen mean something. In Willow it is rust; each skin
///    picks its own (see `OsierSkin`), and the rule holds per skin.
/// 2. **Every colour in the app comes from here.** `STheme` (the Settings tokens) aliases
///    these, so there is one ramp, not two.
///
/// Dark mode is derived, not invented: greens lighten one step so they hold up against a
/// dark ground, and the cream surfaces become a deep *warm* gray — never pure black, which
/// would read as a generic dark theme rather than as unlit wicker. The one deliberate
/// exception is the notch pill, which stays pure black so it reads as a continuation of the
/// physical bezel; it does not draw from these tokens at all.
///
/// ## Skins
///
/// Every token below is a computed property that picks the current skin's colour, and each
/// skin's colour is itself appearance-reactive (light/dark). Views that host Osier UI read
/// `OsierSkin.defaultsKey` through `@AppStorage` and re-identify their content on change, so a
/// skin switch repaints open windows without a relaunch.
enum Osier {

    // MARK: - Raw ramp

    /// The darkest step. Body text on light, surfaces on dark. (Willow: bark.)
    static var bark: Color { pick(Willow.bark, Cardinal.bark) }
    /// The primary brand colour and the app's accent. (Willow: mature leaf.)
    static var leaf: Color { pick(Willow.leaf, Cardinal.leaf) }
    /// The bright accent step, for a dark ground — including the always-black notch pill.
    static var newGrowth: Color { pick(Willow.newGrowth, Cardinal.newGrowth) }
    /// The primary surface.
    static var cream: Color { pick(Willow.cream, Cardinal.cream) }
    /// The secondary surface, one step warmer than cream.
    static var wicker: Color { pick(Willow.wicker, Cardinal.wicker) }
    /// The hairline and border tone.
    static var straw: Color { pick(Willow.straw, Cardinal.straw) }
    /// Willow's rust. Prefer `recording`, which follows the skin.
    static var rust: Color { Willow.rust }

    // MARK: - Semantic tokens
    //
    // What the rest of the app actually calls. Prefer these over the raw ramp: they say
    // what a colour is *for*, so a later tuning pass changes one line rather than forty.

    /// Window and panel backgrounds.
    static var surface: Color { cream }
    /// Cards, list rows and anything sitting on top of `surface`.
    static var surfaceRaised: Color { pick(Willow.surfaceRaised, Cardinal.surfaceRaised) }
    /// Inset wells — text fields, search bars, code blocks.
    static var surfaceSunken: Color { pick(Willow.surfaceSunken, Cardinal.surfaceSunken) }
    /// 1px borders and dividers.
    static var hairline: Color { straw }
    /// A softer hairline for dividers inside a card, where a full border is too loud.
    static var hairlineSoft: Color { pick(Willow.hairlineSoft, Cardinal.hairlineSoft) }

    /// Emphasised text — headings and pane titles. The strongest step.
    static var inkBright: Color { pick(Willow.inkBright, Cardinal.inkBright) }
    /// Primary text.
    static var ink: Color { pick(Willow.ink, Cardinal.ink) }
    /// Secondary text — labels, captions, metadata.
    static var inkSoft: Color { pick(Willow.inkSoft, Cardinal.inkSoft) }
    /// Tertiary text — hints and placeholders. The quietest readable step.
    static var inkFaint: Color { pick(Willow.inkFaint, Cardinal.inkFaint) }

    /// The mark's woven ring, and the app accent. Never the recording colour.
    static var mark: Color { pick(Willow.mark, Cardinal.mark) }
    /// Selection fills and accent washes behind the accent colour.
    static var markWash: Color { pick(Willow.markWash, Cardinal.markWash) }

    /// **Recording only.** The live waveform strand, the capture indicator, nothing else.
    static var recording: Color { pick(Willow.recording, Cardinal.recording) }
    /// Wash behind the recording state (the collapsed tab's glow, the confirm bar's track).
    static var recordingWash: Color { pick(Willow.recordingWash, Cardinal.recordingWash) }

    /// Cautions and confirmations.
    static var caution: Color { pick(Willow.caution, Cardinal.caution) }
    static var cautionWash: Color { pick(Willow.cautionWash, Cardinal.cautionWash) }
    static var cautionBorder: Color { pick(Willow.cautionBorder, Cardinal.cautionBorder) }

    /// Errors.
    static var error: Color { pick(Willow.error, Cardinal.error) }
    static var errorWash: Color { pick(Willow.errorWash, Cardinal.errorWash) }

    /// Search-match highlight, and the text sitting on it.
    ///
    /// Fixed rather than appearance-reactive, unlike everything else here: the two have to stay
    /// legible *as a pair*, and a highlight that flips with the system appearance while the text
    /// on it flips independently can land dark-on-dark.
    static var highlight: Color { pick(Willow.highlight, Cardinal.highlight) }
    static var onHighlight: Color { pick(Willow.onHighlight, Cardinal.onHighlight) }

    /// Success.
    static var success: Color { pick(Willow.success, Cardinal.success) }
    static var successWash: Color { pick(Willow.successWash, Cardinal.successWash) }

    // MARK: - Text on the notch pill
    //
    // The notch pill keeps its pure-black surface (it must read as the physical bezel
    // continuing downward), so its text can't use `ink` — that flips to the dark step on light
    // appearance and would vanish. These are fixed, appearance-independent values.

    /// Primary text on the always-black notch pill.
    static var onNotch: Color { pick(Willow.onNotch, Cardinal.onNotch) }
    /// Secondary text on the notch pill — confirmed caption text, queue counts.
    static var onNotchSoft: Color { pick(Willow.onNotchSoft, Cardinal.onNotchSoft) }
    /// Tertiary text on the notch pill — volatile (not-yet-confirmed) caption text.
    static var onNotchFaint: Color { pick(Willow.onNotchFaint, Cardinal.onNotchFaint) }

    // MARK: - Layout tokens
    //
    // Where a skin is more than a palette: which regions carry a solid colour block, and what
    // sits on top of them. Willow's values reproduce its original look exactly (the sidebar is the
    // sunken cream, the pane header is the plain surface, buttons are cream wells); Cardinal &
    // Gold turns the same regions into solid cardinal blocks with gold on top.

    /// Control tint — switches, prominent buttons, pickers. Separate from `mark` because on a
    /// dark ground the readable accent *text* (gold) and the control *fill* (cardinal) differ.
    static var accentFill: Color { pick(Willow.accentFill, Cardinal.accentFill) }

    /// Settings section headers ("APPEARANCE", …) and the rule that trails them.
    static var sectionTitle: Color { pick(Willow.sectionTitle, Cardinal.sectionTitle) }
    static var sectionRule: Color { pick(Willow.sectionRule, Cardinal.sectionRule) }

    /// The Settings sidebar block and everything drawn on it.
    static var sidebarBackground: Color { pick(Willow.sidebarBackground, Cardinal.sidebarBackground) }
    /// Unselected row titles.
    static var sidebarInk: Color { pick(Willow.sidebarInk, Cardinal.sidebarInk) }
    /// Unselected row icons.
    static var sidebarIcon: Color { pick(Willow.sidebarIcon, Cardinal.sidebarIcon) }
    /// The selected row's pill.
    static var sidebarSelection: Color { pick(Willow.sidebarSelection, Cardinal.sidebarSelection) }
    /// Title and icon of the selected row (sits on `sidebarSelection`).
    static var sidebarSelectedInk: Color { pick(Willow.sidebarSelectedInk, Cardinal.sidebarSelectedInk) }
    /// The "update available" dot on an unselected row.
    static var sidebarBadge: Color { pick(Willow.sidebarBadge, Cardinal.sidebarBadge) }
    /// Divider above the sidebar footer.
    static var sidebarHairline: Color { pick(Willow.sidebarHairline, Cardinal.sidebarHairline) }
    /// Version number and star link in the sidebar footer.
    static var sidebarFooterInk: Color { pick(Willow.sidebarFooterInk, Cardinal.sidebarFooterInk) }

    /// Header band: the Settings pane title strip and the main window's search strip.
    static var headerBand: Color { pick(Willow.headerBand, Cardinal.headerBand) }
    /// Pane title on `headerBand`.
    static var headerInk: Color { pick(Willow.headerInk, Cardinal.headerInk) }
    /// Pane subtitle on `headerBand`.
    static var headerInkSoft: Color { pick(Willow.headerInkSoft, Cardinal.headerInkSoft) }
    /// Extra space under the Settings pane title, so a coloured band has room to read as a band.
    static var headerBandBottomPadding: CGFloat { pick(4, 14) }
    /// Extra space under the main window's search field, for the same reason (Willow: none).
    static var mainBandBottomPadding: CGFloat { pick(0, 14) }

    /// The main window's square icon buttons (microphone, delete all, settings).
    static var buttonFill: Color { pick(Willow.buttonFill, Cardinal.buttonFill) }
    static var buttonInk: Color { pick(Willow.buttonInk, Cardinal.buttonInk) }
    static var buttonBorder: Color { pick(Willow.buttonBorder, Cardinal.buttonBorder) }

    /// The main record button while idle. Never the recording colour.
    static var recordIdle: Color { pick(Willow.recordIdle, Cardinal.recordIdle) }

    /// Settings window title-bar colour, or nil to leave the system title bar alone (Willow).
    /// AppKit-typed because it goes straight onto `NSWindow.backgroundColor`.
    static var chromeBackgroundNS: NSColor? {
        switch OsierSkin.current {
        case .willow: return nil
        case .cardinal: return Cardinal.chromeNS
        }
    }

    // MARK: - Construction

    private static func pick<T>(_ willow: T, _ cardinal: T) -> T {
        switch OsierSkin.current {
        case .willow: return willow
        case .cardinal: return cardinal
        }
    }

    fileprivate static func srgb(_ v: UInt32, _ alpha: CGFloat = 1) -> NSColor {
        NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255,
                green: CGFloat((v >> 8) & 0xFF) / 255,
                blue: CGFloat(v & 0xFF) / 255,
                alpha: alpha)
    }

    /// A fixed (appearance-independent) colour.
    fileprivate static func fixed(_ v: UInt32) -> Color {
        Color(nsColor: srgb(v))
    }

    /// An appearance-reactive colour. Resolved per-draw by AppKit rather than captured at
    /// launch, so a live Appearance switch repaints without relaunching the app.
    fileprivate static func dyn(light: UInt32, dark: UInt32, alpha: CGFloat = 1) -> Color {
        Color(nsColor: dynNS(light: light, dark: dark, alpha: alpha))
    }

    /// AppKit form of `dyn`, for the few places that need an `NSColor` (window chrome).
    fileprivate static func dynNS(light: UInt32, dark: UInt32, alpha: CGFloat = 1) -> NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? srgb(dark, alpha)
                : srgb(light, alpha)
        }
    }
}

// MARK: - Skins

/// The app's colour skins. Persisted in UserDefaults under `defaultsKey`; read with
/// `@AppStorage(OsierSkin.defaultsKey)` in any view that should repaint on a switch.
enum OsierSkin: String, CaseIterable, Identifiable {
    /// The default: willow greens over wicker creams, rust for recording.
    case willow
    /// USC cardinal and gold as solid blocks together; electric blue is reserved for recording.
    case cardinal

    static let defaultsKey = "osierSkin"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .willow: return "Willow"
        case .cardinal: return "Cardinal & Gold"
        }
    }

    /// The skin in effect right now. Read on every token access, so it is always current.
    static var current: OsierSkin {
        UserDefaults.standard.string(forKey: defaultsKey).flatMap(OsierSkin.init(rawValue:)) ?? .willow
    }

    static let log = Logger(subsystem: "fr.my-monkey.opensuperwhisper", category: "skin")

    /// Called by the Settings picker after the stored value changes.
    static func didChange(from old: String, to new: String) {
        let resolved = OsierSkin(rawValue: new) ?? .willow
        applySystemAccent()
        log.notice("skin changed: \(old, privacy: .public) -> \(new, privacy: .public) (now drawing \(resolved.displayName, privacy: .public))")
    }

    /// macOS draws its own controls (pop-up buttons, segmented controls, sliders, focus rings) in
    /// the app's accent colour, which the asset catalog fixes at Willow green and which can't be
    /// swapped at runtime. A skin with no green in it registers the system red accent instead, in
    /// the volatile registration domain: nothing is written to disk, and a system accent the user
    /// chose in System Settings (stored in the global domain) still wins. Willow leaves it alone.
    static func applySystemAccent() {
        let key = "AppleAccentColor"
        let defaults = UserDefaults.standard
        var registered = defaults.volatileDomain(forName: UserDefaults.registrationDomain)
        switch current {
        case .willow:
            guard registered[key] != nil else { return }
            registered.removeValue(forKey: key)
        case .cardinal:
            guard (registered[key] as? Int) != 0 else { return }
            registered[key] = 0  // system red
        }
        defaults.setVolatileDomain(registered, forName: UserDefaults.registrationDomain)
        let accent = registered[key] == nil ? "app default" : "system red"
        log.notice("native control accent for skin \(current.rawValue, privacy: .public): \(accent, privacy: .public)")
    }
}

/// Willow — the default skin. Values unchanged from the original single palette.
private enum Willow {
    static let bark = Osier.dyn(light: 0x173404, dark: 0x0E2003)
    static let leaf = Osier.dyn(light: 0x3B6D11, dark: 0x4F8A1E)
    static let newGrowth = Osier.dyn(light: 0x97C459, dark: 0xA8D06B)
    static let cream = Osier.dyn(light: 0xF1EFE8, dark: 0x211E19)
    static let wicker = Osier.dyn(light: 0xE6DDC6, dark: 0x2B2721)
    static let straw = Osier.dyn(light: 0xC8B795, dark: 0x3D372E)
    /// Rust. Recording only.
    static let rust = Osier.dyn(light: 0xD85A30, dark: 0xE06B41)

    static let surfaceRaised = Osier.dyn(light: 0xFBFAF6, dark: 0x2B2721)
    static let surfaceSunken = Osier.dyn(light: 0xE6DDC6, dark: 0x1A1714)
    static let hairlineSoft = Osier.dyn(light: 0xDED3B8, dark: 0x332E26)

    static let inkBright = Osier.dyn(light: 0x0E2003, dark: 0xFFFDF7)
    static let ink = Osier.dyn(light: 0x173404, dark: 0xF1EFE8)
    static let inkSoft = Osier.dyn(light: 0x4A5D3A, dark: 0xB8AF9C)
    static let inkFaint = Osier.dyn(light: 0x7C8A6E, dark: 0x8A8072)

    static let mark = Osier.dyn(light: 0x3B6D11, dark: 0xA8D06B)
    static let markWash = Osier.dyn(light: 0x3B6D11, dark: 0xA8D06B, alpha: 0.14)

    static let recording = rust
    static let recordingWash = Osier.dyn(light: 0xD85A30, dark: 0xE06B41, alpha: 0.16)

    /// Straw-gold rather than a system amber, so a warning stays inside the palette.
    static let caution = Osier.dyn(light: 0xA8862E, dark: 0xD4B15A)
    static let cautionWash = Osier.dyn(light: 0xA8862E, dark: 0xD4B15A, alpha: 0.14)
    static let cautionBorder = Osier.dyn(light: 0xA8862E, dark: 0xD4B15A, alpha: 0.42)

    /// A deep bark-tinged umber that reads as serious without shouting.
    static let error = Osier.dyn(light: 0x8C3A1E, dark: 0xD98668)
    static let errorWash = Osier.dyn(light: 0x8C3A1E, dark: 0xD98668, alpha: 0.14)

    static let highlight = Osier.fixed(0xE8C766)
    static let onHighlight = Osier.fixed(0x1F1B12)

    static let success = Osier.dyn(light: 0x3B6D11, dark: 0x8FC44F)
    static let successWash = Osier.dyn(light: 0x3B6D11, dark: 0x8FC44F, alpha: 0.14)

    static let onNotch = Osier.fixed(0xF1EFE8)
    static let onNotchSoft = Osier.fixed(0xC8B795)
    static let onNotchFaint = Osier.fixed(0x8A8072)

    // Layout tokens — each one is exactly what that region drew before skins had layout tokens.
    static let accentFill = mark
    static let sectionTitle = inkFaint
    static let sectionRule = hairlineSoft
    static let sidebarBackground = surfaceSunken
    static let sidebarInk = inkSoft
    static let sidebarIcon = inkFaint
    static let sidebarSelection = markWash
    static let sidebarSelectedInk = mark
    static let sidebarBadge = mark
    static let sidebarHairline = hairlineSoft
    static let sidebarFooterInk = inkFaint.opacity(0.8)
    static let headerBand = cream
    static let headerInk = inkBright
    static let headerInkSoft = inkFaint
    static let buttonFill = surfaceSunken
    static let buttonInk = inkSoft
    static let buttonBorder = straw
    static let recordIdle = mark
}

/// Cardinal & Gold — USC cardinal (#990000) and gold (#FFCC00), both as large blocks.
///
/// Light: solid cardinal sidebar, pane header and main-window search strip, with gold type and a
/// gold selected-row pill on them; the content is true USC gold #FFCC00 (rows and cards a lighter
/// gold) with cardinal section headers, toggles, hairlines and buttons. Dark: the same cardinal
/// blocks in a deeper cardinal (#6B0D14), near-black-brown content, gold for accent text and
/// section headers, bright cardinal (#D42A35) for controls.
///
/// **Recording is electric blue** — the one hue in the skin that is neither cardinal nor gold, so
/// a flash of it still means "capturing audio": #1638D8 on light (5.4:1 on the gold surface) and
/// #4D9DFF on dark and on the always-black notch pill (7.6:1 on black, 6.7:1 on the dark surface,
/// 3.2:1 on cardinal). Blue appears nowhere else in this skin. Cautions are burnt orange, errors
/// plum, success a dark green, the search highlight pale rose.
///
/// Contrast (WCAG): ink on gold 12.1:1; cardinal on gold 5.9:1; gold on cardinal 5.9:1 (light)
/// and 8.2:1 (dark band); hints 6.9:1 on gold; dark-mode gold text 11.0:1 on raised. Every text
/// pair clears 4.5:1 and almost all clear 5:1.
private enum Cardinal {
    static let bark = Osier.dyn(light: 0x2B0A0A, dark: 0x120B05)
    static let leaf = Osier.dyn(light: 0x990000, dark: 0xD42A35)
    /// Gold for a dark ground and the black notch pill (13.9:1 on black): the mark's ring.
    static let newGrowth = Osier.fixed(0xFFCC00)
    static let cream = Osier.dyn(light: 0xFFCC00, dark: 0x1C1209)
    static let wicker = Osier.dyn(light: 0xF5C000, dark: 0x2A1B0E)
    static let straw = Osier.dyn(light: 0x990000, dark: 0xA3262E)
    /// Recording only. Electric blue: deep on light gold, bright on dark and on the pill.
    static let blue = Osier.dyn(light: 0x1638D8, dark: 0x4D9DFF)
    static let surfaceRaised = Osier.dyn(light: 0xFFE27A, dark: 0x2A1B0E)
    static let surfaceSunken = Osier.dyn(light: 0xF5C000, dark: 0x120B05)
    static let hairlineSoft = Osier.dyn(light: 0xB8322A, dark: 0x4A2616)
    static let inkBright = Osier.dyn(light: 0x1F0505, dark: 0xFFFBF0)
    static let ink = Osier.dyn(light: 0x2B0A0A, dark: 0xFFF3DA)
    static let inkSoft = Osier.dyn(light: 0x5C1A10, dark: 0xF5D88A)
    static let inkFaint = Osier.dyn(light: 0x6E2A16, dark: 0xDDBB6A)
    /// Accent for text and strokes on the content: cardinal on gold, gold on dark.
    static let mark = Osier.dyn(light: 0x990000, dark: 0xFFCC00)
    static let markWash = Osier.dyn(light: 0x990000, dark: 0xFFCC00, alpha: 0.14)
    static let recording = blue
    static let recordingWash = Osier.dyn(light: 0x1638D8, dark: 0x4D9DFF, alpha: 0.20)
    static let caution = Osier.dyn(light: 0x7A3204, dark: 0xF29A55)
    static let cautionWash = Osier.dyn(light: 0x7A3204, dark: 0xF29A55, alpha: 0.14)
    static let cautionBorder = Osier.dyn(light: 0x7A3204, dark: 0xF29A55, alpha: 0.42)
    static let error = Osier.dyn(light: 0x8E1B55, dark: 0xF08DBA)
    static let errorWash = Osier.dyn(light: 0x8E1B55, dark: 0xF08DBA, alpha: 0.14)
    static let highlight = Osier.fixed(0xF6CFC9)
    static let onHighlight = Osier.fixed(0x2B0A0A)
    static let success = Osier.dyn(light: 0x1F5A20, dark: 0x7FC77F)
    static let successWash = Osier.dyn(light: 0x1F5A20, dark: 0x7FC77F, alpha: 0.14)
    static let onNotch = Osier.fixed(0xFFF8EE)
    static let onNotchSoft = Osier.fixed(0xD9CCC2)
    static let onNotchFaint = Osier.fixed(0x9E8F87)

    // Layout tokens.
    /// The cardinal block colour: sidebar, header bands, Settings title bar.
    static let chromeNS = Osier.dynNS(light: 0x990000, dark: 0x6B0D14)
    static let accentFill = Osier.dyn(light: 0x990000, dark: 0xD42A35)
    static let sectionTitle = Osier.dyn(light: 0x990000, dark: 0xFFCC00)
    static let sectionRule = Osier.dyn(light: 0x990000, dark: 0x8A2A22)
    static let sidebarBackground = Color(nsColor: chromeNS)
    static let sidebarInk = Osier.fixed(0xFFCC00)
    static let sidebarIcon = Osier.fixed(0xFFE08A)
    static let sidebarSelection = Osier.fixed(0xFFCC00)
    static let sidebarSelectedInk = Osier.dyn(light: 0x990000, dark: 0x6B0D14)
    static let sidebarBadge = Osier.fixed(0xFFCC00)
    static let sidebarHairline = Osier.dyn(light: 0xD9A400, dark: 0xA07A10)
    static let sidebarFooterInk = Osier.fixed(0xFFE08A)
    static let headerBand = Color(nsColor: chromeNS)
    static let headerInk = Osier.fixed(0xFFCC00)
    static let headerInkSoft = Osier.fixed(0xFFE08A)
    static let buttonFill = Osier.dyn(light: 0x990000, dark: 0xA3141F)
    static let buttonInk = Osier.fixed(0xFFCC00)
    static let buttonBorder = Osier.dyn(light: 0x6E0000, dark: 0xD42A35)
    static let recordIdle = Osier.dyn(light: 0x990000, dark: 0xD42A35)
}

// MARK: - Type

extension View {
    /// The brand's serif/sans split: **the user's own transcribed words are set in serif**,
    /// every piece of UI chrome stays in SF Pro. That contrast is the signature — it makes a
    /// transcript read as a written thing rather than as interface text. Applied wherever a
    /// transcript appears: the notch caption, history rows, recall results.
    ///
    /// System serif (New York) via `.fontDesign`, so there is no bundled font to ship.
    func transcriptType() -> some View {
        fontDesign(.serif)
    }
}

extension NSFont {
    /// AppKit counterpart of `transcriptType()` — for transcript text in `NSMenuItem`s and
    /// other AppKit surfaces that can't take a SwiftUI modifier.
    static func osierTranscript(size: CGFloat, weight: NSFont.Weight = .regular) -> NSFont {
        let base = NSFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(.serif) else { return base }
        return NSFont(descriptor: descriptor, size: size) ?? base
    }
}
