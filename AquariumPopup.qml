import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

PanelWindow {
  id: popup

  required property Item anchorItem
  required property QtObject bar
  required property Component content
  property bool open: false
  property bool contentRequested: false

  readonly property var anchorWindow: anchorItem ? anchorItem.QsWindow.window : null
  readonly property string barPosition: bar ? bar.position : "top"
  readonly property bool vertical: barPosition === "left" || barPosition === "right"
  readonly property int margin: Style.gapsOut
  readonly property real barThickness: !bar ? 0 :
    (typeof bar.barSizeFor === "function" && screen ? bar.barSizeFor(screen.name) : bar.barSize)
  readonly property real screenWidth: screen ? screen.width : 0
  readonly property real screenHeight: screen ? screen.height : 0

  readonly property point anchorCenter: {
    watcher.transform
    if (!anchorWindow || !anchorItem) return Qt.point(0, 0)
    return anchorItem.mapToItem(anchorWindow.contentItem, anchorItem.width / 2, anchorItem.height / 2)
  }

  onOpenChanged: if (open) contentRequested = true

  visible: !!anchorWindow && (open || card.opacity > 0)
  screen: anchorWindow ? anchorWindow.screen : null
  anchors { top: true; bottom: true; left: true; right: true }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  WlrLayershell.namespace: "fish-tank"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
  mask: Region { item: popup.open ? card : null }

  TransformWatcher {
    id: watcher
    a: popup.anchorWindow ? popup.anchorWindow.contentItem : null
    b: popup.anchorItem
  }

  BorderSurface {
    id: card
    width: Math.max(1, Math.min(Style.space(490), popup.screenWidth - popup.margin * 2 -
                               (popup.vertical ? popup.barThickness : 0)))
    height: Math.max(1, Math.min((loader.item ? loader.item.implicitHeight : 0) + contentTopInset + contentBottomInset,
                                popup.screenHeight - popup.margin * 2 - (popup.vertical ? 0 : popup.barThickness)))
    x: {
      if (popup.barPosition === "left") return popup.barThickness + popup.margin
      if (popup.barPosition === "right") return popup.screenWidth - popup.barThickness - popup.margin - width
      return Math.round(Math.max(popup.margin, Math.min(popup.anchorCenter.x - width / 2,
                                                       popup.screenWidth - popup.margin - width)))
    }
    y: {
      if (popup.barPosition === "top") return popup.barThickness + popup.margin
      if (popup.barPosition === "bottom") return popup.screenHeight - popup.barThickness - popup.margin - height
      return Math.round(Math.max(popup.margin, Math.min(popup.anchorCenter.y - height / 2,
                                                       popup.screenHeight - popup.margin - height)))
    }

    borderSpec: Border.localOrSurfaceSpec("popups", "border", Commons.Color.popups.border,
                                          Commons.Color.popups.border, Math.max(1, Style.space(2)))
    color: Commons.Color.popups.background
    radius: Style.cornerRadius
    padding: Style.spacing.popupPadding
    opacity: popup.open ? 1 : 0

    Behavior on opacity {
      NumberAnimation {
        duration: Style.duration(popup.open ? 180 : 120)
        easing.type: Easing.OutCubic
      }
    }

    Loader {
      id: loader
      active: popup.contentRequested
      sourceComponent: popup.content
      anchors.fill: parent
      anchors.leftMargin: card.contentLeftInset
      anchors.rightMargin: card.contentRightInset
      anchors.topMargin: card.contentTopInset
      anchors.bottomMargin: card.contentBottomInset
      LayoutMirroring.enabled: I18n.rightToLeft
      LayoutMirroring.childrenInherit: true
    }
  }
}
