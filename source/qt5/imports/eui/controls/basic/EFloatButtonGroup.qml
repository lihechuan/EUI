import EUI 1.0
import QtQuick 2.15
import QtQml 2.15

Item {
    id: control
    default property alias content: menu.content

    property real gap: 8
    property bool arc: false
    property bool open: false
    property real arcRadius: 96
    property real spanAngle: 90
    property string tooltip: ""
    property string trigger: ""
    property real buttonSize: 48
    property real startAngle: -180
    property string shape: "circle"
    property string placement: "top"
    property int closeIcon: EIcons.XMARK
    property int iconSource: EIcons.PLUS

    readonly property alias triggerButton: button
    readonly property bool menuMode: trigger === "click" || trigger === "hover"
    readonly property bool horizontal: placement === "left" || placement === "right"

    signal changed(bool opened)

    function close() {
        open = false
    }

    function toggle() {
        if (!enabled || !menuMode)
            return false

        open = !open
        return true
    }

    function arcPosition(index, count) {
        const sweep = Math.max(-360, Math.min(360, spanAngle))
        const steps = Math.abs(sweep) === 360 ? count : count - 1
        const angle = (startAngle + (steps > 0 ? sweep * index / steps : sweep / 2)) * Math.PI / 180
        const radius = Math.max(0, arcRadius)
        return Qt.point(buttonSize / 2 + radius * Math.cos(angle), buttonSize / 2 + radius * Math.sin(angle))
    }

    z: 100
    implicitWidth: menuMode ? buttonSize : menu.implicitWidth
    implicitHeight: menuMode ? buttonSize : menu.implicitHeight

    onOpenChanged: changed(open)
    onEnabledChanged: {
        if (!enabled)
            close()
    }
    Keys.onEscapePressed: function(event) {
        close()
        event.accepted = true
    }

    MouseArea {
        id: hoverArea

        acceptedButtons: Qt.NoButton
        hoverEnabled: control.trigger === "hover"
        x: Math.min(0, menu.visible ? menu.x : 0)
        y: Math.min(0, menu.visible ? menu.y : 0)
        width: Math.max(control.width, menu.visible ? menu.x + menu.width : 0) - x
        height: Math.max(control.height, menu.visible ? menu.y + menu.height : 0) - y

        onContainsMouseChanged: {
            if (control.enabled && control.trigger === "hover") {
                if (containsMouse) {
                    hoverClose.stop()
                    control.open = true
                } else {
                    hoverClose.restart()
                }
            }
        }

        Item {
            x: -hoverArea.x
            y: -hoverArea.y

            EFlex {
                id: menu

                readonly property real arcInset: Math.max(0, control.arcRadius)
                readonly property var radialItems: Array.prototype.filter.call(contentChildren, function(item) {
                    return item && item.visible
                })

                gap: control.gap
                autoLayout: !control.arc
                visible: !control.menuMode || control.open
                orientation: control.horizontal ? "horizontal" : "vertical"
                width: control.arc ? arcInset * 2 + control.buttonSize : implicitWidth
                height: control.arc ? arcInset * 2 + control.buttonSize : implicitHeight
                x: control.arc ? -arcInset : !control.menuMode ? 0
                    : control.placement === "left" ? -width - control.gap
                    : control.placement === "right" ? control.buttonSize + control.gap
                    : 0
                y: control.arc ? -arcInset : !control.menuMode ? 0
                    : control.placement === "bottom" ? control.buttonSize + control.gap
                    : control.placement === "top" ? -height - control.gap
                    : 0
            }
            Repeater {
                model: menu.contentChildren

                Item {
                    id: slot

                    readonly property point center: control.arcPosition(menu.radialItems.indexOf(modelData),
                        menu.radialItems.length)

                    Binding {
                        property: "x"
                        target: modelData
                        when: control.arc && !!modelData
                        restoreMode: Binding.RestoreBindingOrValue
                        value: modelData ? menu.arcInset + slot.center.x - modelData.width / 2 : 0
                    }
                    Binding {
                        property: "y"
                        target: modelData
                        when: control.arc && !!modelData
                        restoreMode: Binding.RestoreBindingOrValue
                        value: modelData ? menu.arcInset + slot.center.y - modelData.height / 2 : 0
                    }
                    Binding {
                        property: "shape"
                        target: modelData
                        value: control.shape
                        restoreMode: Binding.RestoreBindingOrValue
                        when: modelData && modelData.shape !== undefined
                    }
                }
            }
            EFloatButton {
                id: button

                shape: control.shape
                tooltip: control.tooltip
                visible: control.menuMode
                width: control.buttonSize
                height: control.buttonSize
                iconSource: control.open ? control.closeIcon : control.iconSource

                onClicked: control.toggle()
            }
        }
    }
    Timer {
        id: hoverClose

        interval: 120

        onTriggered: {
            if (control.trigger === "hover" && !hoverArea.containsMouse)
                control.close()
        }
    }
}
