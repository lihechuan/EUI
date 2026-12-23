import EUI 1.0
import QtQuick 2.15

Item {
    id: control

    property int pixelSize: 24
    property string formula: ""
    property color color: EPaletteManager.ThemePalette.textPrimary(ETheme.dark)
    property string fontFamily: Qt.fontFamilies().indexOf("Cambria Math") >= 0 ? "Cambria Math" : Qt.application.font.family

    readonly property bool valid: !errorString
    readonly property var result: parse(formula)
    readonly property string errorString: result.error || ""

    function parse(source) {
        const size = Math.max(6, Math.min(256, pixelSize))
        const symbols = {
            alpha: "α", beta: "β", gamma: "γ", delta: "δ", epsilon: "ϵ", theta: "θ", pi: "π",
            lambda: "λ", sigma: "σ", omega: "ω", mu: "μ", phi: "ϕ", Delta: "Δ", Omega: "Ω",
            sum: "∑", prod: "∏", int: "∫", infty: "∞", le: "≤", ge: "≥", leq: "≤", geq: "≥",
            neq: "≠", times: "×", div: "÷", cdot: "·", approx: "≈", pm: "±", to: "→",
            rightarrow: "→", partial: "∂", nabla: "∇", in: "∈", forall: "∀", exists: "∃",
            sin: "sin", cos: "cos", tan: "tan", lim: "lim", log: "log", ln: "ln", quad: "  ",
            zeta: "ζ", eta: "η", iota: "ι", kappa: "κ", nu: "ν", xi: "ξ", omicron: "ο", rho: "ρ", tau: "τ",
            upsilon: "υ", chi: "χ", psi: "ψ", Gamma: "Γ", Theta: "Θ", Lambda: "Λ", Xi: "Ξ", Pi: "Π",
            Sigma: "Σ", Upsilon: "Υ", Phi: "Φ", Psi: "Ψ", varepsilon: "ε", varphi: "φ", vartheta: "ϑ",
            iint: "∬", iiint: "∭", oint: "∮", mp: "∓", ne: "≠", sim: "∼", equiv: "≡", propto: "∝", perp: "⊥",
            parallel: "∥", circ: "∘", degree: "°", leftarrow: "←", leftrightarrow: "↔", Rightarrow: "⇒",
            Leftarrow: "⇐", Leftrightarrow: "⇔", mapsto: "↦", notin: "∉", subset: "⊂", subseteq: "⊆",
            supset: "⊃", supseteq: "⊇", emptyset: "∅", cup: "∪", cap: "∩", neg: "¬", land: "∧", lor: "∨",
            ldots: "…", cdots: "⋯", exp: "exp", max: "max", min: "min", det: "det", cot: "cot", sec: "sec",
            csc: "csc", arcsin: "arcsin", arccos: "arccos", arctan: "arctan", sinh: "sinh", cosh: "cosh",
            tanh: "tanh"
        }
        let at = 0
        function error() {
            throw new Error(ELocale.texts.EquationInvalid.arg(at + 1))
        }
        function glyph(text, em) {
            const width = metrics.advanceWidth(text) * em / 100
            return {width: width, ascent: em * 0.82, descent: em * 0.26,
                parts: [{x: 0, y: 0, text: text, size: em}]}
        }
        function add(base, child, x, y) {
            base.ascent = Math.max(base.ascent, child.ascent - y)
            base.descent = Math.max(base.descent, child.descent + y)
            base.width = Math.max(base.width, x + child.width)
            child.parts.forEach(function(part) {
                part.x += x
                part.y += y
                base.parts.push(part)
            })
        }
        function group(em, depth, index) {
            if (depth > 32 || source[at] !== (index ? "[" : "{"))
                error()
            ++at
            const item = sequence(em, depth + 1, index)
            if (source[at++] !== (index ? "]" : "}") || !item.parts.length)
                error()
            return item
        }
        function atom(em, depth) {
            if (depth > 32 || at >= source.length || /[\^_}]/.test(source[at]))
                error()
            if (source[at] === "{")
                return group(em, depth)
            if (source[at] !== "\\")
                return glyph(source[at++], em)
            ++at
            const match = /^[a-zA-Z]+/.exec(source.slice(at))
            if (!match) {
                if (at >= source.length || !"{}^_\\ %$&#".includes(source[at]))
                    error()
                return glyph(source[at++], em)
            }
            const command = match[0]
            at += command.length
            if (Object.prototype.hasOwnProperty.call(symbols, command))
                return glyph(symbols[command], em)
            if (command === "text") {
                const text = /^\{([^{}\\]+)\}/.exec(source.slice(at))
                if (!text)
                    error()
                at += text[0].length
                return glyph(text[1], em)
            }
            const box = {width: 0, ascent: 0, descent: 0, parts: []}
            if (command === "frac") {
                const a = group(Math.max(6, em * 0.84), depth)
                const b = group(Math.max(6, em * 0.84), depth)
                const width = Math.max(a.width, b.width) + em * 0.36
                add(box, a, (width - a.width) / 2, -a.descent - em * 0.4)
                add(box, b, (width - b.width) / 2, b.ascent - em * 0.1)
                box.parts.push({x: 0, y: -em * 0.25, line: width, size: em})
                box.width = width
                return box
            }
            if (["sqrt", "overline", "bar", "underline"].includes(command)) {
                const degree = command === "sqrt" && source[at] === "["
                    ? group(Math.max(6, em * 0.55), depth, true) : null
                const inner = group(em, depth)
                if (command === "sqrt") {
                    if (degree)
                        add(box, degree, 0, -inner.ascent * 0.6 - degree.descent)
                    const width = em * 0.72
                    const top = -inner.ascent - em * 0.08
                    box.parts.push({x: box.width, y: top, radical: width, height: inner.descent - top, size: em})
                    box.width += width
                }
                const start = box.width
                add(box, inner, start, 0)
                const y = command === "underline" ? inner.descent + em * 0.04 : -inner.ascent - em * 0.08
                box.parts.push({x: start, y: y, line: inner.width, size: em})
                box.ascent = Math.max(box.ascent, -y)
                box.descent = Math.max(box.descent, y + Math.max(1, em * 0.05))
                return box
            }
            error()
        }
        function sequence(em, depth, index) {
            const box = {width: 0, ascent: 0, descent: 0, parts: []}
            while (at < source.length && source[at] !== "}" && (!index || source[at] !== "]")) {
                const main = atom(em, depth)
                const start = main.width
                const ascent = main.ascent
                const descent = main.descent
                const seen = []
                while (at < source.length && (source[at] === "^" || source[at] === "_")) {
                    const op = source[at++]
                    if (seen.indexOf(op) >= 0)
                        error()
                    seen.push(op)
                    const child = atom(Math.max(6, em * 0.68), depth + 1)
                    add(main, child, start + em * 0.04, op === "^" ? -ascent * 0.72 : descent + em * 0.1)
                }
                add(box, main, box.width, 0)
            }
            return box
        }
        try {
            if (typeof source !== "string" || source.length > 4096)
                error()
            const root = sequence(size, 0)
            if (at !== source.length)
                error()
            return root
        } catch (e) {
            return {error: String(e.message)}
        }
    }

    Accessible.role: Accessible.StaticText
    Accessible.name: valid ? formula : errorString
    baselineOffset: valid ? result.ascent + 3 : pixelSize
    implicitWidth: valid ? Math.ceil(result.width) + 6 : errorLabel.implicitWidth
    implicitHeight: valid ? Math.ceil(result.ascent + result.descent) + 6 : errorLabel.implicitHeight

    FontMetrics {
        id: metrics

        font.pixelSize: 100
        font.family: control.fontFamily
    }
    Canvas {
        id: paper

        readonly property var inputs: [control.result, control.color, control.fontFamily, width, height]

        anchors.fill: parent
        visible: control.valid

        onInputsChanged: requestPaint()
        onVisibleChanged: requestPaint()
        onPaint: {
            if (!visible || !control.valid)
                return
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = control.color
            for (const part of control.result.parts) {
                const x = part.x + 3
                const y = part.y + control.baselineOffset
                if (part.radical !== undefined) {
                    const stroke = Math.max(1, part.size * 0.05)
                    const w = part.radical
                    const h = part.height
                    ctx.beginPath()
                    ctx.moveTo(x, y + h * 0.58)
                    ctx.lineTo(x + w * 0.23, y + h * 0.52)
                    ctx.lineTo(x + w * 0.5, y + h - stroke)
                    ctx.lineTo(x + w, y + stroke / 2)
                    ctx.lineTo(x + w + stroke, y + stroke / 2)
                    ctx.lineJoin = "round"
                    ctx.strokeStyle = control.color
                    ctx.lineWidth = stroke
                    ctx.stroke()
                } else if (part.line !== undefined) {
                    ctx.fillRect(x, y, part.line, Math.max(1, part.size * 0.05))
                } else {
                    ctx.font = Math.round(part.size) + "px \"" + control.fontFamily.replace(/"/g, "") + "\""
                    ctx.fillText(part.text, x, y)
                }
            }
        }
    }
    EText {
        id: errorLabel

        type: "danger"
        visible: !control.valid
        text: control.errorString
    }
}
