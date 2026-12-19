// Copyright (c) 2026 LFA Custom
// Custom Lexus LFA Sliding-Bezel Cluster Theme for NinebotDash — 极核 AE5i (1024x480) 专属 (72V 20S / 65A / 15A Regen)

import Foundation

// @ninebot-theme
// id: lfa_cluster
// name: LFA 机械滑环
// shortTag: LFA 72V
// subtitle: 雷克萨斯 LFA 机械滑环 · 72V 65A 五阶功率色域 · 导航滑环右移 · AE5i 专属
// description: 极核 AE5i (1024×480) 专属版。致敬 Lexus LFA 机械滑环仪表，专为 72V 20串 + 65A 控制器与 15A 动能回收深度调校：超大环心车速、拉丝钛铝金属滑环、-1.5~7.2kW 进度刻度（功率区间递减）5+1阶细腻渐变光弧与外圈峰值记忆标、实时母线电流推算、起步 LFA 觉醒展开、高德导航滑环右移及防遮挡专属氮气爆发特效。已修复指针与功率数字不一致（改读宿主平滑通道）、km/h 遮挡与 TRIP 偏暗；环心速度数字居中于 POWER 标签与 km/h 之间并放大至内环宽度极限。
// author: LFA Custom
// appearance: dark
// brands: all
// screens: all
// tags: mechanical, racing, navigation
// entry: drawLfaClusterTheme
// nitroEntry: drawLfaClusterNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: false
// customWallpaper: true

// MARK: - Palette & Constants

private let lfaDegToRad: Double = 0.017453292519943295
private let lfaZeroDeg: Double = 180.0
private let lfaRegenMinDeg: Double = 135.0
private let lfaMaxMainDeg: Double = 375.0
private let lfaMaxOutDeg: Double = 405.0
private let lfaRegenMinKW: Double = -1.5
private let lfaMaxMainKW: Double = 6.0
private let lfaMaxOutKW: Double = 7.2

private let lfaPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(7.0, 9.0, 13.0),
    surfaceFill: rgba(15.0, 19.0, 27.0),
    surfaceStroke: rgba(148.0, 184.0, 218.0, 0.30),
    trackFill: rgba(34.0, 42.0, 56.0),
    textPrimary: rgba(246.0, 249.0, 255.0),
    textSecondary: rgba(186.0, 198.0, 216.0),
    textMuted: rgba(118.0, 132.0, 152.0),
    accentPrimary: rgba(110.0, 196.0, 255.0),
    accentSecondary: rgba(255.0, 168.0, 38.0),
    accentWarn: rgba(255.0, 138.0, 28.0),
    accentDanger: rgba(255.0, 46.0, 59.0),
    accentRegen: rgba(36.0, 226.0, 146.0)
)

// MARK: - 5+1 Tier Color Engine (Tuned for 72V 20S + 65A + 15A Regen)
// Regen: -1.5 ~ 0 kW       -> Emerald Green
// Tier 1: 0.0 ~ 1.0 kW     -> Ice Titanium Blue (Eco Cruise)
// Tier 2: 1.0 ~ 2.2 kW     -> Aurora Cyan (Swift Cruise)
// Tier 3: 2.2 ~ 3.4 kW     -> Luminous Amber Gold (Sport Pull)
// Tier 4: 3.4 ~ 4.4 kW     -> Blazing Race Orange (High Load)
// Tier 5: 4.4 ~ 7.2 kW     -> Crimson Redline (incl. compressed overflow zone past 6.0 kW)

private func lfaPowerColor(_ watts: Double) -> DashColor {
    if watts < -40.0 {
        let rt = dClamp((-watts) / 1500.0, 0.0, 1.0)
        return mixColor(rgba(28.0, 212.0, 136.0), rgba(56.0, 248.0, 174.0), rt)
    }
    let kw = dMax(0.0, watts / 1000.0)
    if kw <= 1.0 {
        let t = dClamp(kw / 1.0, 0.0, 1.0)
        return mixColor(rgba(164.0, 216.0, 255.0), rgba(56.0, 189.0, 248.0), t)
    }
    if kw <= 2.2 {
        let t = dClamp((kw - 1.0) / 1.2, 0.0, 1.0)
        return mixColor(rgba(56.0, 189.0, 248.0), rgba(0.0, 226.0, 206.0), t)
    }
    if kw <= 3.4 {
        let t = dClamp((kw - 2.2) / 1.2, 0.0, 1.0)
        return mixColor(rgba(255.0, 212.0, 62.0), rgba(255.0, 168.0, 26.0), t)
    }
    if kw <= 4.4 {
        let t = dClamp((kw - 3.4) / 1.0, 0.0, 1.0)
        return mixColor(rgba(255.0, 146.0, 24.0), rgba(255.0, 82.0, 28.0), t)
    }
    let t = dClamp((kw - 4.4) / 2.8, 0.0, 1.0)
    return mixColor(rgba(255.0, 52.0, 56.0), rgba(255.0, 24.0, 66.0), t)
}

private func lfaGForceColor(_ gVal: Double) -> DashColor {
    if gVal < -0.04 {
        let rt = dClamp((-gVal) / 1.0, 0.0, 1.0)
        return mixColor(rgba(32.0, 210.0, 142.0), rgba(56.0, 246.0, 176.0), rt)
    }
    let gt = dClamp(gVal / 1.0, 0.0, 1.0)
    if gt <= 0.30 {
        return mixColor(rgba(164.0, 216.0, 255.0), rgba(44.0, 204.0, 244.0), gt / 0.30)
    }
    if gt <= 0.62 {
        return mixColor(rgba(255.0, 206.0, 56.0), rgba(255.0, 134.0, 26.0), (gt - 0.30) / 0.32)
    }
    return mixColor(rgba(255.0, 82.0, 32.0), rgba(255.0, 34.0, 56.0), (gt - 0.62) / 0.38)
}

private func lfaWattsToDeg(_ watts: Double) -> Double {
    let kw = dClamp(watts / 1000.0, lfaRegenMinKW, lfaMaxOutKW)
    if kw < 0.0 {
        // Regen side mirrors the power end about the vertical axis (135° vs 405°,
        // leaving a 90° bottom gap = 25% of the circle) and also compresses
        // toward zero: 36°/kW -> 30°/kW -> 24°/kW.
        if kw <= -1.0 {
            return lfaRegenMinDeg + (kw + 1.5) * 36.0
        }
        if kw <= -0.5 {
            return lfaRegenMinDeg + 18.0 + (kw + 1.0) * 30.0
        }
        return lfaRegenMinDeg + 33.0 + (kw + 0.5) * 24.0
    }
    // Progressive output scale over the remaining 225°: each 1 kW band is
    // narrower than the previous (36/35/34/33/30/27 deg per kW), then the
    // 6-7.2 kW overflow zone at 25°/kW.
    if kw <= 1.0 {
        return lfaZeroDeg + kw * 36.0
    }
    if kw <= 2.0 {
        return lfaZeroDeg + 36.0 + (kw - 1.0) * 35.0
    }
    if kw <= 3.0 {
        return lfaZeroDeg + 71.0 + (kw - 2.0) * 34.0
    }
    if kw <= 4.0 {
        return lfaZeroDeg + 105.0 + (kw - 3.0) * 33.0
    }
    if kw <= 5.0 {
        return lfaZeroDeg + 138.0 + (kw - 4.0) * 30.0
    }
    if kw <= 6.0 {
        return lfaZeroDeg + 168.0 + (kw - 5.0) * 27.0
    }
    return lfaZeroDeg + 195.0 + (kw - 6.0) * 25.0
}

private func lfaDegToKW(_ deg: Double) -> Double {
    if deg <= lfaZeroDeg + 36.0 {
        return (deg - lfaZeroDeg) / 36.0
    }
    if deg <= lfaZeroDeg + 71.0 {
        return 1.0 + (deg - lfaZeroDeg - 36.0) / 35.0
    }
    if deg <= lfaZeroDeg + 105.0 {
        return 2.0 + (deg - lfaZeroDeg - 71.0) / 34.0
    }
    if deg <= lfaZeroDeg + 138.0 {
        return 3.0 + (deg - lfaZeroDeg - 105.0) / 33.0
    }
    if deg <= lfaZeroDeg + 168.0 {
        return 4.0 + (deg - lfaZeroDeg - 138.0) / 30.0
    }
    if deg <= lfaMaxMainDeg {
        return 5.0 + (deg - lfaZeroDeg - 168.0) / 27.0
    }
    return 6.0 + (deg - lfaMaxMainDeg) / 25.0
}

private func lfaGToDeg(_ gVal: Double) -> Double {
    let g = dClamp(gVal, -1.0, 1.0)
    if g < 0.0 {
        return lfaZeroDeg + g * 45.0
    }
    return lfaZeroDeg + g * 225.0
}

private func lfaAngleX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(deg * lfaDegToRad)
}

private func lfaAngleY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(deg * lfaDegToRad)
}

private func lfaNitroPrimaryColor(_ scheme: NitroColorScheme, _ phase: Double) -> DashColor {
    if scheme.isPrism {
        return nitroPrismColor(hueTurn: dRem(phase * 0.28, 1.0), sat: 0.92, bri: 1.0)
    }
    return scheme.speedGlow
}

