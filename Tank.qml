import QtQuick
import qs.Commons
import "Art.js" as Art

Item {
  id: tank
  property var ornaments: []
  property int backgroundIndex: 0
  property int lightingIndex: 0
  readonly property var lighting: Art.lightingModes[lightingIndex] || Art.lightingModes[0]
  readonly property bool resting: lighting.resting === true
  property int sandDepth: Art.defaultSandDepth
  property var residents: []
  property double lastPredationAt: 0
  property double sessionStartedAt: Date.now()
  property int selectedFishId: -1
  property bool editing: false
  property int selectedIndex: -1
  property var held: null
  property var food: []
  property var floorWaste: []
  property var floorFood: []
  property var fallingWaste: []
  property int initialToxicExposure: 0
  property real toxicSeconds: 0
  property real wasteCheckpointAt: 10
  property real seconds: 0
  property double frameAt: 0
  property var school: []
  signal foodSettled(int x)
  signal floorFoodEaten(int index)
  signal wasteSettled(int x)
  signal wasteCleaned(int index)
  signal exposureCheckpoint(int elapsed)
  signal fishLostToToxicity(int id)
  signal pelletEaten(int id)
  signal goldfishCaught(int predatorId, int preyId, double at)
  signal seaStarStepped(int id, int x, int y, double at)
  signal decorationSelected(int index)
  signal decorationDropped(int index, int x, int y)
  clip: true

  function clamp(value, low, high) {
    return Math.max(low, Math.min(high, Math.round(value)))
  }

  function scaleFor(swimmer) {
    return Art.fishScale(Art.fish[swimmer.type], swimmer.meals)
  }

  function restock() {
    const current = new Map()
    for (const swimmer of school) current.set(swimmer.id, swimmer)
    school = residents.map(function(resident) {
      const swimmer = current.get(resident.id)
      if (swimmer && swimmer.type === resident.type) {
        swimmer.meals = resident.meals
        swimmer.fullUntil = resident.fullUntil || 0
        return swimmer
      }

      const seed = resident.id
      const crawl = resident.crawl
      return { id: resident.id, type: resident.type, meals: resident.meals, fullUntil: resident.fullUntil || 0,
               x: crawl?.x ?? 24 + (seed * 67 % 176), y: crawl?.y ?? 24 + (seed * 27 % 62),
               heading: seed % 2 ? 1 : -1, fedAt: -10, vx: 0, vy: 0,
               nextWasteAt: seconds + 25 + Math.random() * 55, nextCleanAt: 0,
               nextWanderAt: 0, cruiseSpeed: 1, goalX: 112, goalY: 50,
               hideUntil: 0, boltUntil: 0, nextScareAt: 0, snapUntil: 0, nextPinchAt: 0,
               lastStepAt: Math.min(crawl?.at ?? sessionStartedAt, Date.now()) }
    })
    groundCrabs()
    paint.requestPaint()
  }

  function feed(x, y) {
    if (school.length === 0 || food.length >= 6) return
    if (Style.duration(60) === 0) {
      const now = Date.now()
      let nearest = null
      let distance = Infinity
      for (const swimmer of school) {
        if (!Art.isSwimmingFish(swimmer.type) || swimmer.fullUntil > now) continue
        const candidate = Math.hypot(swimmer.x - x, swimmer.y - y)
        if (candidate >= distance) continue
        nearest = swimmer
        distance = candidate
      }
      if (nearest) pelletEaten(nearest.id)
      else foodSettled(clamp(x, 16, 208))
      return
    }
    food.push({ x: clamp(x, 16, 208), y: clamp(y, 6, 109 - sandDepth), born: seconds, unclaimed: 0 })
    paint.requestPaint()
  }

  function crawl(swimmer, now, left, right, top, bottom, goal = null) {
    if (now - swimmer.lastStepAt < Art.seaStarStepMs) return

    const x = swimmer.x
    const y = swimmer.y
    const steps = [[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]]
    let available = steps.filter(function(step) {
      return step[0] >= left && step[0] <= right && step[1] >= top && step[1] <= bottom
    })
    if (goal) {
      const remaining = Math.abs(goal.x - x) + Math.abs(goal.y - y)
      available = available.filter(function(step) {
        return Math.abs(goal.x - step[0]) + Math.abs(goal.y - step[1]) < remaining
      })
    }
    if (available.length === 0) return
    const next = available[Math.floor(Math.random() * available.length)]
    swimmer.x = next[0]
    swimmer.y = next[1]
    swimmer.lastStepAt = now
    seaStarStepped(swimmer.id, swimmer.x, swimmer.y, now)
  }

  function nearestSeaStarMeal(star, positions, left, right, bottom) {
    let nearest = null
    for (let index = 0; index < positions.length; index++) {
      const x = Math.max(left, Math.min(right, positions[index]))
      const y = Math.min(bottom, Art.sandSurface(x, sandDepth) - 1)
      const distance = Math.hypot(star.x - x, star.y - y)
      if (!nearest || distance < nearest.distance)
        nearest = { index: index, x: x, y: y, distance: distance }
    }
    return nearest
  }

  function forageSeaStar(star, now, left, right, top, bottom) {
    const pellet = nearestSeaStarMeal(star, floorFood, left, right, bottom)
    const waste = nearestSeaStarMeal(star, floorWaste, left, right, bottom)
    if (seconds - star.fedAt >= 2.5) {
      const floating = food.findIndex(function(item) {
        return Math.hypot(item.x - star.x, item.y - star.y) < 5
      })
      if (pellet && pellet.distance < 5) {
        floorFoodEaten(pellet.index)
      } else if (waste && waste.distance < 5) {
        wasteCleaned(waste.index)
      } else if (floating >= 0) {
        food.splice(floating, 1)
      } else {
        crawl(star, now, left, right, top, bottom, pellet || waste)
        return
      }
      star.fedAt = seconds
      pelletEaten(star.id)
      return
    }
    crawl(star, now, left, right, top, bottom, pellet || waste)
  }

  function findHunt(now) {
    if (resting) return null
    if (lastPredationAt > 0 && now - lastPredationAt < Art.predationCooldownMs) return null
    let hunt = null
    let closest = Infinity
    for (const predator of school) {
      if (!Art.fish[predator.type].predator) continue
      for (const prey of school) {
        if (!Art.canHunt(predator, prey)) continue
        const distance = Math.hypot(prey.x - predator.x, prey.y - predator.y)
        if (distance >= closest) continue
        closest = distance
        hunt = { predator: predator, prey: prey }
      }
    }
    return hunt
  }

  function steer(swimmer, x, y, speed, dt, left, right, top, bottom) {
    const dx = x - swimmer.x
    const dy = y - swimmer.y
    const distance = Math.hypot(dx, dy)
    if (distance === 0) return
    const pace = Math.min(speed, distance / dt)
    const turn = Math.min(1, dt / 0.09)
    const vx = swimmer.vx + (dx / distance * pace - swimmer.vx) * turn
    const vy = swimmer.vy + (dy / distance * pace - swimmer.vy) * turn
    if (Math.abs(vx) > 2) swimmer.heading = vx < 0 ? -1 : 1
    swimmer.x = Math.max(left, Math.min(right, swimmer.x + vx * dt))
    swimmer.y = Math.max(top, Math.min(bottom, swimmer.y + vy * dt))
  }

  function startle(swimmer, source, top, bottom) {
    if (seconds < swimmer.nextScareAt) return
    const hiding = school.filter(function(fish) { return seconds < fish.hideUntil })
    if (hiding.length >= 2) return
    const away = swimmer.x < source.x ? -1 : 1
    const escapeX = Math.max(20, Math.min(204, swimmer.x + away * 55))
    const escapeY = Math.max(top, Math.min(bottom, swimmer.y + 16))
    let hideX = escapeX
    let hideY = escapeY
    let closest = Infinity
    for (const ornament of ornaments) {
      if ((ornament.x - swimmer.x) * away < 8) continue
      const height = ornament.definition.art.length * ornament.size
      const y = Math.max(top, Math.min(bottom, ornament.y - height / 2))
      const distance = Math.hypot(ornament.x - escapeX, y - escapeY)
      if (distance >= closest) continue
      closest = distance
      hideX = ornament.x
      hideY = y
    }
    swimmer.hideX = hideX
    swimmer.hideY = hideY
    const duration = Math.random() < 0.12 ? 45 + Math.random() * 135 : 4 + Math.random() * 16
    swimmer.hideUntil = seconds + Math.hypot(hideX - swimmer.x, hideY - swimmer.y) / 39 + duration
    swimmer.nextScareAt = swimmer.hideUntil + 8 + Math.random() * 12
  }

  function isTuckedAway(swimmer) {
    return seconds < swimmer.hideUntil && Math.hypot(swimmer.hideX - swimmer.x, swimmer.hideY - swimmer.y) <= 2
  }

  function flushFromCover(swimmer, source, top) {
    const direction = swimmer.x < source.x ? -1 : 1
    swimmer.hideUntil = 0
    swimmer.boltX = Math.max(20, Math.min(204, swimmer.x + direction * 46))
    swimmer.boltY = Math.max(top, swimmer.y - 24)
    swimmer.boltUntil = seconds + 1.5
    swimmer.nextScareAt = seconds + 7
    swimmer.nextWanderAt = swimmer.boltUntil
  }

  function noticeApproach(swimmer, top, bottom) {
    if (resting) return
    const tuckedAway = isTuckedAway(swimmer)
    if (!tuckedAway && seconds < swimmer.nextScareAt) return
    for (const other of school) {
      if (other === swimmer || (tuckedAway && other.type !== swimmer.type)) continue
      const shape = Art.fish[other.type].shape
      if (shape === "star" || shape === "crab") continue
      const dx = swimmer.x - other.x
      const dy = swimmer.y - other.y
      const distance = Math.hypot(dx, dy)
      if (tuckedAway) {
        if (distance <= 13 && Math.hypot(other.vx, other.vy) >= 4 &&
            (distance <= 2 || other.vx * dx + other.vy * dy > distance * 2)) {
          flushFromCover(swimmer, other, top)
          return
        }
        continue
      }
      if (distance < 4 || distance > 21) continue
      const speed = Math.hypot(other.vx, other.vy)
      if (speed < 13) continue
      const approach = (other.vx * dx + other.vy * dy) / distance
      const retreat = (swimmer.vx * dx + swimmer.vy * dy) / distance
      if (approach / speed > 0.87 && approach - retreat > 12) {
        startle(swimmer, other, top, bottom)
        return
      }
    }
  }

  function groundCrab(crab) {
    const halfHeight = Art.silhouettes.crab.length * scaleFor(crab) / 2
    const surface = (Art.sandSurface(crab.x - 4, sandDepth) + Art.sandSurface(crab.x + 4, sandDepth)) / 2
    crab.y = Math.min(111, Math.round(surface) + 2) - halfHeight
  }

  function groundCrabs() {
    for (const swimmer of school) {
      if (Art.fish[swimmer.type].shape === "crab") groundCrab(swimmer)
    }
  }

  function nearestFloorIndex(positions, x, first = 0) {
    let closest = Infinity
    let index = -1
    for (let i = first; i < positions.length; i++) {
      const distance = Math.abs(positions[i] - x)
      if (distance >= closest) continue
      closest = distance
      index = i
    }
    return index
  }

  function updateWaste(dt) {
    for (const swimmer of school) {
      const shape = Art.fish[swimmer.type].shape
      if (shape === "crab" || shape === "star" || seconds < swimmer.nextWasteAt) continue
      swimmer.nextWasteAt = seconds + 45 + Math.random() * 70
      if (floorWaste.length + fallingWaste.length >= Art.wasteCapacity) continue
      fallingWaste.push({ x: clamp(swimmer.x - swimmer.heading * 4, 16, 208), y: swimmer.y + 2 })
    }

    const suspended = []
    for (const waste of fallingWaste) {
      waste.y += 11 * dt
      if (waste.y >= Art.sandSurface(waste.x, sandDepth) - 1) wasteSettled(waste.x)
      else suspended.push(waste)
    }
    fallingWaste = suspended

    if (floorWaste.length < Art.wasteDanger) return
    toxicSeconds += dt
    if (toxicSeconds >= Art.toxicExposureLimit - 0.01) {
      const vulnerable = school.filter(function(swimmer) { return Art.fish[swimmer.type].shape !== "crab" })
      if (vulnerable.length > 0) {
        const victim = vulnerable[Math.floor(Math.random() * vulnerable.length)]
        toxicSeconds = 0
        wasteCheckpointAt = seconds + 10
        fishLostToToxicity(victim.id)
        return
      }
    }
    if (seconds < wasteCheckpointAt) return
    wasteCheckpointAt = seconds + 10
    exposureCheckpoint(Math.min(Art.toxicExposureLimit, Math.floor(toxicSeconds + 0.01)))
  }

  function patrolCrab(crab, dt, left, right, top, bottom) {
    groundCrab(crab)
    if (seconds >= crab.nextWanderAt || crab.x <= left || crab.x >= right) {
      crab.heading = crab.x <= left ? 1 : crab.x >= right ? -1 : Math.random() < 0.5 ? -1 : 1
      crab.nextWanderAt = seconds + 3 + Math.random() * 10
    }
    let quarry = null
    let closest = 48
    if (!resting) {
      for (const fish of school) {
        const shape = Art.fish[fish.type].shape
        if (shape === "crab" || shape === "star" || crab.y - fish.y > 32) continue
        const distance = Math.hypot(fish.x - crab.x, fish.y - crab.y)
        if (distance >= closest) continue
        closest = distance
        quarry = fish
      }
    }

    let pace = Art.fish[crab.type].speed * (resting ? 0.55 : 1)
    if (quarry) {
      const dx = quarry.x - crab.x
      if (Math.abs(dx) > 1) crab.heading = dx < 0 ? -1 : 1
      pace = Math.min(21, Math.abs(dx) / dt)
      if (closest <= 21 && seconds >= crab.nextPinchAt) {
        crab.snapUntil = seconds + 0.35
        crab.nextPinchAt = seconds + 0.8
        if (isTuckedAway(quarry)) flushFromCover(quarry, crab, top)
        else startle(quarry, crab, top, bottom)
      }
    }

    const reserved = school.some(function(fish) { return Art.fish[fish.type].shape === "star" }) ? 1 : 0
    const pelletIndex = nearestFloorIndex(floorFood, crab.x, reserved)
    const wasteIndex = nearestFloorIndex(floorWaste, crab.x)
    const cleaningWaste = wasteIndex >= 0 && (pelletIndex < 0 || floorWaste.length >= Art.wasteWarning)
    const index = cleaningWaste ? wasteIndex : pelletIndex
    if (index >= 0) {
      const dx = (cleaningWaste ? floorWaste[index] : floorFood[index]) - crab.x
      if (Math.abs(dx) <= 18 && seconds >= crab.nextCleanAt) {
        crab.nextCleanAt = seconds + 1.8
        crab.snapUntil = Math.max(crab.snapUntil, seconds + 0.25)
        if (cleaningWaste) {
          wasteCleaned(index)
        } else {
          floorFoodEaten(index)
          pelletEaten(crab.id)
        }
      }
      if (Math.abs(dx) > 1) crab.heading = dx < 0 ? -1 : 1
      pace = Math.min(resting ? 8 : 15, Math.abs(dx) / dt)
    }
    crab.x = Math.max(left, Math.min(right, crab.x + crab.heading * pace * dt))
    groundCrab(crab)
  }

  function swim(swimmer, type, dt, left, right, top, bottom) {
    if (seconds >= swimmer.nextWanderAt || Math.hypot(swimmer.goalX - swimmer.x, swimmer.goalY - swimmer.y) < 8) {
      swimmer.goalX = left + Math.random() * (right - left)
      swimmer.goalY = top + 5 + Math.random() * (bottom - top - 5)
      swimmer.cruiseSpeed = 0.58 + Math.random() * 0.85
      swimmer.nextWanderAt = seconds + 3 + Math.random() * 12
    }

    if (resting) {
      const sway = Math.sin(seconds * 0.35 + swimmer.id) * 2
      steer(swimmer, swimmer.goalX, swimmer.goalY + sway, type.speed * swimmer.cruiseSpeed * 0.24,
            dt, left, right, top, bottom)
      return
    }

    let goalX = swimmer.goalX
    let goalY = swimmer.goalY
    let closest = 28
    let neighbor = null
    for (const other of school) {
      if (other === swimmer || Art.fish[other.type].shape === "star" || Art.fish[other.type].shape === "crab") continue
      const distance = Math.hypot(other.x - swimmer.x, other.y - swimmer.y)
      if (distance >= closest) continue
      closest = distance
      neighbor = other
    }
    if (neighbor && closest < 11) {
      goalY += swimmer.y < neighbor.y || (swimmer.y === neighbor.y && swimmer.id < neighbor.id) ? -20 : 20
    } else if (neighbor && neighbor.type === swimmer.type && swimmer.heading === neighbor.heading) {
      goalX = (goalX + neighbor.x + neighbor.heading * 12) / 2
      goalY = (goalY + neighbor.y) / 2
    }

    const sway = Math.sin(seconds * 1.4 + swimmer.id) * 4
    steer(swimmer, goalX, goalY + sway, type.speed * swimmer.cruiseSpeed, dt, left, right, top, bottom)
  }

  function assignFood(hunt, now = Date.now()) {
    const targets = new Map()
    if (food.length === 0) return targets

    const eligible = school.filter(function(swimmer) {
      return Art.isSwimmingFish(swimmer.type) && swimmer.fullUntil <= now && seconds - swimmer.fedAt >= 2.5 &&
        (resting || (seconds >= swimmer.hideUntil && seconds >= swimmer.boltUntil)) &&
        (!hunt || (swimmer !== hunt.predator && swimmer !== hunt.prey))
    })
    for (const pellet of food) {
      if (pellet.sinking) continue
      let claimant = eligible.find(function(swimmer) {
        return swimmer.id === pellet.claimedBy && !targets.has(swimmer.id)
      })
      if (!claimant) {
        let closest = Infinity
        for (const swimmer of eligible) {
          if (targets.has(swimmer.id)) continue
          const distance = Math.hypot(pellet.x - swimmer.x, pellet.y - swimmer.y)
          if (distance >= closest) continue
          closest = distance
          claimant = swimmer
        }
      }
      if (claimant) {
        pellet.claimedBy = claimant.id
        targets.set(claimant.id, pellet)
      }
    }
    return targets
  }

  function sinkUnclaimedFood(feeding, dt) {
    const claimed = new Set(feeding.values())
    const suspended = []
    for (const pellet of food) {
      pellet.unclaimed = claimed.has(pellet) ? 0 : pellet.unclaimed + dt
      if (pellet.unclaimed >= 3.2 || seconds - pellet.born >= 9) pellet.sinking = true
      if (pellet.sinking) {
        pellet.y += 12 * dt
        if (pellet.y >= Art.sandSurface(pellet.x, sandDepth) - 1) {
          foodSettled(pellet.x)
          continue
        }
      }
      suspended.push(pellet)
    }
    food = suspended
  }

  function tick(now = Date.now(), dt = 0.06) {
    seconds += dt
    updateWaste(dt)
    const hunt = findHunt(now)
    const feeding = assignFood(hunt, now)
    for (const swimmer of school) {
      const type = Art.fish[swimmer.type]
      const isSeaStar = type.shape === "star"
      const scale = isSeaStar ? Art.fishScale(type, Art.adultMeals) : scaleFor(swimmer)
      const rows = Art.silhouettes[type.shape]
      const left = Math.ceil(rows[0].length * scale / 2) + 2
      const right = 224 - left
      const top = Math.ceil(rows.length * scale / 2) + 4
      const bottom = 105 - Math.ceil(rows.length * scale / 2)
      if (isSeaStar) {
        forageSeaStar(swimmer, now, left, right, top, bottom)
        continue
      }
      const target = feeding.get(swimmer.id)
      const waterBottom = 109 - sandDepth - Math.ceil(rows.length * scale / 2)
      if (type.shape === "crab") {
        patrolCrab(swimmer, dt, left, right, top, waterBottom)
        continue
      }

      const oldX = swimmer.x
      const oldY = swimmer.y
      if (hunt && swimmer === hunt.predator) {
        if (Math.hypot(hunt.prey.x - swimmer.x, hunt.prey.y - swimmer.y) <= 8) {
          goldfishCaught(swimmer.id, hunt.prey.id, now)
          break
        }
        steer(swimmer, hunt.prey.x, hunt.prey.y, 34, dt, left, right, top, waterBottom)
      } else if (hunt && swimmer === hunt.prey &&
                 Math.hypot(hunt.predator.x - swimmer.x, hunt.predator.y - swimmer.y) < 42) {
        const away = swimmer.x - hunt.predator.x
        const escapeX = swimmer.x + (away < 0 ? -24 : 24)
        const escapeY = swimmer.y + (swimmer.y < hunt.predator.y ? -16 : 16)
        steer(swimmer, escapeX, escapeY, 23, dt, left, right, top, waterBottom)
      } else {
        noticeApproach(swimmer, top, waterBottom)
        if (!resting && seconds < swimmer.boltUntil) {
          steer(swimmer, swimmer.boltX, swimmer.boltY, 46, dt, left, right, top, waterBottom)
        } else if (!resting && seconds < swimmer.hideUntil) {
          if (!isTuckedAway(swimmer))
            steer(swimmer, swimmer.hideX, swimmer.hideY, 39, dt, left, right, top, waterBottom)
        } else if (target && food.includes(target)) {
          const x = Math.max(left, Math.min(right, target.x))
          const y = Math.min(waterBottom, target.y)
          if (Math.hypot(x - swimmer.x, y - swimmer.y) < 5) {
            food.splice(food.indexOf(target), 1)
            swimmer.fedAt = seconds
            pelletEaten(swimmer.id)
          } else {
            steer(swimmer, x, y, resting ? 7 : 28, dt, left, right, top, waterBottom)
          }
        } else {
          swim(swimmer, type, dt, left, right, top, waterBottom)
        }
      }
      swimmer.vx = (swimmer.x - oldX) / dt
      swimmer.vy = (swimmer.y - oldY) / dt
    }
    sinkUnclaimedFood(feeding, dt)
    paint.requestPaint()
  }

  onFloorFoodChanged: paint.requestPaint()
  onFloorWasteChanged: {
    if (floorWaste.length < Art.wasteDanger) {
      toxicSeconds = 0
      wasteCheckpointAt = seconds + 10
    }
    paint.requestPaint()
  }
  onResidentsChanged: restock()
  Component.onCompleted: {
    if (floorWaste.length >= Art.wasteDanger) toxicSeconds = initialToxicExposure
    restock()
  }
  onSelectedFishIdChanged: paint.requestPaint()
  onOrnamentsChanged: paint.requestPaint()
  onSandDepthChanged: {
    groundCrabs()
    backdrop.requestPaint()
    paint.requestPaint()
  }
  onBackgroundIndexChanged: backdrop.requestPaint()
  onLightingIndexChanged: {
    backdrop.requestPaint()
    paint.requestPaint()
  }
  onEditingChanged: {
    if (!editing) held = null
    paint.requestPaint()
  }
  onHeldChanged: paint.requestPaint()
  onSelectedIndexChanged: paint.requestPaint()

  function drawResident(ctx, swimmer, index) {
    const type = Art.fish[swimmer.type]
    const scale = scaleFor(swimmer)
    const ultraviolet = lighting.ultraviolet === true
    const brightness = ultraviolet && type.glow ? 1 : lighting.ambient
    ctx.globalAlpha = brightness * (!resting && isTuckedAway(swimmer) ? 0.42 : 1)
    Art.drawFish(ctx, type, swimmer.x, swimmer.y, swimmer.heading < 0, resting ? seconds * 0.35 : seconds, index, scale,
                 seconds < swimmer.snapUntil, ultraviolet)
    ctx.globalAlpha = 1
    if (swimmer.id !== selectedFishId) return
    const rows = Art.silhouettes[type.shape]
    const width = Math.ceil(rows[0].length * scale) + 4
    const height = Math.ceil(rows.length * scale) + 4
    ctx.strokeStyle = "#85e7dc"
    ctx.strokeRect(Math.round(swimmer.x - width / 2) + 0.5,
                   Math.round(swimmer.y - height / 2) + 0.5, width, height)
  }

  Timer {
    interval: 33
    running: tank.visible && Style.duration(60) > 0
    repeat: true
    onRunningChanged: tank.frameAt = 0
    onTriggered: {
      const now = Date.now()
      const elapsed = tank.frameAt ? (now - tank.frameAt) / 1000 : 0.033
      tank.frameAt = now
      tank.tick(now, Math.max(0.016, Math.min(0.08, elapsed)))
    }
  }

  Canvas {
    id: backdrop
    width: 224
    height: 112
    smooth: false
    transform: Scale {
      xScale: tank.width / backdrop.width
      yScale: tank.height / backdrop.height
    }
    onPaint: Art.waterBackdrop(getContext("2d"), tank.sandDepth, tank.backgroundIndex, tank.lightingIndex)
  }

  Canvas {
    id: paint
    width: 224
    height: 112
    smooth: false
    transform: Scale {
      xScale: tank.width / paint.width
      yScale: tank.height / paint.height
    }
    onPaint: {
      const ctx = getContext("2d")
      ctx.clearRect(0, 0, width, height)
      ctx.globalAlpha = tank.lighting.ambient
      Art.waterMotion(ctx, tank.seconds, tank.sandDepth)
      ctx.globalAlpha = 1
      for (let i = 0; i < tank.school.length; i++) {
        const swimmer = tank.school[i]
        if (Art.fish[swimmer.type].shape !== "star" && Art.fish[swimmer.type].shape !== "crab")
          tank.drawResident(ctx, swimmer, i)
      }
      ctx.globalAlpha = tank.lighting.ambient
      for (let i = 0; i < tank.ornaments.length; i++) {
        const original = tank.ornaments[i]
        const item = tank.held && tank.held.index === i ? tank.held : original
        if (item.definition.name === "Bubbler") {
          const nozzle = Art.ornamentAnchor(item, 4 - item.definition.art.length * item.size / 2)
          Art.bubbles(ctx, nozzle.x, nozzle.y + 4, tank.seconds)
        }
        Art.drawDecoration(ctx, item)
      }
      ctx.globalAlpha = 1
      if (tank.editing && tank.ornaments[tank.selectedIndex])
        Art.outlineDecoration(ctx, tank.held || tank.ornaments[tank.selectedIndex])
      for (let i = 0; i < tank.school.length; i++) {
        const swimmer = tank.school[i]
        if (Art.fish[swimmer.type].shape === "star" || Art.fish[swimmer.type].shape === "crab")
          tank.drawResident(ctx, swimmer, i)
      }
      ctx.globalAlpha = tank.lighting.ambient
      for (const x of tank.floorWaste) {
        const y = Art.sandSurface(x, tank.sandDepth)
        Art.box(ctx, x - 1, y, 3, 1, "#583431")
        Art.box(ctx, x, y - 1, 1, 1, "#91603f")
      }
      for (const waste of tank.fallingWaste)
        Art.box(ctx, waste.x, waste.y, 2, 1, "#976947")
      for (const x of tank.floorFood) {
        const y = Art.sandSurface(x, tank.sandDepth)
        Art.box(ctx, x - 1, y - 1, 3, 1, "#ffcb7f")
        Art.box(ctx, x, y, 2, 1, "#cd8461")
      }
      for (const pellet of tank.food) {
        Art.box(ctx, pellet.x, pellet.y, 2, 1, "#ffcb7f")
        Art.box(ctx, pellet.x, pellet.y + 1, 1, 1, "#cd8461")
      }
      ctx.globalAlpha = 1
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: tank.held ? Qt.ClosedHandCursor : tank.editing ? Qt.OpenHandCursor : Qt.PointingHandCursor
    preventStealing: tank.editing
    function position(mouse) {
      return Qt.point(mouse.x * 224 / width, mouse.y * 112 / height)
    }
    onPressed: function(mouse) {
      const p = position(mouse)
      if (!tank.editing) return
      for (let i = tank.ornaments.length - 1; i >= 0; i--) {
        const item = tank.ornaments[i]
        const geometry = Art.ornamentGeometry(item.definition, item.size, item.angle)
        const dx = p.x - item.x
        const dy = p.y - item.y + geometry.height / 2
        if (Math.abs(dx * geometry.cos + dy * geometry.sin) > geometry.width / 2 + 3 ||
            Math.abs(-dx * geometry.sin + dy * geometry.cos) > geometry.height / 2 + 3) continue
        tank.held = Object.assign({}, item, { index: i, dx: item.x - p.x, dy: item.y - p.y })
        tank.decorationSelected(i)
        return
      }
      tank.decorationSelected(-1)
    }
    onPositionChanged: function(mouse) {
      const item = tank.held
      if (!item) return
      const p = position(mouse)
      const fitted = Art.fitOrnamentPosition(item.definition, item.size, item.angle, p.x + item.dx, p.y + item.dy)
      tank.held = Object.assign({}, item, fitted)
    }
    onReleased: function(mouse) {
      const item = tank.held
      if (item) {
        const original = tank.ornaments[item.index]
        if (original && (item.x !== original.x || item.y !== original.y))
          tank.decorationDropped(item.index, item.x, item.y)
        tank.held = null
      } else if (!tank.editing && containsMouse) {
        const p = position(mouse)
        tank.feed(p.x, p.y)
      }
    }
    onCanceled: tank.held = null
  }
}
