import QtQuick
import QtQuick.Controls as Controls
import qs.Commons

Column {
  id: picker

  required property var model
  required property string label
  property string textRole: ""
  property string placeholder: "Select"
  property int currentIndex: 0
  property bool expanded: false
  signal toggleRequested()
  signal activated(int index)

  spacing: Style.space(4)

  function optionLabel(index) {
    const option = model[index]
    if (option === undefined) return placeholder
    return textRole ? option[textRole] : option
  }

  Controls.Button {
    width: parent.width
    text: picker.optionLabel(picker.currentIndex) + (picker.expanded ? "  ▴" : "  ▾")
    Accessible.name: picker.label + ": " + picker.optionLabel(picker.currentIndex)
    onClicked: picker.toggleRequested()
  }

  Controls.ScrollView {
    width: parent.width
    height: visible ? Math.min(Style.space(192), optionList.contentHeight + 2) : 0
    visible: picker.expanded
    clip: true
    contentWidth: availableWidth
    Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff
    Controls.ScrollBar.vertical.policy: Controls.ScrollBar.AsNeeded

    ListView {
      id: optionList
      model: picker.expanded ? picker.model : null
      currentIndex: picker.currentIndex
      reuseItems: true
      boundsBehavior: Flickable.StopAtBounds

      delegate: Controls.ItemDelegate {
        required property int index
        required property var modelData
        width: optionList.width
        height: Style.space(30)
        text: picker.textRole ? modelData[picker.textRole] : modelData
        highlighted: index === picker.currentIndex
        onClicked: picker.activated(index)
      }
    }
  }
}
