import EUI 1.0
import QtQuick 2.15
import QtQml 2.15

Text {
    id: control

    property string type: ""
    property int lineClamp: 0
    property real gradientAngle: 0
    property bool truncated: false
    property var gradientColors: []
    property int size: EStyle.Medium

    wrapMode: lineClamp > 0 ? Text.Wrap : Text.NoWrap
    maximumLineCount: lineClamp > 0 ? lineClamp : 2147483647
    font.pixelSize: EDefaultConfig.controlFontPixelSize(size)
    elide: truncated || lineClamp > 0 ? Text.ElideRight : Text.ElideNone
    color: type.length ? EPaletteManager.ThemePalette.fetchColorForStyle(
        type === "primary" ? EStyle.Primary
            : type === "success" ? EStyle.Success
            : type === "warning" ? EStyle.Warning
            : type === "danger" ? EStyle.Danger
            : EStyle.Info
    ) : EPaletteManager.ThemePalette.textPrimary(ETheme.dark)

    Loader {
        id: gradientLayer

        anchors.fill: parent
        active: Array.isArray(control.gradientColors) && control.gradientColors.length >= 2
            && control.text.length > 0 && control.lineCount === 1 && control.contentWidth <= width + 1
            && (control.textFormat === Text.PlainText
                || control.textFormat === Text.AutoText && control.text.indexOf("<") < 0)
        sourceComponent: Canvas {
            id: paint

            readonly property var colors: control.gradientColors
            readonly property var inputs: [metrics.elidedText, control.font, control.baselineOffset,
                control.contentHeight, control.leftPadding, control.rightPadding,
                control.effectiveHorizontalAlignment, control.gradientAngle, colors, width, height]

            onInputsChanged: requestPaint()
            onPaint: {
                if (!available || !width || !height || !colors || colors.length < 2)
                    return
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                const f = control.font
                ctx.font = (f.italic ? "italic " : "") + (f.bold ? "bold " : "")
                    + Math.max(1, f.pixelSize) + "px \"" + f.family.replace(/"/g, "") + "\""
                const alignment = control.effectiveHorizontalAlignment
                const textWidth = ctx.measureText(metrics.elidedText).width
                const span = width - control.leftPadding - control.rightPadding - textWidth
                const x = control.leftPadding + (alignment === Text.AlignRight ? span
                    : alignment === Text.AlignHCenter ? span / 2 : 0)
                const rad = control.gradientAngle * Math.PI / 180
                const dx = Math.cos(rad)
                const dy = Math.sin(rad)
                const length = (Math.abs(dx) * textWidth + Math.abs(dy) * control.contentHeight) / 2
                const cx = x + textWidth / 2
                const cy = control.baselineOffset - control.contentHeight * 0.34
                const gradient = ctx.createLinearGradient(cx - length * dx, cy - length * dy,
                    cx + length * dx, cy + length * dy)
                for (let i = 0; i < colors.length; ++i)
                    gradient.addColorStop(i / (colors.length - 1), colors[i])
                ctx.fillStyle = gradient
                ctx.fillText(metrics.elidedText, x, control.baselineOffset)
            }

            TextMetrics {
                id: metrics

                font: control.font
                text: control.text
                elide: control.elide
                elideWidth: Math.max(0, paint.width - control.leftPadding - control.rightPadding)
            }
        }
    }
    Binding {
        target: control
        property: "color"
        value: "transparent"
        restoreMode: Binding.RestoreBindingOrValue
        when: gradientLayer.active && gradientLayer.item !== null && gradientLayer.item.available
    }
}
