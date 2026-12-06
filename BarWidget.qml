import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "." as Plugin

BarWidget {
  id: root
  moduleName: "io.github.erscheinung.todoist-today"

  readonly property bool opened: taskPanel.opened
  readonly property bool popoutSwitchClosing: taskPanel.popoutSwitchClosing
  readonly property int taskCount: taskPanel.taskCount
  readonly property var barTask: taskPanel.barTask
  readonly property bool hasError: taskPanel.hasError

  function open() { taskPanel.open() }
  function close() { taskPanel.close() }
  function toggle() { taskPanel.toggle() }
  function refresh() { taskPanel.refresh() }
  function closeForPopoutSwitch() { taskPanel.closeForPopoutSwitch() }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Plugin.Panel {
    id: taskPanel
    bar: root.bar
    settings: root.settings
    anchorItem: button
    hostWidget: root
    visible: false
  }

  IpcHandler {
    target: root.moduleName
    function refresh(): void { root.refresh() }
    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
  }

  function truncatedTask(text) {
    var value = String(text || "")
    return value.length > 24 ? value.slice(0, 23) + "…" : value
  }

  WidgetButton {
    id: button
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    fixedWidth: root.vertical ? root.barSize : barContent.implicitWidth + Style.space(17)
    fixedHeight: root.vertical ? root.barSize : -1
    active: root.hasError
    // The shared Omarchy tooltip renders this string through a PlainText Text
    // sink. Keep the task handoff as text and never route it through rich text.
    tooltipText: root.hasError
      ? "Todoist could not refresh · middle-click to retry"
      : (root.barTask ? String(root.barTask.content || "") : root.taskCount + (root.taskCount === 1 ? " task today" : " tasks today"))

    Row {
      id: barContent
      anchors.centerIn: parent
      scale: button.pressScale
      spacing: Style.space(6)

      Image {
        width: root.vertical ? Math.min(Style.space(16), root.barSize) : Style.space(16)
        height: width
        anchors.verticalCenter: parent.verticalCenter
        source: Qt.resolvedUrl("assets/todoist.png")
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        // Task content is Todoist-controlled; keep the bar label plain text.
        visible: !root.vertical
        textFormat: Text.PlainText
        text: root.taskCount + (root.barTask ? " · " + root.truncatedTask(root.barTask.content) : "")
        color: button.active ? button.activeColor : button.foreground
        font.family: button.fontFamily
        font.pixelSize: button.fontSize
        renderType: Text.NativeRendering
      }
    }

    onPressed: function(b) {
      if (b === Qt.MiddleButton) root.refresh()
      else if (b === Qt.RightButton && root.bar) root.bar.run("xdg-open https://todoist.com/app/today")
      else root.toggle()
    }
  }
}