private func lfaNitroSecondaryColor(_ scheme: NitroColorScheme, _ phase: Double) -> DashColor {
    if scheme.isPrism {
        return nitroPrismColor(hueTurn: dRem(phase * 0.28 + 0.16, 1.0), sat: 0.88, bri: 1.0)
    }
    return scheme.strobeBloomDark
}

// MARK: - Main Theme Entry

public func drawLfaClusterTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "lfa_cluster",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen
    let work = stage.workRect

    // 1. Telemetry & Smooth Kinematics (READ-ONLY host channels — never write fx here:
    //    beginReactiveThemeFrame owns powerDialWattsSmooth/powerDialGSmooth and rewrites
    //    powerDialNeedleFrac (per-1kW virtual-gear tach) and rheoSliderPos (speed-tier
    //    slider) every frame. Writing them from the theme made the needle/awake state
    //    fight the host, leaving the arc lagging far behind the numeric watts.)
    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let rawG = dClamp(s.longitudinalG, -1.2, 1.2)

    // Host-smoothed watts (tau ~0.22s), sharpened 40% toward raw to recover launch
    // response without reintroducing a private integrator that fights the host.
    let smoothWatts = hasPower
        ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4
        : 0.0
    let smoothG = dClamp(ctx.fx.powerDialGSmooth + (rawG - ctx.fx.powerDialGSmooth) * 0.35, -1.2, 1.2)

    // Awakening from host-eased presence channels, max-combined (no theme state):
    // eased road speed (full by ~2.5 km/h), eased drive/regen load, nav & nitro
    // presence, plus — only when the dynamic riding veil is enabled — the host
    // parked<->riding channel (slow collapse; it is pinned to 1 when the veil is off).
    let easedSpeedKmh = ctx.fx.speedFrac * dMax(25.0, s.maxScaleKmh)
    var awakeMix = dClamp(easedSpeedKmh / 2.5, 0.0, 1.0)
    awakeMix = dMax(awakeMix, dClamp((ctx.fx.loadOutFrac + ctx.fx.loadRegenFrac) * 3.0, 0.0, 1.0))
    awakeMix = dMax(awakeMix, dClamp(ctx.fx.nitroMix, 0.0, 1.0))
    awakeMix = dMax(awakeMix, dClamp(stage.navMixEase, 0.0, 1.0))
    if s.wallpaper.dynamicRidingVeil {
        awakeMix = dMax(awakeMix, dClamp(ctx.fx.wallpaperRideMix, 0.0, 1.0))
    }
    let awakeEase = smoothstep(dClamp(awakeMix, 0.0, 1.0))

    // Staggered awakening choreography — every phase is a sub-curve of the same
    // host-eased awakeMix, so launch plays dial -> left wing -> guides -> right
    // wing in sequence, and parking plays it back in reverse:
    //   dial unlock + expand first, left wing next, guides, right wing last.
    let awakeDial = smoothstep(dClamp(awakeMix / 0.45, 0.0, 1.0))
    let awakeLeft = smoothstep(dClamp((awakeMix - 0.10) / 0.55, 0.0, 1.0))
    let awakeRight = smoothstep(dClamp((awakeMix - 0.30) / 0.55, 0.0, 1.0))
    let awakeGuides = smoothstep(dClamp((awakeMix - 0.20) / 0.50, 0.0, 1.0))

    // Pointer angle follows the same smoothed watts/G the digits show, so the
    // luminous arc head, blade needle and numeric readout can never disagree.
    let needleDeg = hasPower ? lfaWattsToDeg(smoothWatts) : lfaGToDeg(smoothG)

    // Accent & Redline state (4.4 kW+ triggers LFA redline crimson inner glow)
    let accentColor: DashColor
    let redlineRatio: Double
    if hasPower {
        accentColor = lfaPowerColor(smoothWatts)
        redlineRatio = dClamp((smoothWatts - 4300.0) / 2900.0, 0.0, 1.0)
    } else {
        accentColor = lfaGForceColor(smoothG)
        redlineRatio = dClamp((smoothG - 0.65) / 0.35, 0.0, 1.0)
    }
    let nitroMix = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let nitroScheme = resolveNitroColorScheme(colorId: s.nitro.colorId)
    let nitroPrimary = lfaNitroPrimaryColor(nitroScheme, ctx.fx.ambientPhase)
    let nitroSecondary = lfaNitroSecondaryColor(nitroScheme, ctx.fx.ambientPhase)

    // 2. Fullscreen Backdrop (Supports Custom Static Wallpaper + Readability Veil)
    let usedWallpaper = drawThemeBackdrop(canvas: canvas, ctx: ctx, fallbackOuterColor: lfaPalette.bgPrimary)
    if !usedWallpaper {
        canvas.fillLinearGradient(
            rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
            x1: sp.width * 0.5, y1: 0.0, x2: sp.width * 0.5, y2: sp.height,
            colors: [rgba(9.0, 12.0, 18.0), rgba(5.0, 7.0, 11.0), rgba(9.0, 12.0, 18.0)],
            locations: [0.0, 0.52, 1.0]
        )
    }

    // 3. AE5i Geometry (1024x480 full-width, zero keepouts): dial centered,
    //    slides right as the Amap viewport opens on the left wing.
    let navEase = smoothstep(stage.navMixEase)
    let hasTPMS = hasPriorityTirePressure(ctx)
    let tpmsReserveH = hasTPMS ? mHy(m, 26.0) : 0.0

    let availH = work.height - tpmsReserveH
    let baseR = dMin(availH * 0.455, work.width * 0.228)
    let navR = baseR * 0.90
    // Dial starts 4.5% contracted while parked and expands as it unlocks (phase 1)
    let dialR = dLerp(baseR, navR, navEase) * dLerp(0.955, 1.0, awakeDial)
    let shiftedCx = work.minX + work.width * 0.605
    let dialCx = dLerp(work.midX, shiftedCx, navEase)
    // +4px headroom so the host weather banner does not sit on the bezel top.
    let dialCy = work.minY + availH * 0.50 + mHy(m, 4.0)

    let navW = dMax(120.0, (shiftedCx - navR) - work.minX - mWx(m, 24.0))
    let customNavRect = DashRect(
        x: work.minX + mWx(m, 12.0),
        y: work.minY + mHy(m, 12.0),
        width: navW,
        height: dMax(80.0, availH - mHy(m, 24.0))
    )

    // 4. Subtle Ambient Cockpit Glow + Under-Text Nitro Warp Layer (Never crosses over text!)
    let idleBreath = 0.5 + 0.5 * dSin(ctx.fx.ambientPhase * 1.8)
    let haloColor = nitroMix > 0.05 ? mixColor(accentColor, nitroPrimary, nitroMix * 0.85) : accentColor
    let haloAlpha = dLerp(0.06 + 0.04 * idleBreath, 0.14 + 0.12 * redlineRatio, awakeDial)
    canvas.drawRadialGlow(
        cx: dialCx,
        cy: dialCy,
        radius: dialR * 1.48,
        innerColor: withAlpha(haloColor, haloAlpha),
        outerColor: withAlpha(haloColor, 0.0)
    )

    if nitroMix > 0.01 {
        drawLfaNitroUnderlay(
            canvas: canvas,
            sp: sp,
            m: m,
            dialCx: dialCx,
            dialCy: dialCy,
            dialR: dialR,
            mix: nitroMix,
            phase: ctx.fx.ambientPhase,
            primary: nitroPrimary,
            secondary: nitroSecondary
        )
    }

    // 5. Clip Out Native Keepouts for All Readable HUD & Widgets
    canvas.save()
    canvas.clipOutKeepouts()

    // 5A. LFA Wing Accent Lines & Side Rail Guides (Frameless Precision Lines)
    if awakeGuides > 0.02 {
        drawLfaWingGuides(
            canvas: canvas,
            work: work,
            m: m,
            dialCx: dialCx,
            dialCy: dialCy,
            dialR: dialR,
            awakeEase: awakeGuides,
            navEase: navEase,
            accent: accentColor,
            nitroMix: nitroMix,
            nitroPrimary: nitroPrimary
        )
    }

    // 5B. Hot-Pluggable Amap Navigation Viewport (Slides in smoothly as bezel shifts right)
    if navEase > 0.01 {
        let navPlacement = SlotPlacement(rect: customNavRect, alpha: navEase, scale: 1.0)
        drawNavViewportWidget(
            canvas: canvas,
            slot: navPlacement,
            slideOffsetX: stage.navSlideOffsetX,
            ctx: ctx,
            pal: lfaPalette,
            frameStyle: NavFrameStyle.seamlessVignette
        )
    }

    // 5C. Left Telemetry Wing (Fades & slides out from left edge of bezel; yields to navigation)
    let leftWingAlpha = awakeLeft * (1.0 - navEase)
    if leftWingAlpha > 0.02 {
        drawLfaLeftWing(
            canvas: canvas,
            work: work,
            m: m,
            ctx: ctx,
            dialCx: dialCx,
            dialCy: dialCy,
            dialR: dialR,
            alpha: leftWingAlpha,
            phase: awakeMix,
            tpmsReserveH: tpmsReserveH
        )
    }

    // 5D. Right Telemetry Wing (Always stays visible on full-width screen, adapts width in nav mode)
    if awakeRight > 0.02 {
        drawLfaRightWing(
            canvas: canvas,
            work: work,
            m: m,
            ctx: ctx,
            dialCx: dialCx,
            dialCy: dialCy,
            dialR: dialR,
            awakeEase: awakeRight,
            phase: awakeMix,
            navEase: navEase,
            hasPower: hasPower,
            smoothWatts: smoothWatts,
            smoothG: smoothG,
            accent: accentColor,
            tpmsReserveH: tpmsReserveH
        )
    }

    // 5E. Central Lexus LFA Sliding Mechanical Bezel & Dial
    let peakPowerW = dMax(s.peakPowerWatts, powerFX.holdWatts)
    drawLfaCentralDial(
        canvas: canvas,
        m: m,
        ctx: ctx,
        cx: dialCx,
        cy: dialCy,
        r: dialR,
        hasPower: hasPower,
        smoothWatts: smoothWatts,
        smoothG: smoothG,
        peakPowerW: peakPowerW,
        needleDeg: needleDeg,
        accent: accentColor,
        redlineRatio: redlineRatio,
        awakeEase: awakeDial,
        awakeMix: awakeMix,
        nitroMix: nitroMix,
        nitroPrimary: nitroPrimary,
        idleBreath: idleBreath
    )

    // 5F. Priority TPMS Footer (Auto 0px collapse when no sensors)
    if hasTPMS {
        let tpW = dMin(work.width - mWx(m, 32.0), mWx(m, 440.0))
        let tpRect = DashRect(
            x: work.midX - tpW * 0.5,
            y: work.maxY - mHy(m, 25.0),
            width: tpW,
            height: mHy(m, 24.0)
        )
        drawTirePressureWidget(canvas: canvas, rect: tpRect, ctx: ctx, pal: lfaPalette, showFrame: false)
    }

    canvas.restore()
}

