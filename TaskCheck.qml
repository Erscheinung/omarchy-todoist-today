import QtQuick
import qs.Commons

Item {
  id: root
  required property color ringColor
  signal clicked()

  width: Style.space(17)
  height: width
  Accessible.role: Accessible.Button
  Accessible.name: "Complete task"
  Accessible.onPressAction: root.clicked()

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    color: pointer.containsMouse ? Qt.alpha(root.ringColor, 0.18) : "transparent"
    border.color: root.ringColor
    border.width: Style.space(1)
    scale: pointer.pressed ? 0.82 : 1
    Behavior on scale {
      NumberAnimation { duration: Style.duration(150); easing.type: Easing.OutBack }
    }

    Text {
      anchors.centerIn: parent
      text: "✓"
      color: root.ringColor
      font.pixelSize: Style.space(12)
      opacity: pointer.containsMouse ? 1 : 0
      Behavior on opacity { NumberAnimation { duration: Style.duration(120) } }
    }
  }

  MouseArea {
    id: pointer
    anchors.fill: parent
    anchors.margins: -Style.space(5)
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
