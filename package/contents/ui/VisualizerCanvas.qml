import QtQuick
import org.kde.kirigami as Kirigami

Canvas {
    id: canvas

    property int visualStyle: 2
    property int colorMode: 0
    property string primaryColor: "#00e5ff"
    property string secondaryColor: "#b388ff"
    property int barSpacing: 3
    property bool showPeaks: true
    property bool connected: false

    property var smoothVals: []
    property var peakVals: []
    property bool hasEnergy: false
    property double lastFrameTime: 0

    function pushFrame(rawVals) {
        if (!rawVals || rawVals.length === 0) return
        lastFrameTime = Date.now()

        if (smoothVals.length !== rawVals.length) {
            smoothVals = new Array(rawVals.length).fill(0)
            peakVals = new Array(rawVals.length).fill(0)
        }

        let maxVal = 0
        for (let i = 0; i < rawVals.length; i++) {
            const target = Math.max(0, Math.min(1, rawVals[i]))
            const prev = smoothVals[i]
            const factor = target > prev ? 0.65 : 0.28
            const next = prev + (target - prev) * factor
            smoothVals[i] = next < 0.002 ? 0 : next

            if (smoothVals[i] >= peakVals[i]) {
                peakVals[i] = smoothVals[i]
            } else {
                peakVals[i] = Math.max(0, peakVals[i] - 0.014)
            }

            if (smoothVals[i] > maxVal) maxVal = smoothVals[i]
            if (peakVals[i] > maxVal) maxVal = peakVals[i]
        }

        const activeNow = maxVal > 0.002
        if (activeNow || hasEnergy) {
            hasEnergy = activeNow
            canvas.requestPaint()
        }
    }

    // Smoothly decays bars to zero when CAVA enters sleep_timer silence mode
    Timer {
        interval: 33
        repeat: true
        running: canvas.hasEnergy
        onTriggered: {
            if (Date.now() - canvas.lastFrameTime > 180) {
                const zeros = new Array(canvas.smoothVals.length).fill(0)
                canvas.pushFrame(zeros)
            }
        }
    }

    onVisualStyleChanged: requestPaint()
    onColorModeChanged: requestPaint()
    onPrimaryColorChanged: requestPaint()
    onSecondaryColorChanged: requestPaint()
    onBarSpacingChanged: requestPaint()
    onShowPeaksChanged: requestPaint()
    onConnectedChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function paletteColors() {
        if (colorMode === 0) {
            return { low: "#9e9e9e", high: "#ffffff", glow: "rgba(255,255,255,0.22)" }
        } else if (colorMode === 1) {
            const accent = Kirigami.Theme.highlightColor.toString()
            const fg = Kirigami.Theme.textColor.toString()
            return { low: accent, high: fg, glow: "rgba(180,180,180,0.2)" }
        } else if (colorMode === 2) {
            return { low: "#00e5ff", high: "#b388ff", glow: "rgba(0,229,255,0.25)" }
        }
        return {
            low: primaryColor || "#00e5ff",
            high: secondaryColor || "#b388ff",
            glow: "rgba(255,255,255,0.2)"
        }
    }

    function roundedRectPath(ctx, x, y, w, h, r) {
        const radius = Math.min(r, w / 2, h / 2)
        if (radius <= 0) {
            ctx.rect(x, y, w, h)
            return
        }
        ctx.beginPath()
        ctx.moveTo(x + radius, y)
        ctx.lineTo(x + w - radius, y)
        ctx.arcTo(x + w, y, x + w, y + radius, radius)
        ctx.lineTo(x + w, y + h - radius)
        ctx.arcTo(x + w, y + h, x + w - radius, y + h, radius)
        ctx.lineTo(x + radius, y + h)
        ctx.arcTo(x, y + h, x, y + h - radius, radius)
        ctx.lineTo(x, y + radius)
        ctx.arcTo(x, y, x + radius, y, radius)
        ctx.closePath()
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        if (width <= 2 || height <= 2) return

        const pal = paletteColors()

        if (!connected) {
            ctx.fillStyle = pal.low
            ctx.globalAlpha = 0.55
            ctx.font = "11px sans-serif"
            ctx.textAlign = "center"
            ctx.textBaseline = "middle"
            ctx.fillText("Waiting for glavakurve-bridge...", width / 2, height / 2)
            ctx.globalAlpha = 1.0
            return
        }

        const n = smoothVals.length
        if (n === 0) return

        const padX = 4
        const padY = 4
        const drawW = Math.max(1, width - padX * 2)
        const drawH = Math.max(1, height - padY * 2)

        const vGrad = ctx.createLinearGradient(0, height - padY, 0, padY)
        vGrad.addColorStop(0, pal.low)
        vGrad.addColorStop(1, pal.high)

        // Mode 0: GLava Classic Bars + Peak Caps
        if (visualStyle === 0) {
            const totalGap = barSpacing * (n - 1)
            const barW = Math.max(2, (drawW - totalGap) / n)
            const radius = Math.min(4, barW / 2)

            for (let i = 0; i < n; i++) {
                const x = padX + i * (barW + barSpacing)
                const h = Math.max(2, smoothVals[i] * drawH)
                const y = height - padY - h

                ctx.fillStyle = vGrad
                roundedRectPath(ctx, x, y, barW, h, radius)
                ctx.fill()

                if (showPeaks && peakVals[i] > 0.02) {
                    const py = height - padY - peakVals[i] * drawH - 3
                    ctx.fillStyle = pal.high
                    ctx.fillRect(x, Math.max(padY, py), barW, 2)
                }
            }
            return
        }

        // Mode 1: Mirrored Centered Bars
        if (visualStyle === 1) {
            const totalGap = barSpacing * (n - 1)
            const barW = Math.max(2, (drawW - totalGap) / n)
            const radius = Math.min(4, barW / 2)
            const midY = height / 2
            const halfH = drawH / 2

            const mGrad = ctx.createLinearGradient(0, padY, 0, height - padY)
            mGrad.addColorStop(0, pal.high)
            mGrad.addColorStop(0.5, pal.low)
            mGrad.addColorStop(1, pal.high)

            ctx.fillStyle = mGrad
            for (let i = 0; i < n; i++) {
                const x = padX + i * (barW + barSpacing)
                const h = Math.max(2, smoothVals[i] * halfH)
                roundedRectPath(ctx, x, midY - h, barW, h * 2, radius)
                ctx.fill()
            }
            return
        }

        // Mode 2: Kurve Smooth Bezier Wave
        if (visualStyle === 2) {
            const stepX = n > 1 ? drawW / (n - 1) : drawW
            const pts = []
            for (let i = 0; i < n; i++) {
                pts.push({
                    x: padX + i * stepX,
                    y: height - padY - smoothVals[i] * (drawH * 0.92)
                })
            }

            ctx.beginPath()
            ctx.moveTo(padX, height - padY)
            ctx.lineTo(pts[0].x, pts[0].y)
            for (let i = 0; i < pts.length - 1; i++) {
                const xc = (pts[i].x + pts[i + 1].x) / 2
                const yc = (pts[i].y + pts[i + 1].y) / 2
                ctx.quadraticCurveTo(pts[i].x, pts[i].y, xc, yc)
            }
            ctx.lineTo(pts[pts.length - 1].x, pts[pts.length - 1].y)
            ctx.lineTo(padX + drawW, height - padY)
            ctx.closePath()

            const fillGrad = ctx.createLinearGradient(0, padY, 0, height - padY)
            fillGrad.addColorStop(0, pal.high)
            fillGrad.addColorStop(0.65, pal.low)
            fillGrad.addColorStop(1, "rgba(0,0,0,0)")
            ctx.globalAlpha = 0.55
            ctx.fillStyle = fillGrad
            ctx.fill()

            ctx.globalAlpha = 1.0
            ctx.beginPath()
            ctx.moveTo(pts[0].x, pts[0].y)
            for (let i = 0; i < pts.length - 1; i++) {
                const xc = (pts[i].x + pts[i + 1].x) / 2
                const yc = (pts[i].y + pts[i + 1].y) / 2
                ctx.quadraticCurveTo(pts[i].x, pts[i].y, xc, yc)
            }
            ctx.lineTo(pts[pts.length - 1].x, pts[pts.length - 1].y)
            ctx.strokeStyle = pal.high
            ctx.lineWidth = 2.2
            ctx.stroke()
            return
        }

        // Mode 3: GLava Radial Circular Spectrum
        if (visualStyle === 3) {
            const cx = width / 2
            const cy = height / 2
            const minDim = Math.min(drawW, drawH)
            const bass = (smoothVals[0] + (smoothVals[1] || 0) + (smoothVals[2] || 0)) / 3
            const baseR = minDim * 0.22 + bass * (minDim * 0.04)
            const maxLen = minDim * 0.24

            // Subtle inner ring
            ctx.beginPath()
            ctx.arc(cx, cy, baseR, 0, Math.PI * 2)
            ctx.strokeStyle = pal.low
            ctx.globalAlpha = 0.5
            ctx.lineWidth = 1.8
            ctx.stroke()
            ctx.globalAlpha = 1.0

            // Draw mirrored full-circle radial spokes
            const totalSpokes = n * 2
            const lineW = Math.max(1.5, (2 * Math.PI * baseR) / totalSpokes - 1.5)
            ctx.lineCap = "round"
            ctx.lineWidth = lineW

            for (let i = 0; i < totalSpokes; i++) {
                const idx = i < n ? i : (totalSpokes - 1 - i)
                const val = smoothVals[idx]
                const angle = (i / totalSpokes) * Math.PI * 2 - Math.PI / 2
                const r1 = baseR + 3
                const r2 = r1 + Math.max(2, val * maxLen)

                const x1 = cx + Math.cos(angle) * r1
                const y1 = cy + Math.sin(angle) * r1
                const x2 = cx + Math.cos(angle) * r2
                const y2 = cy + Math.sin(angle) * r2

                const rGrad = ctx.createLinearGradient(x1, y1, x2, y2)
                rGrad.addColorStop(0, pal.low)
                rGrad.addColorStop(1, pal.high)
                ctx.strokeStyle = rGrad

                ctx.beginPath()
                ctx.moveTo(x1, y1)
                ctx.lineTo(x2, y2)
                ctx.stroke()
            }
            return
        }

        // Mode 4: GLava Polygonal Spectrum Graph
        if (visualStyle === 4) {
            const stepX = n > 1 ? drawW / (n - 1) : drawW
            ctx.beginPath()
            ctx.moveTo(padX, height - padY)
            for (let i = 0; i < n; i++) {
                const x = padX + i * stepX
                const y = height - padY - smoothVals[i] * drawH
                ctx.lineTo(x, y)
            }
            ctx.lineTo(padX + drawW, height - padY)
            ctx.closePath()

            ctx.globalAlpha = 0.35
            ctx.fillStyle = vGrad
            ctx.fill()

            ctx.globalAlpha = 1.0
            ctx.beginPath()
            for (let i = 0; i < n; i++) {
                const x = padX + i * stepX
                const y = height - padY - smoothVals[i] * drawH
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.strokeStyle = pal.high
            ctx.lineWidth = 2
            ctx.stroke()
        }
    }
}
