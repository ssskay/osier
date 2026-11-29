import SwiftUI
import AppKit

/// Design tokens for the Settings window.
///
/// These are now **aliases onto `Osier`** — the brand palette is the single source of colour
/// for the app, and this enum exists so the many `STheme.…` call sites keep working. Add new
/// colours to `Osier`, not here.
///
/// The one substantive change from the previous "Atelier" direction: the accent was copper
/// `#E8734A`, used decoratively on toggles, focus rings and section marks. That sits a hair
/// away from the brand's rust, and rust has exactly one job now — *recording*. A rust-adjacent
/// tint scattered through Settings would drain that signal of meaning, so the accent is willow
/// leaf green and rust appears nowhere in this window.
enum STheme {
    /// Willow leaf — the app accent. Green, so that rust stays reserved.
    static var accent: Color { Osier.mark }
    static var accentSoft: Color { Osier.markWash }
    /// Control tint (switches, prominent buttons). Equals `accent` in Willow.
    static var accentFill: Color { Osier.accentFill }

    static var windowBg:  Color { Osier.surface }
    static var sidebarBg: Color { Osier.sidebarBackground }
    static var border:    Color { Osier.hairlineSoft }
    static var cardBg:    Color { Osier.surfaceRaised }
    static var inputBg:   Color { Osier.surfaceSunken }
    static var controlBg: Color { Osier.surfaceRaised }
    static var controlBorder: Color { Osier.hairline }

    static var text:      Color { Osier.ink }
    static var textBright: Color { Osier.inkBright }
    static var hint:      Color { Osier.inkFaint }
    static var sectionTitle: Color { Osier.sectionTitle }
    static var sidebarItem: Color { Osier.sidebarInk }

    static var warn:      Color { Osier.caution }
    static var warnBg:    Color { Osier.cautionWash }
    static var warnBorder: Color { Osier.cautionBorder }
    static var ok:        Color { Osier.success }
    static var okBg:      Color { Osier.successWash }
}

// MARK: - Reusable pieces

/// Uppercase section header with a trailing hairline, per the design.
struct SSectionHeader: View {
    let title: LocalizedStringKey
    init(_ title: LocalizedStringKey) { self.title = title }
    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .tracking(0.8)
                .textCase(.uppercase)
                .foregroundColor(STheme.sectionTitle)
            Rectangle().fill(Osier.sectionRule).frame(height: 1)
        }
    }
}

/// One settings row: title (+ optional hint under it) on the left, control on the right.
struct SRow<Trailing: View>: View {
    let title: LocalizedStringKey
    var hint: LocalizedStringKey? = nil
    var hintColor: Color = STheme.hint
    var indented = false
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(STheme.text)
                if let hint {
                    Text(hint)
                        .font(.system(size: 11))
                        .foregroundColor(hintColor)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            trailing()
        }
        .padding(.leading, indented ? 16 : 0)
        .frame(minHeight: 26)
    }
}

/// Small bordered ALL-CAPS tag ("PARAKEET ONLY", "ADVANCED", …).
struct STag: View {
    let label: LocalizedStringKey
    init(_ label: LocalizedStringKey) { self.label = label }
    var body: some View {
        Text(label)
            .font(.system(size: 9.5, weight: .bold))
            .tracking(0.5)
            .textCase(.uppercase)
            .foregroundColor(STheme.hint)
            .padding(.horizontal, 6).padding(.vertical, 1.5)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(STheme.controlBorder, lineWidth: 1))
    }
}

/// Amber callout for permission warnings and destructive notices.
struct SWarnBox<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content() }
            .font(.system(size: 11.5))
            .foregroundColor(STheme.warn)
            .padding(.horizontal, 12).padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 9).fill(STheme.warnBg))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(STheme.warnBorder, lineWidth: 1))
    }
}

/// Copper-tinted switch, sized like the design's compact toggles.
struct SToggle: View {
    @Binding var isOn: Bool
    var disabled = false
    var body: some View {
        Toggle("", isOn: $isOn)
            .toggleStyle(SwitchToggleStyle(tint: STheme.accentFill))
            .labelsHidden()
            .controlSize(.small)
            .disabled(disabled)
            .opacity(disabled ? 0.45 : 1)
    }
}

/// A settings pane: consistent title header + scrollable sectioned body.
struct SPane<Content: View>: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Osier.headerInk)
                Spacer()
                if let subtitle {
                    Text(subtitle).font(.system(size: 11)).foregroundColor(Osier.headerInkSoft)
                }
            }
            .padding(.horizontal, 24).padding(.top, 16).padding(.bottom, Osier.headerBandBottomPadding)
            .background(Osier.headerBand)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) { content() }
                    .padding(.horizontal, 24).padding(.vertical, 14)
            }
        }
        .background(STheme.windowBg)
    }
}

/// A titled group of rows with the hairline header.
struct SSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SSectionHeader(title)
            content()
        }
    }
}

// MARK: - Window chrome

/// Paints the Settings window's title bar in the skin's block colour when the skin has one
/// (Cardinal & Gold: the title bar joins the cardinal sidebar and pane header), and puts the
/// window back exactly as it was when the skin doesn't (Willow never touches the window).
struct SkinWindowChrome: NSViewRepresentable {
    /// Only here so a skin change re-runs `updateNSView`.
    let skinID: String

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        DispatchQueue.main.async { [weak view] in
            guard let window = view?.window else { return }
            SkinWindowChrome.apply(to: window)
        }
    }

    private struct Saved {
        let transparent: Bool
        let titleVisibility: NSWindow.TitleVisibility
        let background: NSColor
    }

    @MainActor private static var saved: [ObjectIdentifier: Saved] = [:]

    @MainActor static func apply(to window: NSWindow) {
        let key = ObjectIdentifier(window)
        if let color = Osier.chromeBackgroundNS {
            if saved[key] == nil {
                saved[key] = Saved(transparent: window.titlebarAppearsTransparent,
                                   titleVisibility: window.titleVisibility,
                                   background: window.backgroundColor)
            }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.backgroundColor = color
            OsierSkin.log.info("settings title bar painted for skin \(OsierSkin.current.rawValue, privacy: .public)")
        } else if let s = saved.removeValue(forKey: key) {
            window.titlebarAppearsTransparent = s.transparent
            window.titleVisibility = s.titleVisibility
            window.backgroundColor = s.background
            OsierSkin.log.info("settings title bar restored to system default")
        }
    }
}
