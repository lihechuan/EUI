import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control

    property var items: []
    property int currentIndex: 0

    readonly property var currentItem: itemAt(currentIndex)

    signal activated(int index, var item)

    function itemAt(index) {
        return Array.isArray(items) && Number.isInteger(index) && index >= 0 && index < items.length
            ? items[index] : null
    }

    function select(index) {
        const item = itemAt(index)
        if (!enabled || !item || item.disabled)
            return false
        currentIndex = index
        activated(index, item)
        return true
    }

    function step(delta) {
        for (let i = 1; i <= tabs.count; ++i) {
            const index = (currentIndex + i * delta + tabs.count) % tabs.count
            if (select(index)) {
                tabs.itemAt(index).forceActiveFocus()
                return true
            }
        }
        return false
    }

    implicitHeight: 60
    implicitWidth: 360

    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)

    Row {
        anchors.fill: parent

        Repeater {
            id: tabs

            model: Array.isArray(control.items) ? control.items : []

            AbstractButton {
                id: button

                readonly property var option: modelData || ({})
                readonly property bool selected: index === control.currentIndex
                readonly property color ink: selected ? EPaletteManager.ThemePalette.fetchColorForStyle(EStyle.Primary)
                    : EPaletteManager.ThemePalette.textRegular(ETheme.dark)

                Accessible.name: text
                height: control.height
                opacity: enabled ? 1 : 0.4
                enabled: !!modelData && !option.disabled
                width: control.width / Math.max(1, tabs.count)
                text: String(option.label || (typeof modelData === "string" ? modelData : ""))
                background: Rectangle {
                    radius: 8
                    color: button.ink
                    opacity: button.down ? 0.2 : button.selected || button.activeFocus ? 0.1 : 0
                }
                contentItem: Item {
                    Column {
                        spacing: 3
                        anchors.centerIn: parent

                        EBadge {
                            width: 20
                            isDot: !!button.option.dot
                            height: icon.visible ? 20 : 0
                            anchors.horizontalCenter: parent.horizontalCenter
                            value: button.option.badge === undefined ? "" : button.option.badge

                            EIcon {
                                id: icon

                                color: button.ink
                                visible: iconSource > 0
                                anchors.centerIn: parent
                                iconSource: button.option.icon || 0
                            }
                        }
                        EText {
                            color: button.ink
                            text: button.text
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            font.bold: button.selected
                            textFormat: Text.PlainText
                            width: Math.max(0, button.width - 8)
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }

                onClicked: control.select(index)
            }
        }
    }
}
