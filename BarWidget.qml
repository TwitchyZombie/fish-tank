import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Art.js" as Art

BarWidget {
  id: root
  moduleName: "io.github.twitchyzombie.fish-tank"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  readonly property bool opened: popup.opened
  property var pendingSimulation: ({})
  property string activePicker: ""
  property bool editing: false
  property bool choosingFish: false
  property int selectedOrnament: -1
  readonly property int lightingIndex: {
    const index = aquariumSetting("lightingIndex", 0)
    return Number.isInteger(index) && Art.lightingModes[index] ? index : 0
  }
  readonly property int backgroundIndex: {
    const index = aquariumSetting("backgroundIndex", 0)
    return Number.isInteger(index) && Art.backgrounds[index] ? index : 0
  }
  readonly property int sandDepth: {
    const depth = aquariumSetting("sandDepth", Art.defaultSandDepth)
    return Number.isInteger(depth) ? Math.max(Art.minSandDepth, Math.min(Art.maxSandDepth, depth)) : Art.defaultSandDepth
  }
  readonly property var selection: ornaments[selectedOrnament] || null

  property int selectedFishId: -1
  readonly property double sessionStartedAt: Date.now()
  readonly property int stockedFishLimit: 24
  readonly property var floorFood: {
    const stored = aquariumSetting("floorFood", [])
    return Array.isArray(stored) ? stored.slice(0, Art.floorFoodCapacity).filter(function(x) {
      return Number.isInteger(x) && x >= 16 && x <= 208
    }) : []
  }

  function addFloorFood(x) {
    if (floorFood.length < Art.floorFoodCapacity)
      queueSimulation({ floorFood: floorFood.concat([x]) })
  }

  function eatFloorFood(index) {
    if (index < 0 || index >= floorFood.length) return
    const remaining = floorFood.slice()
    remaining.splice(index, 1)
    queueSimulation({ floorFood: remaining })
  }

  readonly property var floorWaste: {
    const stored = aquariumSetting("floorWaste", [])
    return Array.isArray(stored) ? stored.slice(0, Art.wasteCapacity).filter(function(x) {
      return Number.isInteger(x) && x >= 16 && x <= 208
    }) : []
  }
  readonly property int toxicExposure: {
    const elapsed = aquariumSetting("toxicExposure", 0)
    return Number.isInteger(elapsed) && floorWaste.length >= Art.wasteDanger ?
           Math.max(0, Math.min(Art.toxicExposureLimit, elapsed)) : 0
  }
  readonly property string waterWarning: floorWaste.length >= Art.wasteDanger ?
    "Toxic water. Add another crab before fish start dying." :
    floorWaste.length >= Art.wasteWarning ? "Waste is building up. Add another crab to help clean the tank." : ""
  readonly property string toxicityLoss: {
    const index = aquariumSetting("lastToxicityLoss", -1)
    return Number.isInteger(index) && Art.fish[index] ? Art.fish[index].name + " died from toxic water." : ""
  }

  function addWaste(x) {
    if (floorWaste.length < Art.wasteCapacity) queueSimulation({ floorWaste: floorWaste.concat([x]) })
  }

  function cleanWaste(index) {
    if (index < 0 || index >= floorWaste.length) return
    const remaining = floorWaste.slice()
    remaining.splice(index, 1)
    const changes = { floorWaste: remaining }
    if (remaining.length < Art.wasteDanger) changes.toxicExposure = 0
    if (remaining.length < Art.wasteWarning) changes.lastToxicityLoss = -1
    queueSimulation(changes)
  }

  function recordToxicityLoss(id) {
    if (floorWaste.length < Art.wasteDanger) return
    const victim = fishResidents.find(function(fish) { return fish.id === id })
    if (!victim || Art.fish[victim.type].shape === "crab") return
    if (selectedFishId === id) selectedFishId = -1
    saveSettings({
      fishResidents: fishResidents.filter(function(fish) { return fish.id !== id }),
      toxicExposure: 0,
      lastToxicityLoss: victim.type
    })
  }

  readonly property double lastPredationAt: {
    const value = aquariumSetting("lastPredationAt", 0)
    return Number.isFinite(value) && value > 0 ? value : 0
  }
  readonly property var fishResidents: {
    const residents = aquariumSetting("fishResidents", null)
    if (Array.isArray(residents)) {
      const seen = new Set()
      return residents.slice(0, stockedFishLimit).filter(function(fish) {
        if (!fish || !Number.isSafeInteger(fish.id) || fish.id < 0 || seen.has(fish.id) ||
            !Number.isInteger(fish.type) || !Art.fish[fish.type]) return false
        seen.add(fish.id)
        return true
      }).map(function(fish) {
        const resident = { id: fish.id, type: fish.type, meals: normalizedMeals(fish.meals) }
        if (Art.isSwimmingFish(fish.type)) {
          resident.appetitePellets = fish.appetitePellets === 1 ? 1 : 0
          resident.fullUntil = Number.isFinite(fish.fullUntil) && fish.fullUntil > 0 ? fish.fullUntil : 0
        }
        const crawl = fish.crawl
        if (Art.fish[fish.type].shape === "star" && crawl && Number.isFinite(crawl.at)) {
          resident.crawl = { at: crawl.at }
          if (Number.isInteger(crawl.x) && crawl.x >= 2 && crawl.x <= 222 &&
              Number.isInteger(crawl.y) && crawl.y >= 4 && crawl.y <= 105) {
            resident.crawl.x = crawl.x
            resident.crawl.y = crawl.y
          }
        }
        return resident
      })
    }

    const active = aquariumSetting("fish", [0, 1, 2, 4, 5])
    const oldMeals = aquariumSetting("fishMeals", [])
    return Art.fish.map(function(_, type) {
      return { id: type, type: type, meals: normalizedMeals(Array.isArray(oldMeals) ? oldMeals[type] : 0) }
    }).filter(function(fish) { return Array.isArray(active) && active.indexOf(fish.type) >= 0 })
  }

  readonly property var fishRoster: {
    const counts = []
    return fishResidents.map(function(fish) {
      const number = (counts[fish.type] || 0) + 1
      counts[fish.type] = number
      const progress = fish.meals >= Art.adultMeals ? "Adult" : Math.round(100 * fish.meals / Art.adultMeals) + "%"
      return { id: fish.id, label: Art.fish[fish.type].name + " " + number + " · " + progress }
    })
  }

  function normalizedMeals(value) {
    return Number.isInteger(value) ? Math.max(0, Math.min(Art.adultMeals, value)) : 0
  }

  function recordMeal(id) {
    const index = fishResidents.findIndex(function(fish) { return fish.id === id })
    if (index < 0) return
    const fish = fishResidents[index]
    const swimming = Art.isSwimmingFish(fish.type)
    if (!swimming && fish.meals >= Art.adultMeals) return
    const next = fishResidents.slice()
    const appetite = swimming ? Art.appetiteAfterPellet(fish, Date.now()) : {}
    next[index] = Object.assign({}, fish, appetite, { meals: Math.min(Art.adultMeals, fish.meals + 1) })
    queueSimulation({ fishResidents: next })
  }

  function recordPredation(predatorId, preyId, at) {
    if (lastPredationAt > 0 && at - lastPredationAt < Art.predationCooldownMs) return
    const predator = fishResidents.find(function(fish) { return fish.id === predatorId })
    const prey = fishResidents.find(function(fish) { return fish.id === preyId })
    if (!Art.canHunt(predator, prey)) return

    const next = fishResidents.filter(function(fish) { return fish.id !== preyId })
    if (selectedFishId === preyId) selectedFishId = -1
    saveSettings({ fishResidents: next, lastPredationAt: at })
  }

  function recordCrawl(id, x, y, at) {
    const index = fishResidents.findIndex(function(fish) { return fish.id === id })
    if (index < 0) return
    const next = fishResidents.slice()
    next[index] = Object.assign({}, next[index], { crawl: { x: x, y: y, at: at } })
    queueSimulation({ fishResidents: next })
  }

  function addFish(type) {
    if (fishResidents.length >= stockedFishLimit || !Art.fish[type]) return
    const next = fishResidents.slice()
    const id = next.reduce(function(highest, fish) { return Math.max(highest, fish.id) }, -1) + 1
    const resident = { id: id, type: type, meals: 0 }
    if (Art.fish[type].shape === "star") resident.crawl = { at: Date.now() }
    next.push(resident)
    save("fishResidents", next)
    selectedFishId = id
  }

  function removeFish() {
    const id = selectedFishId
    if (id < 0) return
    selectedFishId = -1
    save("fishResidents", fishResidents.filter(function(fish) { return fish.id !== id }))
  }

  readonly property var ornaments: {
    const instances = aquariumSetting("decorationInstances", null)
    if (Array.isArray(instances)) {
      return instances.slice(0, 48).filter(function(item) {
        return item && Number.isInteger(item.type) && Art.decorations[item.type]
      }).map(fitOrnament)
    }

    const legacy = aquariumSetting("ornaments", [])
    const migrated = []
    for (let type = 0; type < 8; type++) {
      const item = Array.isArray(legacy) ? legacy[type] : null
      if (item ? item.shown === false : type >= 6) continue
      migrated.push(fitOrnament({ type: type, size: 1, x: item?.x, y: item?.y }))
    }
    return migrated
  }

  function fitOrnament(item) {
    const definition = Art.decorations[item.type]
    const size = Number.isInteger(item.size) ? Math.max(1, Math.min(4, item.size)) : 1
    const angle = Number.isInteger(item.angle) ? ((item.angle + 180) % 360 + 360) % 360 - 180 : 0
    const x = Number.isFinite(item.x) ? Math.round(item.x) : (definition.x ?? 112)
    const y = Number.isFinite(item.y) ? Math.round(item.y) : (definition.chain ? 75 : (definition.y ?? 104))
    const position = Art.fitOrnamentPosition(definition, size, angle, x, y)
    return { type: item.type, definition: definition, size: size, angle: angle, x: position.x, y: position.y }
  }

  readonly property var ornamentLayers: {
    const counts = []
    return ornaments.map(function(item) {
      const number = (counts[item.type] || 0) + 1
      counts[item.type] = number
      return item.definition.name + " " + number
    })
  }

  function moveOrnamentLayer(nextIndex) {
    const index = selectedOrnament
    if (index < 0 || nextIndex < 0 || nextIndex >= ornaments.length || nextIndex === index) return
    const next = ornaments.slice()
    const item = next.splice(index, 1)[0]
    next.splice(nextIndex, 0, item)
    saveOrnaments(next)
    selectedOrnament = nextIndex
  }

  function saveOrnaments(items) {
    save("decorationInstances", items.map(function(item) {
      return { type: item.type, size: item.size, angle: item.angle, x: item.x, y: item.y }
    }))
  }

  function addOrnament(type, size, x, y, angle = 0) {
    if (ornaments.length >= 48 || !Art.decorations[type]) return
    const next = ornaments.slice()
    next.push(fitOrnament({ type: type, size: size, x: x, y: y, angle: angle }))
    saveOrnaments(next)
    selectedOrnament = next.length - 1
  }

  function changeOrnament(index, changes) {
    if (!ornaments[index]) return
    const next = ornaments.slice()
    next[index] = fitOrnament(Object.assign({}, next[index], changes))
    saveOrnaments(next)
  }

  function removeOrnament() {
    if (!selection) return
    const next = ornaments.slice()
    next.splice(selectedOrnament, 1)
    selectedOrnament = -1
    saveOrnaments(next)
  }

  function aquariumSetting(key, fallback) {
    return pendingSimulation[key] === undefined ? setting(key, fallback) : pendingSimulation[key]
  }

  function queueSimulation(changes) {
    pendingSimulation = Object.assign({}, pendingSimulation, changes)
    if (!saveTimer.running) saveTimer.start()
  }

  function flushSimulation() {
    if (Object.keys(pendingSimulation).length > 0) saveSettings({})
  }

  function save(key, value) {
    saveSettings({ [key]: value })
  }

  function saveSettings(changes) {
    saveTimer.stop()
    const entry = Object.assign({}, settings, pendingSimulation, changes, { id: moduleName })
    settings = entry
    pendingSimulation = {}
    if (bar && bar.shell) bar.shell.updateEntryInline(moduleName, entry)
  }

  Timer {
    id: saveTimer
    interval: 900
    onTriggered: root.flushSimulation()
  }

  function togglePicker(name) {
    activePicker = activePicker === name ? "" : name
  }

  function open() { popup.open() }
  function close() { popup.close() }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.waterWarning ? "󰀪" : "󰈺"
    tooltipText: root.waterWarning || "Fish Tank"
    active: root.opened || root.waterWarning !== ""
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) popup.toggle()
    }
  }

  Panel {
    id: popup
    moduleName: root.moduleName
    ipcTarget: root.moduleName
    bar: root.bar
    onOpenedChanged: {
      if (!opened) {
        root.flushSimulation()
        root.activePicker = ""
        root.editing = false
        root.choosingFish = false
      }
    }
  }

  AquariumPopup {
    anchorItem: button
    bar: root.bar
    open: root.opened

    content: Item {
      implicitHeight: layout.implicitHeight
      anchors.fill: parent

      Flickable {
        id: aquariumScroll
        anchors.fill: parent
        contentHeight: layout.implicitHeight
        contentWidth: width
        interactive: contentHeight > height
        clip: true

        Column {
          id: layout
          width: parent.width
          spacing: Style.space(7)

          function revealPicker(picker) {
            Qt.callLater(function() {
              if (!picker.expanded) return
              const top = picker.mapToItem(layout, 0, 0).y
              const bottom = top + picker.height
              if (bottom > aquariumScroll.contentY + aquariumScroll.height) {
                aquariumScroll.contentY = Math.max(0, Math.min(top, bottom - aquariumScroll.height))
              }
            })
          }

          Text {
            width: parent.width
            text: "Fish Tank"
            textFormat: Text.PlainText
            color: Commons.Color.foreground
            font.family: Style.font.family
            font.pixelSize: Style.space(17)
            font.bold: true
          }

          Rectangle {
            width: parent.width
            height: Math.round(width / 2)
            color: "#153c54"
            border.color: Art.lightingModes[root.lightingIndex].border
            border.width: Style.space(2)

            Tank {
              id: tank
              anchors.fill: parent
              anchors.margins: parent.border.width
              visible: root.opened
              editing: root.editing
              sandDepth: root.sandDepth
              backgroundIndex: root.backgroundIndex
              lightingIndex: root.lightingIndex
              ornaments: root.ornaments
              residents: root.fishResidents
              lastPredationAt: root.lastPredationAt
              floorWaste: root.floorWaste
              floorFood: root.floorFood
              onFoodSettled: function(x) { root.addFloorFood(x) }
              onFloorFoodEaten: function(index) { root.eatFloorFood(index) }
              initialToxicExposure: root.toxicExposure
              onWasteSettled: function(x) { root.addWaste(x) }
              onWasteCleaned: function(index) { root.cleanWaste(index) }
              onExposureCheckpoint: function(elapsed) { root.queueSimulation({ toxicExposure: elapsed }) }
              onFishLostToToxicity: function(id) { root.recordToxicityLoss(id) }
              onGoldfishCaught: function(predatorId, preyId, at) { root.recordPredation(predatorId, preyId, at) }
              sessionStartedAt: root.sessionStartedAt
              onSeaStarStepped: function(id, x, y, at) { root.recordCrawl(id, x, y, at) }
              selectedFishId: root.choosingFish ? root.selectedFishId : -1
              onPelletEaten: function(id) { root.recordMeal(id) }
              selectedIndex: root.selectedOrnament
              onDecorationSelected: function(index) { root.selectedOrnament = index }
              onDecorationDropped: function(index, x, y) { root.changeOrnament(index, { x: x, y: y }) }
            }
          }

          Text {
            width: parent.width
            visible: root.waterWarning !== ""
            text: root.waterWarning + (root.toxicityLoss ? " " + root.toxicityLoss : "")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            color: Commons.Color.urgent
            font.family: Style.font.family
            font.pixelSize: Style.space(12)
          }

          Flow {
            width: parent.width
            spacing: Style.space(6)

            Controls.Button {
              text: "Feed"
              enabled: root.fishResidents.length > 0
              onClicked: tank.feed(112, 34)
            }
            Controls.Button {
              text: "Fish"
              checkable: true
              checked: root.choosingFish
              onClicked: {
                root.activePicker = ""
                root.choosingFish = !root.choosingFish
                root.editing = false
              }
            }
            Controls.Button {
              text: root.editing ? "Done decorating" : "Decorate"
              checkable: true
              checked: root.editing
              onClicked: {
                root.activePicker = ""
                root.editing = !root.editing
                root.choosingFish = false
              }
            }
            AquariumPicker {
              id: lightingPicker
              width: Math.min(Style.space(150), parent.width)
              model: Art.lightingModes
              textRole: "name"
              currentIndex: root.lightingIndex
              label: "Tank lighting"
              expanded: root.activePicker === "lightingPicker"
              onToggleRequested: root.togglePicker("lightingPicker")
              onHeightChanged: if (expanded) layout.revealPicker(lightingPicker)
              onActivated: function(index) {
                root.activePicker = ""
                root.save("lightingIndex", index)
              }
            }
          }

          Text {
            width: parent.width
            wrapMode: Text.Wrap
            text: root.editing ? "Select an ornament to resize it, or drag it to move it." :
                  root.choosingFish ? "Add fish or select a resident to see its growth." :
                  "Click the water to feed your fish. They grow as they eat."
            textFormat: Text.PlainText
            color: Commons.Color.foreground
            font.family: Style.font.family
            font.pixelSize: Style.space(12)
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.editing

            Text {
              text: "Background"
              textFormat: Text.PlainText
              color: Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: Style.space(12)
              height: backgroundPicker.implicitHeight
              verticalAlignment: Text.AlignVCenter
            }
            AquariumPicker {
              id: backgroundPicker
              width: Math.min(Style.space(205), parent.width)
              model: Art.backgrounds
              textRole: "name"
              currentIndex: root.backgroundIndex
              label: "Tank background"
              expanded: root.activePicker === "backgroundPicker"
              onToggleRequested: root.togglePicker("backgroundPicker")
              onHeightChanged: if (expanded) layout.revealPicker(backgroundPicker)
              onActivated: function(index) {
                root.activePicker = ""
                root.save("backgroundIndex", index)
              }
            }
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.editing

            Text {
              text: "Sand depth  " + root.sandDepth + " px"
              textFormat: Text.PlainText
              color: Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: Style.space(12)
              height: removeSand.implicitHeight
              verticalAlignment: Text.AlignVCenter
            }
            Controls.Button {
              id: removeSand
              text: "Less sand"
              enabled: root.sandDepth > Art.minSandDepth
              onClicked: root.save("sandDepth", Math.max(Art.minSandDepth, root.sandDepth - 3))
            }
            Controls.Button {
              text: "More sand"
              enabled: root.sandDepth < Art.maxSandDepth
              onClicked: root.save("sandDepth", Math.min(Art.maxSandDepth, root.sandDepth + 3))
            }
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.editing

            AquariumPicker {
              id: catalog
              width: Math.min(Style.space(205), parent.width)
              model: Art.decorations
              textRole: "name"
              label: "Decoration catalog"
              expanded: root.activePicker === "decorationCatalog"
              onToggleRequested: root.togglePicker("decorationCatalog")
              onHeightChanged: if (expanded) layout.revealPicker(catalog)
              onActivated: function(index) {
                root.activePicker = ""
                currentIndex = index
              }
            }

            Controls.Button {
              text: "Add decoration"
              enabled: catalog.currentIndex >= 0 && root.ornaments.length < 48
              onClicked: {
                const offset = root.ornaments.length % 7
                const type = catalog.currentIndex
                root.addOrnament(type, 2, 57 + offset * 17, Art.decorations[type].chain ? 74 : 101 - offset)
              }
            }
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.editing && root.ornaments.length > 0

            AquariumPicker {
              id: decorationLayers
              width: Math.min(Style.space(152), parent.width)
              model: root.ornamentLayers
              currentIndex: root.selectedOrnament
              label: "Decoration layers, back to front"
              placeholder: "Select decoration"
              expanded: root.activePicker === "decorationLayers"
              onToggleRequested: root.togglePicker("decorationLayers")
              onHeightChanged: if (expanded) layout.revealPicker(decorationLayers)
              onActivated: function(index) {
                root.activePicker = ""
                root.selectedOrnament = index
              }
            }
            Controls.Button {
              text: "Send backward"
              enabled: root.selectedOrnament > 0
              onClicked: root.moveOrnamentLayer(root.selectedOrnament - 1)
            }
            Controls.Button {
              text: "Bring forward"
              enabled: root.selectedOrnament >= 0 && root.selectedOrnament < root.ornaments.length - 1
              onClicked: root.moveOrnamentLayer(root.selectedOrnament + 1)
            }
            Controls.Button {
              text: "Bring to front"
              enabled: root.selectedOrnament >= 0 && root.selectedOrnament < root.ornaments.length - 1
              onClicked: root.moveOrnamentLayer(root.ornaments.length - 1)
            }
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.editing && root.selection !== null

            Text {
              text: root.selection ? root.selection.definition.name + "  ×" + root.selection.size : ""
              textFormat: Text.PlainText
              color: Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: Style.space(12)
              height: smaller.implicitHeight
              verticalAlignment: Text.AlignVCenter
            }
            Controls.Button {
              id: smaller
              text: "Smaller"
              enabled: root.selection !== null && root.selection.size > 1
              onClicked: root.changeOrnament(root.selectedOrnament, { size: root.selection.size - 1 })
            }
            Controls.Button {
              text: "Larger"
              enabled: root.selection !== null && root.selection.size < 4
              onClicked: root.changeOrnament(root.selectedOrnament, { size: root.selection.size + 1 })
            }
            Controls.Button {
              text: "Duplicate"
              enabled: root.selection !== null && root.ornaments.length < 48
              onClicked: {
                const item = root.selection
                const offset = item.x > 112 ? -12 : 12
                root.addOrnament(item.type, item.size, item.x + offset, item.y - 5, item.angle)
              }
            }
            Controls.Button {
              text: "Remove"
              onClicked: root.removeOrnament()
            }
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.editing && root.selection !== null

            Controls.Button {
              id: rotateLeft
              text: "Rotate left"
              onClicked: root.changeOrnament(root.selectedOrnament, { angle: root.selection.angle - 15 })
            }
            Controls.Button {
              text: "Rotate right"
              onClicked: root.changeOrnament(root.selectedOrnament, { angle: root.selection.angle + 15 })
            }
            Text {
              text: root.selection ? root.selection.angle + "°" : ""
              textFormat: Text.PlainText
              color: Commons.Color.foreground
              font.family: Style.font.family
              font.pixelSize: Style.space(12)
              height: rotateLeft.implicitHeight
              verticalAlignment: Text.AlignVCenter
            }
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.choosingFish

            AquariumPicker {
              id: speciesCatalog
              width: Math.min(Style.space(205), parent.width)
              model: Art.fish
              textRole: "name"
              label: "Fish species"
              expanded: root.activePicker === "fishCatalog"
              onToggleRequested: root.togglePicker("fishCatalog")
              onHeightChanged: if (expanded) layout.revealPicker(speciesCatalog)
              onActivated: function(index) {
                root.activePicker = ""
                currentIndex = index
              }
            }

            Controls.Button {
              text: "Add fish"
              enabled: speciesCatalog.currentIndex >= 0 && root.fishResidents.length < root.stockedFishLimit
              onClicked: root.addFish(speciesCatalog.currentIndex)
            }
          }

          Text {
            width: parent.width
            visible: root.choosingFish && root.lastPredationAt > 0
            text: "Last piranha catch: " + new Date(root.lastPredationAt).toLocaleString(Qt.locale(), Locale.ShortFormat)
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            color: Commons.Color.foreground
            font.family: Style.font.family
            font.pixelSize: Style.space(12)
          }

          Flow {
            width: parent.width
            spacing: Style.space(5)
            visible: root.choosingFish && root.fishResidents.length > 0

            AquariumPicker {
              id: residentPicker
              width: Math.min(Style.space(205), parent.width)
              model: root.fishRoster
              textRole: "label"
              currentIndex: root.fishRoster.findIndex(function(fish) { return fish.id === root.selectedFishId })
              label: "Tank residents"
              placeholder: "Select a resident"
              expanded: root.activePicker === "residentPicker"
              onToggleRequested: root.togglePicker("residentPicker")
              onHeightChanged: if (expanded) layout.revealPicker(residentPicker)
              onActivated: function(index) {
                root.activePicker = ""
                root.selectedFishId = root.fishRoster[index].id
              }
            }

            Controls.Button {
              text: "Remove fish"
              enabled: root.selectedFishId >= 0
              onClicked: root.removeFish()
            }
          }
        }
      }
    }
  }
}
