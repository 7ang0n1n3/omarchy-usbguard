import QtQuick
import qs.Commons as Commons

Rectangle {
    id: root
    property string status: "Unknown"
    readonly property color tint: status === "Allowed" ? Commons.Color.accent : status === "Rejected" ? Commons.Color.urgent : Commons.Color.foreground
    implicitWidth: label.implicitWidth + Commons.Style.space(16)
    implicitHeight: label.implicitHeight + Commons.Style.space(8)
    radius: Commons.Style.cornerRadius
    color: Qt.alpha(tint, 0.10)
    Label {
        id: label
        anchors.centerIn: parent
        text: root.status.toUpperCase()
        font.pixelSize: Commons.Style.font.caption
        color: root.tint
    }
}
