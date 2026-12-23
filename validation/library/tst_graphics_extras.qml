import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: root

    function test_equations() {
        const item = createTemporaryObject(equation, root)
        item.formula = "\\frac{x^2+1}{\\sqrt{a_1}}"
        verify(item.valid, item.errorString)
        verify(item.implicitHeight > item.pixelSize * 1.8)
        verify(item.result.parts.length >= 9)
        item.formula = "x_{2"
        verify(!item.valid)
        item.formula = "\\unknown{a}"
        verify(!item.valid)
        item.formula = "x^{a^2}+\\pi"
        verify(item.valid)
        wait(25)
    }

    function test_barcode() {
        const code = createTemporaryObject(barcode, root)
        verify(!code.valid)
        code.value = "400638133393"
        compare(code.digits, "4006381333931")
        compare(code.modules.length, 95)
        compare(code.modules.slice(0, 3), "101")
        compare(code.modules.slice(45, 50), "01010")
        code.value = "4006381333930"
        verify(!code.valid)
        code.value = "012345678901"
        compare(code.digits, "0123456789012")
        code.quietZone = 0
        compare(code.marginModules, 11)
        verify(!code.exportImage(""))
    }

    function test_signature() {
        const ink = createTemporaryObject(signature, root)
        verify(!ink.beginStroke(NaN, 5))
        verify(ink.beginStroke(10, 15))
        verify(!ink.beginStroke(1, 1))
        verify(ink.addPoint(100, 60))
        verify(ink.endStroke())
        verify(!ink.addPoint(4, 0))
        mousePress(ink, 15, 15)
        mouseMove(ink, 100, 60)
        mouseRelease(ink, 100, 60)
        compare(ink.strokeCount, 2)
        verify(ink.undo())
        compare(ink.strokeCount, 1)
        verify(ink.clear())
        verify(!ink.undo())
        verify(!ink.exportImage("empty.png"))
    }

    function test_barcodeFormats() {
        const code = createTemporaryObject(barcode, root)
        compare(code.format, "EAN-13")
        code.value = "9638507"
        verify(!code.valid)
        code.format = "EAN-8"
        compare(code.digits, "96385074")
        compare(code.modules.length, 67)
        compare(code.modules.slice(31, 36), "01010")
        compare(code.implicitWidth, 178)
        code.value = "96385074"
        verify(code.valid)
        code.value = "96385075"
        verify(!code.valid)
        code.value = "1234567x"
        verify(!code.valid)
        code.format = "UPC-A"
        code.value = "03600029145"
        compare(code.digits, "036000291452")
        compare(code.modules.length, 95)
        const upc = code.modules
        code.value = "036000291453"
        verify(!code.valid)
        code.value = "036000291452"
        verify(code.valid)
        code.format = "EAN-13"
        code.value = "0036000291452"
        compare(code.modules, upc)
        code.format = "unknown"
        verify(!code.valid)
        compare(code.modules, "")
    }

    function test_animation() {
        const player = createTemporaryObject(lottie, root, {autoPlay: false, loops: 1})
        verify(!player.play())
        player.animationData = "bad"
        verify(player.errorString.length > 0)
        player.animationData = {w: 120, h: 60, fr: 30, ip: 0, op: 30, layers: [{ty: 5}]}
        verify(!player.ready)
        const pos = {a: 1, k: [{t: 0, s: [20, 30]}, {t: 30, s: [100, 30]}]}
        player.animationData = {w: 120, h: 60, fr: 30, ip: 0, op: 30, layers: [{ty: 4,
            shapes: [{ty: "el", p: pos, s: {k: [26, 26]}}, {ty: "fl", c: {k: [1, 0.2, 0, 1]}}]}]}
        verify(player.ready, player.errorString)
        verify(player.seek(0.5))
        compare(player.duration, 1000)
        compare(player.sample(pos, player.frame, [0, 0])[0], 60)
        verify(!player.seek(1.1))
        verify(player.play())
        player.pause()
        verify(!player.playing)
        verify(player.seek(0.95))
        verify(player.play())
        tryCompare(player, "playing", false, 1000)
        compare(player.progress, 1)
        player.stop()
        compare(player.progress, 0)
    }

    function test_equationNotation() {
        const item = createTemporaryObject(equation, root)
        item.formula = "\\sqrt[3]{x^3}"
        verify(item.valid, item.errorString)
        const cubeWidth = item.implicitWidth
        compare(item.result.parts[0].text, "3")
        item.formula = "\\sqrt{x^3}"
        verify(cubeWidth > item.implicitWidth)
        item.formula = "\\sqrt[n+1]{\\frac{\\alpha}{\\Gamma}}"
        verify(item.valid, item.errorString)
        item.formula = "\\text{rate in m/s} = \\underline{x} \\Rightarrow \\bar{y}"
        verify(item.valid, item.errorString)
        compare(item.result.parts[0].text, "rate in m/s")
        compare(item.result.parts.filter(function(p) { return p.line !== undefined }).length, 2)
        item.formula = "\\xi \\notin A \\cup B, \\tau \\sim \\exp(\\rho) \\times 50\\%"
        verify(item.valid, item.errorString)
        for (const text of ["\\sqrt[]{x}", "\\sqrt[2{x}", "\\sqrt[3]", "\\sqrt[2}]{x}",
            "\\text{abc", "\\text{}", "\\underline{}", "\\bar", "x^2^3"]) {
            item.formula = text
            verify(!item.valid && item.errorString.length > 0, text)
        }
        item.formula = "\\sqrt[\\sqrt[2]{3}]{x}"
        verify(item.valid, item.errorString)
    }

    function test_animationLayers() {
        const player = createTemporaryObject(lottie, root, {width: 120, height: 60, autoPlay: false})
        const mask = {mode: "a", o: {k: 100}, pt: {k: {c: true, v: [[0, 0], [20, 0], [20, 24], [0, 24]]}}}
        const solid = {ty: 1, ind: 1, parent: 2, sw: 80, sh: 48, sc: "#ff0000", ks: {p: {k: [5, 4]}},
            hasMask: true, masksProperties: [mask]}
        const parentLayer = {ty: 3, ind: 2, parent: 0, ks: {p: {k: [5, 6]}}}
        const position = {a: 1, k: [{t: 0, s: [0, 0]}, {t: 30, s: [80, 0]}]}
        const carrier = {ty: 3, ind: 0, hd: true, ks: {p: position, o: {k: 0}}}
        const backdrop = {ty: 1, sw: 120, sh: 60, sc: "#0000ff"}
        function load(layers) {
            player.animationData = {w: 120, h: 60, fr: 30, ip: 0, op: 30, layers: layers}
        }
        load([solid, parentLayer, carrier, backdrop])
        verify(player.ready, player.errorString)
        verify(player.seek(0.5))
        const canvas = player.children[0]
        tryVerify(function() { return canvas.available })
        function pixel(x, y, channel) {
            return canvas.getContext("2d").getImageData(x, y, 1, 1).data[channel]
        }
        tryVerify(function() { return pixel(60, 20, 0) === 255 })
        compare(pixel(72, 20, 2), 255)
        compare(pixel(48, 20, 2), 255)
        compare(pixel(60, 36, 2), 255)
        for (const layers of [[solid], [parentLayer, parentLayer], [{ty: 3, ind: 2, parent: 2}],
            [{ty: 3, ind: 0, parent: 2}, parentLayer], [{ty: 4, shapes: [], hasMask: true}],
            [{ty: 4, shapes: [], masksProperties: [{mode: "s", pt: mask.pt}]}],
            [{ty: 4, shapes: [], masksProperties: [{mode: "a", pt: {k: {v: [[]]}}}]}]]) {
            load(layers)
            verify(!player.ready && !player.playing && player.errorString.length > 0)
        }
        load([solid, carrier, parentLayer])
        verify(player.ready && !player.errorString)
    }

    width: 800
    height: 600
    visible: true
    when: windowShown
    name: "GraphicsExtras"

    Component {
        id: barcode

        EBarcode {}
    }
    Component {
        id: signature

        ESignature {}
    }
    Component {
        id: equation

        EEquation {}
    }
    Component {
        id: lottie

        ELottie {}
    }
}