// MARK: - Under-Text Nitro Layer (Zero Text Obstruction, Smooth Edge Falloff)

private func drawLfaNitroUnderlay(
    canvas: DashCanvas,
    sp: DashScreenProfile,
    m: DashScaleMetrics,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    mix: Double,
    phase: Double,
    primary: DashColor,
    secondary: DashColor
) {
    // 1. Multi-stop exponential-falloff plasma side bands (zero hard vertical seam)
    let edgeW = sp.width * 0.24
    let edgeColorsL: [DashColor] = [
        withAlpha(primary, 0.44 * mix),
        withAlpha(secondary, 0.20 * mix),
        withAlpha(primary, 0.06 * mix),
        withAlpha(primary, 0.0)
    ]
    let edgeLocs: [Double] = [0.0, 0.28, 0.62, 1.0]
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: edgeW, height: sp.height),
        x1: 0.0, y1: sp.height * 0.5, x2: edgeW, y2: sp.height * 0.5,
        colors: edgeColorsL,
        locations: edgeLocs
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: sp.width - edgeW, y: 0.0, width: edgeW, height: sp.height),
        x1: sp.width, y1: sp.height * 0.5, x2: sp.width - edgeW, y2: sp.height * 0.5,
        colors: edgeColorsL,
        locations: edgeLocs
    )

    // 2. Dual sonic-boom expanding shockwave rings around the mechanical bezel
    for waveIdx in 0..<2 {
        let waveT = dRem(phase * 1.15 + toDouble(waveIdx) * 0.5, 1.0)
        let waveR = dialR * (1.04 + waveT * 0.68)
        let waveAlpha = (1.0 - waveT) * (1.0 - waveT) * 0.42 * mix
        if waveAlpha > 0.01 {
            canvas.drawArc(
                cx: dialCx, cy: dialCy, radius: waveR,
                startDeg: 0.0, endDeg: 360.0,
                color: withAlpha(primary, waveAlpha),
                lineWidth: mLine(m, 2.2 - waveT * 1.1),
                cap: DashLineCap.butt
            )
        }
    }

    // 3. 36 Comet-tapered radial speed streaks (layered underneath telemetry text)
    let maxSpan = dMax(sp.width, sp.height) * 0.68
    for i in 0..<36 {
        let h1 = hashUnit(i, 19)
        let h2 = hashUnit(i, 47)
        let deg = toDouble(i) * 10.0 + (h1 - 0.5) * 4.5
        let cycle = dRem(phase * (1.6 + h2 * 1.1) + h1, 1.0)
        let rStart = dialR * 1.07 + cycle * (maxSpan - dialR * 1.07) * 0.72
        let streakLen = dialR * (0.20 + h2 * 0.34) * (0.55 + cycle * 0.75)
        let rEnd = rStart + streakLen

        // Fade softly near outer text zones so streaks feel atmospheric, never noisy
        let fade = (1.0 - cycle) * dMin(1.0, cycle * 4.0) * mix
        if fade > 0.02 {
            let x1 = lfaAngleX(dialCx, rStart, deg)
            let y1 = lfaAngleY(dialCy, rStart, deg)
            let xm = lfaAngleX(dialCx, rStart + streakLen * 0.55, deg)
            let ym = lfaAngleY(dialCy, rStart + streakLen * 0.55, deg)
            let x2 = lfaAngleX(dialCx, rEnd, deg)
            let y2 = lfaAngleY(dialCy, rEnd, deg)

            // Tail segment (softer)
            canvas.drawLine(
                x1: x1, y1: y1, x2: xm, y2: ym,
                color: withAlpha(secondary, 0.22 * fade),
                width: mLine(m, 1.4),
                cap: DashLineCap.round
            )
            // Bright comet head
            canvas.drawLine(
                x1: xm, y1: ym, x2: x2, y2: y2,
                color: withAlpha(lightenColor(primary, 0.35), 0.52 * fade),
                width: mLine(m, 2.2),
                cap: DashLineCap.round
            )
        }
    }
}

// MARK: - LFA Mechanical Wing Guides (Frameless Hairline Aesthetics)

private func drawLfaWingGuides(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    awakeEase: Double,
    navEase: Double,
    accent: DashColor,
    nitroMix: Double,
    nitroPrimary: DashColor
) {
    let railColor = nitroMix > 0.05 ? mixColor(accent, nitroPrimary, nitroMix * 0.75) : accent
    let lineH = mLine(m, 1.5)

    // Left subtle mechanical rail guide (fades out when navigation takes left wing)
    let leftAlpha = awakeEase * (1.0 - navEase) * 0.34
    if leftAlpha > 0.01 {
        let lxEnd = dialCx - dialR * 1.09
        let lxStart = work.minX + mWx(m, 22.0)
        if lxEnd > lxStart + 24.0 {
            let topY = dialCy - dialR * 0.42
            let botY = dialCy + dialR * 0.54
            canvas.fillLinearGradient(
                rect: DashRect(x: lxStart, y: topY, width: lxEnd - lxStart, height: lineH),
                x1: lxStart, y1: topY, x2: lxEnd, y2: topY,
                colors: [withAlpha(railColor, 0.0), withAlpha(railColor, leftAlpha * 0.8), withAlpha(railColor, leftAlpha)],
                locations: [0.0, 0.65, 1.0]
            )
            canvas.fillLinearGradient(
                rect: DashRect(x: lxStart, y: botY, width: lxEnd - lxStart, height: lineH),
                x1: lxStart, y1: botY, x2: lxEnd, y2: botY,
                colors: [withAlpha(railColor, 0.0), withAlpha(railColor, leftAlpha * 0.6), withAlpha(railColor, leftAlpha * 0.9)],
                locations: [0.0, 0.65, 1.0]
            )
        }
    }

    // Right subtle mechanical rail guide (stays active even in nav mode)
    let rightAlpha = awakeEase * 0.36
    let rxStart = dialCx + dialR * 1.09
    let rxEnd = work.maxX - mWx(m, 22.0)
    if rxEnd > rxStart + 24.0 {
        let topY = dialCy - dialR * 0.42
        let botY = dialCy + dialR * 0.54
        canvas.fillLinearGradient(
            rect: DashRect(x: rxStart, y: topY, width: rxEnd - rxStart, height: lineH),
            x1: rxStart, y1: topY, x2: rxEnd, y2: topY,
            colors: [withAlpha(railColor, rightAlpha), withAlpha(railColor, rightAlpha * 0.8), withAlpha(railColor, 0.0)],
            locations: [0.0, 0.35, 1.0]
        )
        canvas.fillLinearGradient(
            rect: DashRect(x: rxStart, y: botY, width: rxEnd - rxStart, height: lineH),
            x1: rxStart, y1: botY, x2: rxEnd, y2: botY,
            colors: [withAlpha(railColor, rightAlpha * 0.9), withAlpha(railColor, rightAlpha * 0.6), withAlpha(railColor, 0.0)],
            locations: [0.0, 0.35, 1.0]
        )
    }
}

// MARK: - Central Lexus LFA Sliding Mechanical Bezel & Dial

