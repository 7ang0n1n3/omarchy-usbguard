import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
    property string title: "No USB devices detected"
    property string message: "Connect a device, then refresh."
    spacing: Commons.Style.space(12)
    Label {
        Layout.alignment: Qt.AlignHCenter
        text: "󰕓"
        font.pixelSize: Commons.Style.font.displayLarge
        color: Commons.Color.muted
    }
    Label {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: parent.title
        font.pixelSize: Commons.Style.font.title
        wrapMode: Text.WordWrap
    }
    Label {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: parent.message
        color: Qt.alpha(Commons.Color.foreground, 0.65)
        wrapMode: Text.WordWrap
    }
}
