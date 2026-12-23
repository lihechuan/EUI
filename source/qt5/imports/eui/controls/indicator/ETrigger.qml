import EUI 1.0
import QtQuick 2.15
import QtQuick.Controls 2.15

EPopover {
    id: triggerPopup

    property alias target: triggerPopup.reference
    property alias popupDelegate: triggerPopup.contentComponent

    padding: 0
    showArrow: false
    persistent: false
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
    fallbackPlacements: [EPlacement.Top, EPlacement.Right, EPlacement.Left, EPlacement.Bottom]
}