private func drawLfaCentralDial(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    cx: Double,
    cy: Double,
    r: Double,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    peakPowerW: Double,
    needleDeg: Double,
    accent: DashColor,
    redlineRatio: Double,
    awakeEase: Double,
    awakeMix: Double,
    nitroMix: Double,
    nitroPrimary: DashColor,
    idleBreath: Double
) {
    let s = ctx.s

    // 1. Outer Mechanical Rail Ears (LFA signature sliding track brackets on 9 & 3 o'clock)
    let earR = r * 1.065
    let earAlpha = 0.24 + 0.32 * awakeEase + 0.28 * nitroMix
    let earColor = nitroMix > 0.05 ? mixColor(rgba(166.0, 184.0, 206.0), nitroPrimary, nitroMix * 0.75) : rgba(166.0, 184.0, 206.0)
    canvas.drawArc(
        cx: cx, cy: cy, radius: earR,
        startDeg: 156.0, endDeg: 204.0,
        color: withAlpha(earColor, earAlpha),
        lineWidth: mLine(m, 2.6),
        cap: DashLineCap.round
    )
    canvas.drawArc(
        cx: cx, cy: cy, radius: earR,
        startDeg: 336.0, endDeg: 384.0,
        color: withAlpha(earColor, earAlpha),
        lineWidth: mLine(m, 2.6),
        cap: DashLineCap.round
    )

    // 2. Deep Metallic Dial Well Background
    canvas.fillCircle(cx: cx, cy: cy, radius: r * 0.98, color: rgba(8.0, 10.0, 15.0, 0.96))
    canvas.drawRadialGradient(
        cx: cx, cy: cy, radius: r * 0.96,
        colors: [rgba(18.0, 23.0, 33.0, 0.95), rgba(9.0, 11.0, 16.0, 0.98), rgba(5.0, 6.0, 9.0, 1.0)],
        locations: [0.0, 0.62, 1.0]
    )

    // 3. Multi-Layer Brushed Titanium-Aluminum Bezel Ring (LFA Signature Metallic Feel)
    let bezelW = dMax(4.5, r * 0.048)
    // Outer chamfer shadow
    canvas.drawArc(
        cx: cx, cy: cy, radius: r + bezelW * 0.55,
        startDeg: 0.0, endDeg: 360.0,
        color: rgba(4.0, 5.0, 8.0, 0.95),
        lineWidth: mLine(m, 3.0),
        cap: DashLineCap.butt
    )
    // Main brushed titanium body
    canvas.drawArc(
        cx: cx, cy: cy, radius: r,
        startDeg: 0.0, endDeg: 360.0,
        color: rgba(132.0, 144.0, 162.0),
        lineWidth: bezelW,
        cap: DashLineCap.butt
    )
    // Dual diagonal brushed-metal specular highlights (top-left & bottom-right)
    canvas.drawArc(
        cx: cx, cy: cy, radius: r,
        startDeg: 196.0, endDeg: 292.0,
        color: rgba(232.0, 240.0, 250.0, 0.85),
        lineWidth: bezelW * 0.72,
        cap: DashLineCap.round
    )
    canvas.drawArc(
        cx: cx, cy: cy, radius: r,
        startDeg: 24.0, endDeg: 112.0,
        color: rgba(208.0, 220.0, 236.0, 0.58),
        lineWidth: bezelW * 0.66,
        cap: DashLineCap.round
    )
    // Dark specular counter-bands for crisp metallic contrast
    canvas.drawArc(
        cx: cx, cy: cy, radius: r,
        startDeg: 122.0, endDeg: 186.0,
        color: rgba(58.0, 66.0, 80.0, 0.75),
        lineWidth: bezelW * 0.70,
        cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: cx, cy: cy, radius: r,
        startDeg: 302.0, endDeg: 366.0,
        color: rgba(62.0, 72.0, 86.0, 0.72),
        lineWidth: bezelW * 0.70,
        cap: DashLineCap.butt
    )
    // Inner machined bevel rim
    canvas.drawArc(
        cx: cx, cy: cy, radius: r - bezelW * 0.55,
        startDeg: 0.0, endDeg: 360.0,
        color: rgba(24.0, 28.0, 36.0),
        lineWidth: mLine(m, 2.2),
        cap: DashLineCap.butt
    )
    // Precision 4-point bezel index notches (12/3/6/9 o'clock)
    for nIdx in 0..<4 {
        let nd = toDouble(nIdx) * 90.0
        canvas.drawLine(
            x1: lfaAngleX(cx, r - bezelW * 0.52, nd),
            y1: lfaAngleY(cy, r - bezelW * 0.52, nd),
            x2: lfaAngleX(cx, r + bezelW * 0.52, nd),
            y2: lfaAngleY(cy, r + bezelW * 0.52, nd),
            color: rgba(22.0, 26.0, 34.0, 0.92),
            width: mLine(m, 2.0),
            cap: DashLineCap.butt
        )
    }

    // Idle breathing or redline/nitro outer rim accent
    if nitroMix > 0.02 {
        canvas.drawArc(
            cx: cx, cy: cy, radius: r + bezelW * 0.45,
            startDeg: 0.0, endDeg: 360.0,
            color: withAlpha(nitroPrimary, 0.55 * nitroMix),
            lineWidth: mLine(m, 3.0),
            cap: DashLineCap.butt
        )
    } else if redlineRatio > 0.02 {
        canvas.drawArc(
            cx: cx, cy: cy, radius: r - bezelW * 0.45,
            startDeg: 0.0, endDeg: 360.0,
            color: withAlpha(lfaPalette.accentDanger, 0.45 * redlineRatio),
            lineWidth: mLine(m, 2.6),
            cap: DashLineCap.butt
        )
    } else if awakeEase < 0.95 {
        let idleGlowA = (1.0 - awakeEase) * (0.14 + 0.14 * idleBreath)
        canvas.drawArc(
            cx: cx, cy: cy, radius: r - bezelW * 0.48,
            startDeg: 0.0, endDeg: 360.0,
            color: withAlpha(lfaPalette.accentPrimary, idleGlowA),
            lineWidth: mLine(m, 2.0),
            cap: DashLineCap.butt
        )
    }

    // 4. Scale Track & Segmented Multi-Tier Luminous Sweep Arc
    let trackR = r * 0.855
    let trackW = dMax(8.0, r * 0.088)
    // Power mode ends are mirror-symmetric about the vertical axis (135° / 405°, 90° bottom gap);
    // the GPS G scale keeps its own 135°..405° endpoints.
    let trackStartDeg = hasPower ? lfaRegenMinDeg : 135.0
    let trackEndDeg = hasPower ? lfaMaxOutDeg : 405.0

    // Base recessed track
    canvas.drawArc(
        cx: cx, cy: cy, radius: trackR,
        startDeg: trackStartDeg, endDeg: trackEndDeg,
        color: rgba(28.0, 34.0, 46.0, 0.78),
        lineWidth: trackW,
        cap: DashLineCap.butt
    )

    // Regen zone outer rim (135..180 deg in power mode)
    canvas.drawArc(
        cx: cx, cy: cy, radius: trackR + trackW * 0.46,
        startDeg: trackStartDeg, endDeg: lfaZeroDeg,
        color: rgba(34.0, 224.0, 142.0, 0.82),
        lineWidth: mLine(m, 2.6),
        cap: DashLineCap.butt
    )
    // Redline zone outer rim (4.4 ~ 7.2 kW => ~330..405 deg; or 0.65..1.0 G => 326..405 deg)
    let redStartDeg = hasPower ? lfaWattsToDeg(4400.0) : 326.25
    canvas.drawArc(
        cx: cx, cy: cy, radius: trackR + trackW * 0.46,
        startDeg: redStartDeg, endDeg: trackEndDeg,
        color: rgba(255.0, 48.0, 62.0, 0.92),
        lineWidth: mLine(m, 3.0),
        cap: DashLineCap.butt
    )

    // Awakening energy surge: a transient wide glow under the lit arc that
    // peaks mid-transition (sin of the raw awake mix) and settles to zero.
    let surge = dSin(dClamp(awakeMix, 0.0, 1.0) * 3.14159265)
    if surge > 0.03 && dAbs(needleDeg - lfaZeroDeg) > 0.8 {
        canvas.drawArc(
            cx: cx, cy: cy, radius: trackR,
            startDeg: dMin(lfaZeroDeg, needleDeg), endDeg: dMax(lfaZeroDeg, needleDeg),
            color: withAlpha(accent, 0.15 * surge),
            lineWidth: trackW * 1.7,
            cap: DashLineCap.butt
        )
    }

    // Segmented Luminous Power/G Sweep Arc (Bright Outer Core + Soft Inner Sweep Trail)
    if needleDeg > lfaZeroDeg + 0.8 {
        let span = needleDeg - lfaZeroDeg
        let steps = iClamp(roundInt(span / 5.0), 4, 48)
        let stepDeg = span / toDouble(steps)
        for i in 0..<steps {
            let a0 = lfaZeroDeg + toDouble(i) * stepDeg
            let a1 = a0 + stepDeg + 0.4
            let midDeg = (a0 + a1) * 0.5
            let segColor: DashColor
            if hasPower {
                let segKW = lfaDegToKW(midDeg)
                segColor = lfaPowerColor(segKW * 1000.0)
            } else {
                let segG = (midDeg - lfaZeroDeg) / 225.0
                segColor = lfaGForceColor(segG)
            }
            let tailFactor = 0.42 + 0.58 * (toDouble(i + 1) / toDouble(steps))
            // Soft inner sweep glow
            canvas.drawArc(
                cx: cx, cy: cy, radius: trackR - trackW * 0.06,
                startDeg: a0, endDeg: a1,
                color: withAlpha(segColor, 0.42 * tailFactor),
                lineWidth: trackW * 0.92,
                cap: DashLineCap.butt
            )
            // Crisp luminous outer core
            canvas.drawArc(
                cx: cx, cy: cy, radius: trackR + trackW * 0.28,
                startDeg: a0, endDeg: a1,
                color: withAlpha(lightenColor(segColor, 0.25), 0.92 * tailFactor),
                lineWidth: mLine(m, 3.2),
                cap: DashLineCap.butt
            )
        }
    } else if needleDeg < lfaZeroDeg - 0.8 {
        let span = lfaZeroDeg - needleDeg
        let steps = iClamp(roundInt(span / 4.5), 3, 14)
        let stepDeg = span / toDouble(steps)
        for i in 0..<steps {
            let a1 = lfaZeroDeg - toDouble(i) * stepDeg
            let a0 = a1 - stepDeg - 0.4
            let tailFactor = 0.45 + 0.55 * (toDouble(i + 1) / toDouble(steps))
            let regenCol = rgba(36.0, 232.0, 152.0)
            canvas.drawArc(
                cx: cx, cy: cy, radius: trackR - trackW * 0.06,
                startDeg: a0, endDeg: a1,
                color: withAlpha(regenCol, 0.46 * tailFactor),
                lineWidth: trackW * 0.92,
                cap: DashLineCap.butt
            )
            canvas.drawArc(
                cx: cx, cy: cy, radius: trackR + trackW * 0.28,
                startDeg: a0, endDeg: a1,
                color: withAlpha(lightenColor(regenCol, 0.28), 0.94 * tailFactor),
                lineWidth: mLine(m, 3.2),
                cap: DashLineCap.butt
            )
        }
    }

    // 5. Precision Scale Ticks & Labels (-1.5 .. 6 kW OR -1.0 .. +1.0 G)
    let outerTickR = trackR + trackW * 0.48
    let minorInnerR = trackR - trackW * 0.16
    let majorInnerR = trackR - trackW * 0.56
    let labelR = r * 0.695
    let labelPt = dClamp(r * 0.096, 11.5, 20.0)

    if hasPower {
        // Regen minor ticks (-0.5, -1.0, -1.5)
        for ri in 0..<3 {
            let stepIdx = ri + 1
            let rd = lfaWattsToDeg(-toDouble(stepIdx) * 500.0)
            let isEnd = stepIdx == 3
            canvas.drawLine(
                x1: lfaAngleX(cx, isEnd ? majorInnerR : minorInnerR, rd),
                y1: lfaAngleY(cy, isEnd ? majorInnerR : minorInnerR, rd),
                x2: lfaAngleX(cx, outerTickR, rd),
                y2: lfaAngleY(cy, outerTickR, rd),
                color: rgba(46.0, 236.0, 158.0, isEnd ? 0.95 : 0.65),
                width: mLine(m, isEnd ? 2.4 : 1.5),
                cap: DashLineCap.butt
            )
        }
        canvas.drawText(
            text: "-1.5",
            x: lfaAngleX(cx, labelR * 1.03, lfaRegenMinDeg + 4.0),
            y: lfaAngleY(cy, labelR * 1.03, lfaRegenMinDeg + 4.0) + labelPt * 0.34,
            size: labelPt * 0.82,
            weight: DashFontWeight.bold,
            color: rgba(52.0, 238.0, 162.0),
            align: DashTextAlign.center,
            monoDigits: true
        )

        // Positive 0..7.2 kW ticks on the progressive scale (every 0.2 kW minor,
        // every 1.0 kW major; spacing shrinks from 7.2° down to 5° per step).
        // The 7.2 kW end tick is long like a major so both bottom tips protrude
        // symmetrically (405° mirrors the regen end at 135°).
        for step in 0..<37 {
            let kwVal = toDouble(step) * 0.2
            let deg = lfaWattsToDeg(kwVal * 1000.0)
            let isMajor = step % 5 == 0
            let isLongTick = isMajor || step == 36
            let isMid = step % 5 != 0 && step % 5 == 2
            let inRed = kwVal >= 4.4
            let tickCol: DashColor
            if step == 0 {
                tickCol = rgba(176.0, 222.0, 255.0, 0.95)
            } else if inRed {
                tickCol = rgba(255.0, 72.0, 84.0, isLongTick ? 0.98 : 0.58)
            } else {
                tickCol = rgba(226.0, 236.0, 248.0, isMajor ? 0.94 : (isMid ? 0.44 : 0.26))
            }
            let rIn = isLongTick ? majorInnerR : minorInnerR
            canvas.drawLine(
                x1: lfaAngleX(cx, rIn, deg),
                y1: lfaAngleY(cy, rIn, deg),
                x2: lfaAngleX(cx, outerTickR, deg),
                y2: lfaAngleY(cy, outerTickR, deg),
                color: tickCol,
                width: mLine(m, isLongTick ? 2.6 : 1.4),
                cap: DashLineCap.butt
            )
            if isMajor {
                let numInt = step / 5
                let isRedNum = numInt >= 5
                let numCol = isRedNum ? rgba(255.0, 84.0, 92.0) : (numInt == 0 ? rgba(164.0, 214.0, 255.0) : lfaPalette.textPrimary)
                let numGlow: DashColor? = isRedNum ? rgba(255.0, 42.0, 56.0, 0.45) : nil
                canvas.drawText(
                    text: "\(numInt)",
                    x: lfaAngleX(cx, labelR, deg),
                    y: lfaAngleY(cy, labelR, deg) + labelPt * 0.35,
                    size: labelPt,
                    weight: DashFontWeight.heavy,
                    color: numCol,
                    align: DashTextAlign.center,
                    monoDigits: true,
                    glowColor: numGlow
                )
            }
        }
    } else {
        // Pure GPS Longitudinal G-Force Scale (-1.0 .. +1.0 G)
        for ri in 0..<2 {
            let stepIdx = ri + 1
            let rd = lfaZeroDeg - toDouble(stepIdx) * 22.5
            canvas.drawLine(
                x1: lfaAngleX(cx, stepIdx == 2 ? majorInnerR : minorInnerR, rd),
                y1: lfaAngleY(cy, stepIdx == 2 ? majorInnerR : minorInnerR, rd),
                x2: lfaAngleX(cx, outerTickR, rd),
                y2: lfaAngleY(cy, outerTickR, rd),
                color: rgba(46.0, 236.0, 158.0, stepIdx == 2 ? 0.95 : 0.65),
                width: mLine(m, stepIdx == 2 ? 2.4 : 1.5),
                cap: DashLineCap.butt
            )
        }
        canvas.drawText(
            text: "-1G",
            x: lfaAngleX(cx, labelR * 1.03, 139.0),
            y: lfaAngleY(cy, labelR * 1.03, 139.0) + labelPt * 0.34,
            size: labelPt * 0.80,
            weight: DashFontWeight.bold,
            color: rgba(52.0, 238.0, 162.0),
            align: DashTextAlign.center
        )
        for gi in 0..<21 {
            let deg = lfaZeroDeg + toDouble(gi) * 11.25
            let isMajor = gi % 4 == 0
            let gVal = toDouble(gi) * 0.05
            let inRed = gVal >= 0.65
            let tickCol = inRed
                ? rgba(255.0, 72.0, 84.0, isMajor ? 0.96 : 0.55)
                : rgba(226.0, 236.0, 248.0, isMajor ? 0.92 : 0.30)
            canvas.drawLine(
                x1: lfaAngleX(cx, isMajor ? majorInnerR : minorInnerR, deg),
                y1: lfaAngleY(cy, isMajor ? majorInnerR : minorInnerR, deg),
                x2: lfaAngleX(cx, outerTickR, deg),
                y2: lfaAngleY(cy, outerTickR, deg),
                color: tickCol,
                width: mLine(m, isMajor ? 2.5 : 1.4),
                cap: DashLineCap.butt
            )
            if isMajor {
                let lbl = gi == 0 ? "0" : fmt1(gVal)
                let numCol = inRed ? rgba(255.0, 84.0, 92.0) : lfaPalette.textPrimary
                canvas.drawText(
                    text: lbl,
                    x: lfaAngleX(cx, labelR, deg),
                    y: lfaAngleY(cy, labelR, deg) + labelPt * 0.35,
                    size: labelPt * 0.86,
                    weight: DashFontWeight.bold,
                    color: numCol,
                    align: DashTextAlign.center,
                    monoDigits: true
                )
            }
        }
    }

    // 6. Outer Peak-Hold Memory Triangle Marker
    if hasPower {
        if peakPowerW > 220.0 {
            let peakDeg = lfaWattsToDeg(peakPowerW)
            let peakCol = lfaPowerColor(peakPowerW)
            drawLfaPeakMarker(canvas: canvas, cx: cx, cy: cy, outerR: outerTickR + mPx(m, 2.0), deg: peakDeg, size: dMax(6.0, r * 0.036), color: peakCol)
        }
    } else if ctx.fx.gPeak > 0.12 {
        let peakDeg = lfaGToDeg(ctx.fx.gPeak)
        drawLfaPeakMarker(canvas: canvas, cx: cx, cy: cy, outerR: outerTickR + mPx(m, 2.0), deg: peakDeg, size: dMax(6.0, r * 0.036), color: lfaGForceColor(ctx.fx.gPeak))
    }

    // 7. Outer-Edge Short Blade Needle (Never obscures center speed!)
    drawLfaBladeNeedle(canvas: canvas, m: m, cx: cx, cy: cy, outerR: trackR + trackW * 0.95, innerR: trackR - trackW * 1.15, deg: needleDeg, accent: accent)

    // 8. Inner Precision Ring + LFA Redline Crimson Inner Backlight
    let innerR = r * 0.565
    if redlineRatio > 0.01 {
        canvas.drawRadialGradient(
            cx: cx, cy: cy, radius: innerR,
            colors: [
                rgba(255.0, 38.0, 52.0, 0.24 * redlineRatio),
                rgba(220.0, 22.0, 42.0, 0.14 * redlineRatio),
                rgba(255.0, 46.0, 59.0, 0.32 * redlineRatio)
            ],
            locations: [0.0, 0.68, 1.0]
        )
    }
    let innerRingColor = nitroMix > 0.05
        ? withAlpha(nitroPrimary, 0.72)
        : (redlineRatio > 0.02
            ? withAlpha(lfaPalette.accentDanger, 0.45 + 0.48 * redlineRatio)
            : withAlpha(mixColor(rgba(116.0, 152.0, 192.0), accent, 0.45 * awakeEase), 0.44))
    canvas.drawArc(
        cx: cx, cy: cy, radius: innerR,
        startDeg: 0.0, endDeg: 360.0,
        color: innerRingColor,
        lineWidth: mLine(m, 1.6 + 0.9 * redlineRatio),
        cap: DashLineCap.butt
    )
    // Inner secondary micro-ring
    canvas.drawArc(
        cx: cx, cy: cy, radius: innerR - mPx(m, 4.0),
        startDeg: 215.0, endDeg: 325.0,
        color: withAlpha(innerRingColor, 0.35),
        lineWidth: mLine(m, 1.4),
        cap: DashLineCap.round
    )

    // 9. Center Speed Readout — digit glyph box centered exactly between the
    //    POWER label above and km/h below, so both gaps are equal.
    //    drawText convention (both platforms): baseline = y + 0.5*capHeight,
    //    capHeight ≈ 0.71*size, so a glyph box ≈ y ± 0.355*size (digits add
    //    ~0.015*size overshoot below baseline). Placing the digit center midway
    //    between POWER bottom and km/h top equalizes the gaps; the raised clamp
    //    (165) then lets 1-2 digit speeds grow until the inner-ring width binds.
    let powerLabelSize = dClamp(r * 0.082, 10.5, 16.5)
    let powerLabelY = cy - innerR * 0.70
    let kmhSize = dClamp(r * 0.10, 12.0, 21.0)
    let kmhY = cy + innerR * 0.84
    let speedText = dashboardSpeedText(s)
    let digitCount = strLen(speedText)
    let baseSpeedPt = digitCount >= 3 ? r * 0.53 : r * 0.80
    let speedPt = dClamp(baseSpeedPt, mSp(m, 64.0), mSp(m, 165.0))
    let speedCenterY = ((powerLabelY + powerLabelSize * 0.355) + (kmhY - kmhSize * 0.355) - speedPt * 0.015) * 0.5
    let speedGlow: DashColor? = nitroMix > 0.05
        ? withAlpha(nitroPrimary, 0.42 * nitroMix)
        : (redlineRatio > 0.15 ? withAlpha(lfaPalette.accentDanger, 0.36 * redlineRatio) : nil)

    // Harmonized top & bottom center labels (cool silver-blue in idle, rises with load)
    let subLabelColor = mixColor(rgba(138.0, 178.0, 218.0), accent, 0.58 * awakeEase + 0.42 * redlineRatio)
    canvas.drawText(
        text: hasPower ? "POWER · kW" : "ACCEL · G",
        x: cx,
        y: powerLabelY,
        size: powerLabelSize,
        weight: DashFontWeight.bold,
        color: subLabelColor,
        align: DashTextAlign.center,
        kern: 1.0
    )

    canvas.drawText(
        text: speedText,
        x: cx,
        y: speedCenterY,
        size: speedPt,
        weight: DashFontWeight.heavy,
        color: lfaPalette.textPrimary,
        align: DashTextAlign.center,
        monoDigits: true,
        glowColor: speedGlow
    )

    canvas.drawText(
        text: "km/h",
        x: cx,
        y: kmhY,
        size: kmhSize,
        weight: DashFontWeight.bold,
        color: subLabelColor,
        align: DashTextAlign.center
    )

    // 10. Bottom Dial Sector: Idle Clock+Battery vs Riding TRIP Distance
    let botY = cy + r * 0.77
    let botPt = dClamp(r * 0.088, 11.5, 19.0)
    // Overlapping crossfade (no dead-zone ghost at the midpoint):
    // idle fades out across awake 0.30->0.65, TRIP in across 0.45->0.80.
    let idleAlpha = dClamp(1.0 - (awakeEase - 0.30) / 0.35, 0.0, 1.0)
    let tripAlpha = dClamp((awakeEase - 0.45) / 0.35, 0.0, 1.0)
    if idleAlpha > 0.02 {
        let clk = snapshotClockText(s)
        let idleText: String
        if ctx.battery.hasData {
            idleText = "\(clk)  ·  \(ctx.battery.percentText)"
        } else {
            idleText = clk
        }
        canvas.drawText(
            text: idleText,
            x: cx,
            y: botY,
            size: botPt,
            weight: DashFontWeight.bold,
            color: withAlpha(lfaPalette.textSecondary, 0.92 * idleAlpha),
            align: DashTextAlign.center,
            monoDigits: true
        )
    }
    if tripAlpha > 0.02 {
        let tripText = "TRIP \(fmt1(s.displayedTripDistanceKm)) km"
        canvas.drawText(
            text: tripText,
            x: cx,
            y: botY,
            size: botPt,
            weight: DashFontWeight.bold,
            color: withAlpha(lfaPalette.textSecondary, 0.92 * tripAlpha),
            align: DashTextAlign.center,
            monoDigits: true
        )
    }
}

