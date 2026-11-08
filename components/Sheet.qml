import QtQuick
import QtQuick.Controls as QQC
import qs.Commons as Commons
import qs.Ui as Ui

QQC.Popup {
    id: root
    parent: QQC.Overlay.overlay
    modal: true
    focus: true
    width: Math.min(parent.width - Commons.Style.space(32), Commons.Style.space(470))
    height: Math.min(implicitHeight, parent.height - Commons.Style.space(32))
    x: (parent.width - width) / 2
    y: (parent.height - height) / 2
    padding: Commons.Style.spacing.panelPadding
    closePolicy: QQC.Popup.CloseOnEscape | QQC.Popup.CloseOnPressOutside
    background: Ui.BorderSurface {
        color: Commons.Color.background
        radius: Commons.Style.cornerRadius
        borderSpec: Commons.Border.flat(Qt.alpha(Commons.Color.foreground, 0.22), 1)
    }
    QQC.Overlay.modal: Rectangle {
        color: Qt.alpha(Commons.Color.background, 0.76)
    }
    enter: Transition {
        NumberAnimation {
            property: "opacity"
            from: 0
            to: 1
            duration: 120
        }
    }
    exit: Transition {
        NumberAnimation {
            property: "opacity"
            from: 1
            to: 0
            duration: 80
        }
    }
}
