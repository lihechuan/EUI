import EUI 1.0
import "../config/EControlConfig.js" as EControlConfig
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: control
    default property alias content: layout.data

    property int spacing: -1
    property bool exclusive: false
    property int orientation: Qt.Horizontal
    property int size: EControlConfig.sizeFor(control)

    readonly property bool euiConfigProvider: true
    readonly property alias contentChildren: layout.children
    readonly property alias checkedButton: group.checkedButton

    signal clicked(var button)

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    Grid {
        id: layout

        spacing: control.spacing
        columns: control.orientation === Qt.Vertical ? 1 : Math.max(1, children.length)
    }
    ButtonGroup {
        id: group

        exclusive: control.exclusive
        buttons: Array.prototype.filter.call(layout.children, function(item) {
            return item && "checkable" in item && "clicked" in item
        })

        onClicked: function(button) {
            control.clicked(button)
        }
    }
}