private func drawLfaPeakMarker(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    outerR: Double,
    deg: Double,
    size: Double,
    color: DashColor
) {
    let tipR = outerR - size * 0.35
    let baseR = outerR + size * 0.85
    let spreadDeg = 2.6

    let p = DashPath()
    p.moveTo(lfaAngleX(cx, tipR, deg), lfaAngleY(cy, tipR, deg))
    p.lineTo(lfaAngleX(cx, baseR, deg - spreadDeg), lfaAngleY(cy, baseR, deg - spreadDeg))
    p.lineTo(lfaAngleX(cx, baseR, deg + spreadDeg), lfaAngleY(cy, baseR, deg + spreadDeg))
    p.close()

    canvas.fillPath(path: p, color: lightenColor(color, 0.25))
    canvas.strokePath(path: p, color: rgba(255.0, 255.0, 255.0, 0.75), lineWidth: 1.4, cap: DashLineCap.round, join: DashLineJoin.miter)
}

private func drawLfaBladeNeedle(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    cx: Double,
    cy: Double,
    outerR: Double,
    innerR: Double,
    deg: Double,
    accent: DashColor
) {
    let rad = deg * lfaDegToRad
    let perpX = -dSin(rad)
    let perpY = dCos(rad)

    let tipX = lfaAngleX(cx, outerR, deg)
    let tipY = lfaAngleY(cy, outerR, deg)
    let tailX = lfaAngleX(cx, innerR, deg)
    let tailY = lfaAngleY(cy, innerR, deg)

    let halfBase = dMax(5.0, (outerR - innerR) * 0.22)
    let halfTip = dMax(1.6, halfBase * 0.30)

    // Dark outline silhouette behind the blade so it stays readable on the lit arc
    let outline = DashPath()
    outline.moveTo(tipX + perpX * halfTip * 1.6, tipY + perpY * halfTip * 1.6)
    outline.lineTo(tailX + perpX * halfBase * 1.45, tailY + perpY * halfBase * 1.45)
    outline.lineTo(tailX - perpX * halfBase * 1.45, tailY - perpY * halfBase * 1.45)
    outline.lineTo(tipX - perpX * halfTip * 1.6, tipY - perpY * halfTip * 1.6)
    outline.close()
    canvas.fillPath(path: outline, color: rgba(2.0, 4.0, 8.0, 0.62))

    // Wide accent glow beneath blade
    canvas.drawLine(
        x1: tailX, y1: tailY, x2: tipX, y2: tipY,
        color: withAlpha(accent, 0.5),
        width: halfBase * 3.4,
        cap: DashLineCap.round
    )

    // Tapered metallic white blade polygon
    let blade = DashPath()
    blade.moveTo(tipX + perpX * halfTip, tipY + perpY * halfTip)
    blade.lineTo(tailX + perpX * halfBase, tailY + perpY * halfBase)
    blade.lineTo(tailX - perpX * halfBase, tailY - perpY * halfBase)
    blade.lineTo(tipX - perpX * halfTip, tipY - perpY * halfTip)
    blade.close()

    canvas.fillPath(path: blade, color: rgba(250.0, 252.0, 255.0))
    // Center luminous spine
    canvas.drawLine(
        x1: tailX, y1: tailY, x2: tipX, y2: tipY,
        color: lightenColor(accent, 0.7),
        width: mLine(m, 2.8),
        cap: DashLineCap.round
    )
    // Glowing tip beacon so the reading point is unmissable at a glance
    canvas.fillCircle(cx: tipX, cy: tipY, radius: halfTip * 1.7, color: withAlpha(lightenColor(accent, 0.55), 0.9))
    canvas.fillCircle(cx: tipX, cy: tipY, radius: halfTip * 0.85, color: rgba(255.0, 255.0, 255.0, 0.95))
}

