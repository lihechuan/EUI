import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Control {
    id: control

    property int minimumSize: 6
    property int maximumSize: 144
    property string sample: "Aa Bb Cc 123"
    property var families: Qt.fontFamilies()
    property font value: Qt.font({family: EDefaultConfig.secondaryFontFamily, pointSize: 12})

    readonly property alias preview: sampleText
    readonly property alias familyPicker: family
    readonly property var weights: [Font.Light, Font.Normal, Font.DemiBold, Font.Bold, Font.Black]

    signal picked(font value)

    function choose(name, points, weight, italic) {
        if (!enabled || !Array.isArray(families) || families.indexOf(name) < 0
            || !Number.isInteger(points) || points < Math.max(1, minimumSize)
            || points > maximumSize || weights.indexOf(weight) < 0)
            return false
        value = Qt.font({family: name, pointSize: points, weight: weight, italic: !!italic})
        picked(value)
        return true
    }

    implicitWidth: 480
    implicitHeight: body.implicitHeight
    contentItem: Column {
        id: body

        spacing: 10

        Flow {
            spacing: 6
            width: parent.width

            ESelect {
                id: family

                filterable: true
                model: control.families
                value: control.value.family
                width: Math.max(120, parent.width - 268)

                onChanged: function(value) {
                    control.choose(value, points.value, control.value.weight, control.value.italic)
                }
            }
            ESpinBox {
                id: points

                width: 106
                from: Math.max(1, control.minimumSize)
                to: Math.max(from, control.maximumSize)
                value: Math.round(control.value.pointSize)

                onValueModified: control.choose(control.value.family, value, control.value.weight, control.value.italic)
            }
            ESelect {
                width: 100
                currentIndex: control.weights.indexOf(control.value.weight)
                model: [ELocale.texts.FontLight, ELocale.texts.FontNormal, ELocale.texts.FontDemiBold,
                    ELocale.texts.FontBold, ELocale.texts.FontBlack]

                onActivated: function(index) {
                    control.choose(control.value.family, points.value, control.weights[index], control.value.italic)
                }
            }
            EButton {
                text: "I"
                width: 38
                checkable: true
                font.italic: true
                checked: control.value.italic
                Accessible.name: ELocale.texts.FontItalic

                onClicked: control.choose(control.value.family, points.value, control.value.weight, checked)
            }
        }
        EText {
            id: sampleText

            font: control.value
            width: parent.width
            wrapMode: Text.Wrap
            text: control.sample
            textFormat: Text.PlainText
        }
    }
}