// MARK: - Left Telemetry Wing (Battery + Skewed 10-Bar + Voltage + AVG/Range)

private func drawLfaLeftWing(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    alpha: Double,
    phase: Double,
    tpmsReserveH: Double
) {
    let s = ctx.s
    // Internal cascade within the wing: source status -> battery block -> footer
    let aSrc = alpha * smoothstep(dClamp((phase - 0.10) / 0.35, 0.0, 1.0))
    let aMain = alpha * smoothstep(dClamp((phase - 0.25) / 0.35, 0.0, 1.0))
    let aFoot = alpha * smoothstep(dClamp((phase - 0.42) / 0.35, 0.0, 1.0))
    let slideDx = (1.0 - alpha) * mWx(m, 34.0)
    let xLeft = work.minX + mWx(m, 26.0) + slideDx
    let maxRight = dialCx - dialR * 1.14
    let colW = dMax(mWx(m, 140.0), maxRight - xLeft)

    // 1. Top-Left Source Status Indicator (Highlights dual Controller + Smart BMS link)
    let src = sourceIndicator(s: s, darkStyle: true)
    let srcLabel: String
    if s.telemetrySource == TelemetrySource.externalController && s.batterySourceKind == BatterySourceKind.smartBMS {
        srcLabel = "CTRL · BMS"
    } else if s.telemetrySource == TelemetrySource.externalController {
        srcLabel = "CTRL LIVE"
    } else if s.batterySourceKind == BatterySourceKind.smartBMS {
        srcLabel = "BMS LIVE"
    } else {
        srcLabel = src.label
    }
    let topY = work.minY + mHy(m, 26.0)
    canvas.fillCircle(cx: xLeft + mPx(m, 5.0), cy: topY - mPx(m, 4.0), radius: mPx(m, 4.5), color: withAlpha(src.color, 0.95 * aSrc))
    canvas.drawText(
        text: srcLabel,
        x: xLeft + mPx(m, 16.0),
        y: topY,
        size: mSp(m, 13.5),
        weight: DashFontWeight.bold,
        color: withAlpha(lfaPalette.textSecondary, 0.92 * aSrc),
        align: DashTextAlign.left,
        kern: 0.8
    )

    // 2. Battery Block (or GPS Avg/Max fallback without leaking phone battery)
    let blockMidY = dialCy - mHy(m, 8.0)
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        let pctColor: DashColor
        if pct <= 15 {
            pctColor = lfaPalette.accentDanger
        } else if pct <= 30 {
            pctColor = lfaPalette.accentSecondary
        } else {
            pctColor = lfaPalette.accentRegen
        }

        canvas.drawText(
            text: "BATTERY",
            x: xLeft,
            y: blockMidY - mHy(m, 56.0),
            size: mSp(m, 13.0),
            weight: DashFontWeight.bold,
            color: withAlpha(lfaPalette.textMuted, 0.95 * aMain),
            align: DashTextAlign.left,
            kern: 1.2
        )
        canvas.drawText(
            text: ctx.battery.percentText,
            x: xLeft,
            y: blockMidY - mHy(m, 12.0),
            size: mSp(m, 46.0),
            weight: DashFontWeight.heavy,
            color: withAlpha(pctColor, aMain),
            align: DashTextAlign.left,
            monoDigits: true
        )

        // 10-Segment Skewed Precision Battery Bar
        let barW = dMin(colW, mWx(m, 186.0))
        let barH = mHy(m, 13.0)
        let barY = blockMidY + mHy(m, 14.0)
        let gap = mWx(m, 4.0)
        let segW = (barW - gap * 9.0) / 10.0
        let skewPx = mWx(m, 3.2)
        let litCount = iClamp(roundInt(toDouble(pct) / 10.0), 0, 10)

        for i in 0..<10 {
            let sx = xLeft + toDouble(i) * (segW + gap)
            let isLit = i < litCount
            let segCol: DashColor
            if !isLit {
                segCol = rgba(42.0, 50.0, 64.0, 0.62 * aMain)
            } else if i < 2 {
                segCol = withAlpha(lfaPalette.accentDanger, aMain)
            } else if i < 4 {
                segCol = withAlpha(lfaPalette.accentSecondary, aMain)
            } else {
                segCol = withAlpha(lfaPalette.accentRegen, aMain)
            }
            let p = DashPath()
            p.moveTo(sx + skewPx, barY)
            p.lineTo(sx + segW + skewPx, barY)
            p.lineTo(sx + segW, barY + barH)
            p.lineTo(sx, barY + barH)
            p.close()
            canvas.fillPath(path: p, color: segCol)

            if isLit {
                // Crisp top specular highlight strip
                canvas.drawLine(
                    x1: sx + skewPx + 1.0, y1: barY + 1.5,
                    x2: sx + segW + skewPx - 1.0, y2: barY + 1.5,
                    color: rgba(255.0, 255.0, 255.0, 0.32 * aMain),
                    width: 1.5,
                    cap: DashLineCap.butt
                )
            }
        }

        // Real-time Pack Voltage (73.9V)
        if let vt = ctx.battery.voltageText {
            canvas.drawText(
                text: vt,
                x: xLeft,
                y: barY + barH + mHy(m, 38.0),
                size: mSp(m, 32.0),
                weight: DashFontWeight.heavy,
                color: withAlpha(rgba(255.0, 184.0, 54.0), aMain),
                align: DashTextAlign.left,
                monoDigits: true
            )
        } else if let rng = s.vehicleRangeKm {
            canvas.drawText(
                text: "EST \(fmt0(rng)) km",
                x: xLeft,
                y: barY + barH + mHy(m, 36.0),
                size: mSp(m, 24.0),
                weight: DashFontWeight.bold,
                color: withAlpha(lfaPalette.accentPrimary, aMain),
                align: DashTextAlign.left,
                monoDigits: true
            )
        }
    } else {
        // Pure GPS Fallback (no vehicle battery)
        canvas.drawText(
            text: "MAX SPEED",
            x: xLeft,
            y: blockMidY - mHy(m, 44.0),
            size: mSp(m, 13.0),
            weight: DashFontWeight.bold,
            color: withAlpha(lfaPalette.textMuted, 0.95 * aMain),
            align: DashTextAlign.left,
            kern: 1.2
        )
        canvas.drawText(
            text: "\(fmt0(s.maxSpeedKmh)) km/h",
            x: xLeft,
            y: blockMidY + mHy(m, 2.0),
            size: mSp(m, 34.0),
            weight: DashFontWeight.heavy,
            color: withAlpha(lfaPalette.accentPrimary, aMain),
            align: DashTextAlign.left,
            monoDigits: true
        )
    }

    // 3. Bottom-Left Secondary Telemetry (Range + AVG Speed)
    let footY = work.maxY - tpmsReserveH - mHy(m, 18.0)
    let avgText: String
    if let rng = s.vehicleRangeKm, ctx.battery.voltageText != nil {
        avgText = "RNG \(fmt0(rng))km · AVG \(fmt1(s.avgSpeedKmh))"
    } else {
        avgText = "AVG  \(fmt1(s.avgSpeedKmh)) km/h"
    }
    canvas.drawText(
        text: avgText,
        x: xLeft,
        y: footY,
        size: mSp(m, 17.5),
        weight: DashFontWeight.bold,
        color: withAlpha(lfaPalette.textSecondary, 0.90 * aFoot),
        align: DashTextAlign.left,
        monoDigits: true
    )
}

// MARK: - Right Telemetry Wing (Clock + Output W + Bus Current A + Peak/Max)

private func drawLfaRightWing(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    awakeEase: Double,
    phase: Double,
    navEase: Double,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    accent: DashColor,
    tpmsReserveH: Double
) {
    let s = ctx.s
    // Internal cascade within the wing: clock -> power/current -> PK/MAX footer
    let aClock = awakeEase * smoothstep(dClamp((phase - 0.35) / 0.35, 0.0, 1.0))
    let aPower = awakeEase * smoothstep(dClamp((phase - 0.48) / 0.35, 0.0, 1.0))
    let aFootScale = smoothstep(dClamp((phase - 0.62) / 0.35, 0.0, 1.0))
    let slideDx = (1.0 - awakeEase) * mWx(m, 34.0)
    let xRight = work.maxX - mWx(m, 26.0) - slideDx
    let minLeft = dialCx + dialR * 1.12
    let colW = dMax(mWx(m, 118.0), xRight - minLeft)

    // 1. Top-Right Clock (Recommended must-show)
    let topY = work.minY + mHy(m, 32.0)
    canvas.drawText(
        text: snapshotClockText(s),
        x: xRight,
        y: topY,
        size: mSp(m, 28.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(lfaPalette.textPrimary, 0.96 * aClock),
        align: DashTextAlign.right,
        monoDigits: true
    )

    // 2. Output Power (W) + Computed Bus Current (I = P / U)
    let isCompactNav = navEase > 0.35
    let pwrPt = dLerp(mSp(m, 40.0), mSp(m, 31.0), navEase)
    let unitPt = pwrPt * 0.54
    let curPt = dLerp(mSp(m, 31.0), mSp(m, 25.0), navEase)

    // Safe I = P / U bus current calculation (only when voltage >= 10V and power present)
    var hasCurrent = false
    var currentAmps = 0.0
    if hasPower {
        if let volts = ctx.battery.voltageVolts {
            if volts >= 10.0 {
                hasCurrent = true
                currentAmps = smoothWatts / volts
            }
        }
    }

    let midY = dialCy - mHy(m, 4.0)
    let headerText: String
    if !hasPower {
        headerText = "LONG-G"
    } else if smoothWatts < -40.0 {
        headerText = "REGEN"
    } else {
        headerText = "OUTPUT"
    }

    let pwrNumY = hasCurrent ? (midY - mHy(m, 14.0)) : (midY + mHy(m, 12.0))
    canvas.drawText(
        text: headerText,
        x: xRight,
        y: pwrNumY - pwrPt * 1.05,
        size: mSp(m, 13.0),
        weight: DashFontWeight.bold,
        color: withAlpha(lfaPalette.textMuted, 0.95 * aPower),
        align: DashTextAlign.right,
        kern: 1.2
    )

    // Primary luminous power readout (brighter than current for clear hierarchy)
    let mainNumText: String
    let mainUnitText: String
    if hasPower {
        mainNumText = "\(roundInt(smoothWatts))"
        mainUnitText = "W"
    } else {
        mainNumText = fmtSigned2(smoothG)
        mainUnitText = "G"
    }
    let unitOffset = mWx(m, isCompactNav ? 24.0 : 30.0)
    let brightMainCol = lightenColor(accent, 0.18)
    canvas.drawText(
        text: mainUnitText,
        x: xRight,
        y: pwrNumY,
        size: unitPt,
        weight: DashFontWeight.bold,
        color: withAlpha(accent, 0.85 * aPower),
        align: DashTextAlign.right
    )
    canvas.drawText(
        text: mainNumText,
        x: xRight - unitOffset,
        y: pwrNumY,
        size: pwrPt,
        weight: DashFontWeight.heavy,
        color: withAlpha(brightMainCol, aPower),
        align: DashTextAlign.right,
        monoDigits: true
    )

    if hasCurrent {
        // Tapered horizontal glow divider
        let divY = midY + mHy(m, 6.0)
        let divW = dMin(colW, mWx(m, 176.0))
        canvas.fillLinearGradient(
            rect: DashRect(x: xRight - divW, y: divY, width: divW, height: mLine(m, 1.5)),
            x1: xRight - divW, y1: divY, x2: xRight, y2: divY,
            colors: [withAlpha(accent, 0.0), withAlpha(accent, 0.55 * aPower), withAlpha(accent, 0.20 * aPower)],
            locations: [0.0, 0.65, 1.0]
        )

        // Secondary bus current readout (half-step softer tone for crisp visual hierarchy)
        let curCol = mixColor(lfaPalette.textSecondary, accent, 0.52)
        let curNumText = fmt1(currentAmps)
        let curY = divY + mHy(m, 38.0)
        canvas.drawText(
            text: "A",
            x: xRight,
            y: curY,
            size: curPt * 0.60,
            weight: DashFontWeight.bold,
            color: withAlpha(curCol, 0.82 * aPower),
            align: DashTextAlign.right
        )
        canvas.drawText(
            text: curNumText,
            x: xRight - mWx(m, isCompactNav ? 20.0 : 25.0),
            y: curY,
            size: curPt,
            weight: DashFontWeight.bold,
            color: withAlpha(curCol, 0.96 * aPower),
            align: DashTextAlign.right,
            monoDigits: true
        )
    }

    // 3. Bottom-Right Peak Power & Max Speed (fades cleanly when nav compresses right wing)
    let footAlpha = awakeEase * aFootScale * (1.0 - navEase * 0.85)
    if footAlpha > 0.04 {
        let footY = work.maxY - tpmsReserveH - mHy(m, 18.0)
        let footText: String
        if hasPower {
            footText = "PK \(roundInt(s.peakPowerWatts))W · MAX \(roundInt(s.maxSpeedKmh))"
        } else {
            footText = "AVG \(fmt1(s.avgSpeedKmh)) · MAX \(roundInt(s.maxSpeedKmh))"
        }
        canvas.drawText(
            text: footText,
            x: xRight,
            y: footY,
            size: mSp(m, 17.0),
            weight: DashFontWeight.bold,
            color: withAlpha(lfaPalette.textSecondary, 0.90 * footAlpha),
            align: DashTextAlign.right,
            monoDigits: true
        )
    }
}


// MARK: - Dedicated Nitro Entry (Ignition Flash + Rim Plasma + Tank Energy Arc)

public func drawLfaClusterNitro(
    canvas: DashCanvas,
    ctx: NitroEffectContext
) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }

    let sp = ctx.screen
    let m = ctx.metrics
    let s = ctx.s
    let primary = lfaNitroPrimaryColor(ctx.scheme, ctx.fx.effectTime)
    let secondary = lfaNitroSecondaryColor(ctx.scheme, ctx.fx.effectTime)

    // 1. Brief Ignition Flash Pulse (zero obstruction of center digits)
    let flash = dClamp(ctx.fx.ignitionFlash, 0.0, 1.0)
    if flash > 0.02 {
        canvas.drawRadialGlow(
            cx: sp.width * 0.5,
            cy: sp.height * 0.5,
            radius: dMax(sp.width, sp.height) * 0.65,
            innerColor: withAlpha(lightenColor(primary, 0.55), 0.26 * flash),
            outerColor: withAlpha(primary, 0.0)
        )
    }

    // 2. Compute matching dial center for the bottom tank energy arc.
    //    Must mirror the main entry's AE5i geometry exactly (0.455 factor, +4px headroom).
    let navEase = smoothstep(ctx.reactiveFX.navMix)
    let workW = sp.width - sp.leftInset - sp.rightInset
    let workH = sp.height - sp.topInset - sp.bottomInset
    let hasTPMS = s.tirePressure.hasSamples
    let tpmsReserveH = hasTPMS ? mHy(m, 26.0) : 0.0

    let baseR = dMin((workH - tpmsReserveH) * 0.455, workW * 0.228)
    let dialR = dLerp(baseR, baseR * 0.90, navEase)
    let dialCx = dLerp(sp.leftInset + workW * 0.5, sp.leftInset + workW * 0.605, navEase)
    let dialCy = sp.topInset + (workH - tpmsReserveH) * 0.50 + mHy(m, 4.0)

    // 3. High-energy Plasma Arc Pulse on Mechanical Bezel Rim
    let pulse = 0.65 + 0.35 * dSin(ctx.fx.effectTime * 14.0)
    canvas.drawArc(
        cx: dialCx, cy: dialCy, radius: dialR * 1.022,
        startDeg: 0.0, endDeg: 360.0,
        color: withAlpha(primary, 0.48 * mix * pulse),
        lineWidth: mLine(m, 2.8),
        cap: DashLineCap.butt
    )

    // 4. Bottom-Sector Nitro Tank Energy Arc (with bright white leading tip)
    let tankFrac = dClamp(s.nitro.levelPercent / 100.0, 0.0, 1.0)
    let tankR = dialR * 0.875
    let tankStart = 122.0
    let tankEnd = 58.0
    // Track groove (bottom 64 deg span centered at 90 deg)
    canvas.drawArc(
        cx: dialCx, cy: dialCy, radius: tankR,
        startDeg: tankEnd, endDeg: tankStart,
        color: rgba(42.0, 48.0, 62.0, 0.78 * mix),
        lineWidth: mLine(m, 5.2),
        cap: DashLineCap.round
    )
    if tankFrac > 0.01 {
        let span = 64.0 * tankFrac
        let halfSpan = span * 0.5
        let a0 = 90.0 - halfSpan
        let a1 = 90.0 + halfSpan
        // Soft aura
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: tankR,
            startDeg: a0, endDeg: a1,
            color: withAlpha(secondary, 0.48 * mix),
            lineWidth: mLine(m, 8.6),
            cap: DashLineCap.round
        )
        // Core energy fill
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: tankR,
            startDeg: a0, endDeg: a1,
            color: withAlpha(lightenColor(primary, 0.42), 0.96 * mix),
            lineWidth: mLine(m, 4.6),
            cap: DashLineCap.round
        )
        // Bright white end-caps
        canvas.fillCircle(
            cx: lfaAngleX(dialCx, tankR, a0),
            cy: lfaAngleY(dialCy, tankR, a0),
            radius: mLine(m, 2.6),
            color: rgba(255.0, 255.0, 255.0, 0.95 * mix)
        )
        canvas.fillCircle(
            cx: lfaAngleX(dialCx, tankR, a1),
            cy: lfaAngleY(dialCy, tankR, a1),
            radius: mLine(m, 2.6),
            color: rgba(255.0, 255.0, 255.0, 0.95 * mix)
        )
    }
}
