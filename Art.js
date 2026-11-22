.pragma library

var fish = [
  { name: "Goldfish", colors: ["#f18d3c", "#ffd77a", "#a54b39"], shape: "round", speed: 12, prey: true },
  { name: "Neon tetra", colors: ["#5458ab", "#53f9ec", "#fe6586"], shape: "slim", speed: 26 },
  { name: "Clownfish", colors: ["#ff9851", "#fff1dc", "#75404e"], shape: "striped", speed: 16 },
  { name: "Angelfish", colors: ["#c09eff", "#efe1ff", "#5e5196"], shape: "angel", speed: 10 },
  { name: "Piranha", colors: ["#829aab", "#ef6470", "#4c5669"], shape: "piranha", speed: 21, predator: true },
  { name: "Reef shark", colors: ["#719db6", "#d7edf0", "#435b81"], shape: "shark", speed: 17 },
  { name: "Sea star", colors: ["#d96a5d", "#ffc487", "#994e65"], shape: "star" },
  { name: "Crab", colors: ["#d97854", "#ffd08a", "#703a49"], shape: "crab", speed: 6 },
  { name: "Lime glow danio", colors: ["#548367", "#afdd80", "#44696a"], glow: ["#7dff22", "#f0ff9d", "#30c567"], shape: "slim", speed: 24 },
  { name: "Pink glow tetra", colors: ["#a45183", "#f2a5c9", "#643c75"], glow: ["#ff2eb2", "#ffd1fa", "#b438f4"], shape: "slim", speed: 22 },
  { name: "Orange glow barb", colors: ["#c17652", "#f5bc86", "#8d4e67"], glow: ["#ff7433", "#ffe89c", "#eb3176"], shape: "round", speed: 16 },
  { name: "Blue glow angelfish", colors: ["#526abc", "#a3c5ec", "#514c90"], glow: ["#32c0ff", "#bafaff", "#6251ff"], shape: "angel", speed: 13 }
]

var lightingModes = [
  { name: "Lights on", ambient: 1, tint: "", border: "#527585" },
  { name: "Lights off", ambient: 0.28, tint: "rgba(2, 6, 17, 0.76)", border: "#2c4158", resting: true },
  { name: "Blacklight", ambient: 0.45, tint: "rgba(20, 8, 49, 0.71)", border: "#7056a4", ultraviolet: true, resting: true }
]

var decorations = [
  { name: "Kelp", x: 23, y: 96, art: ["..g....", ".gg..g.", "..gg.g.", "..lg.g.", "g.l.gg.", ".gl.gl.", ".gg.l..", "..g.l..", "..ggg..", ".ggggg."], colors: {g:"#286861",l:"#6bc49a"} },
  { name: "Coral", x: 78, y: 98, art: ["...p...p...", "p..pp..p..p", "p...p.pp.p.", ".p..ppp..p.", ".pp..l..pp.", "...p.l.p...", "....plp....", ".....l.....", "...ppppp..."], colors: {p:"#e4779c",l:"#ffa9b2"} },
  { name: "Treasure chest", x: 128, y: 101, art: ["..gggggggg..", ".gwwwwwwwwg.", "gwwggggwwwwg", "gggggggggggg", "dwwwggwwwwgd", "dwwwgkwwwwgd", "dwwwwwwwwwgd", ".dddddddddd."], colors: {g:"#e9bc66",w:"#935247",d:"#57394b",k:"#392537"} },
  { name: "Skull", x: 172, y: 103, art: [
    ".....dddddd.....",
    "...ddiiiiildd...",
    "..diiiihhiilld..",
    ".diiihiiiiillld.",
    ".diiiiiiiiillld.",
    ".diiddddlddddld.",
    ".didkkkkdkkkkdd.",
    ".didkkkldkkkldd.",
    "..dddkkldkkdd...",
    "..diildkklldd...",
    "...dildkdild....",
    "...diddlldld....",
    "...dltktktkd....",
    "...dlttttlld....",
    "....ddllldd.....",
    "......ddd......."
  ], colors: {d:"#514b50",i:"#d3c4a5",h:"#f2e3c2",l:"#a89880",k:"#211f30",t:"#e2d1ad"} },
  { name: "Danger sign", x: 193, y: 97, art: ["kkkkkkkkkkk", "kyyyyyyyyyk", "kyyykkyyyyk", "kyyykkyyyyk", "kyyykkyyyyk", "kyyyyyyyyyk", "kyyykkyyyyk", "kyyyyyyyyyk", "kkkkkkkkkkk", "....ww.....", "....ww.....", "....ww....."], colors: {k:"#372b38",y:"#f4bd51",w:"#8e674f"} },
  { name: "Bubbler", x: 211, y: 104, art: ["..llll..", ".lddddl.", "ldldlddl", "dddddddd", ".dddddd."], colors: {l:"#7ba6b0",d:"#405d76"} },
  { name: "Rock arch", x: 107, y: 97, art: ["...rrrrrr...", "..rlrrlrrr..", ".rrr..rrrrr.", ".rr....rlrr.", "rrl.....rrl.", "rlr......rrr", "rrr......rrr"], colors: {r:"#596079",l:"#8a8da1"} },
  { name: "Sea star", x: 52, y: 104, art: ["....p....", "....p....", ".p..p..p.", "..ppppp..", "...plp...", "..pp.pp..", "..p...p.."], colors: {p:"#bc6c77",l:"#ffc1a0"} },
  { name: "River stones", art: ["....ggg.....", "...gllgg....", ".gglgggg.gg.", "glgggggggllg", "gggggggggggg"], colors:{g:"#626d76",l:"#9ba7a5"} },
  { name: "Slate tower", art: ["....ll.....", "...lgll....", "...lggll...", "..lggggl...", "..lglgggl..", ".lgllggggl.", ".lggggglgl.", "llggggggggl", "ggggggggggg"], colors:{g:"#434f6b",l:"#7785a0"} },
  { name: "Boulder", art: ["....llll....", "..llggggll..", ".lgllgggggl.", "llgggggggggl", "lggggggggggl", "gggggggggggg"], colors:{g:"#676477",l:"#aaa2aa"} },
  { name: "Java fern", art: ["g........g.", ".lg.....gl.", "..lg...gl..", "g..lg.gl..g", ".gg.lg..gg.", "...llgll...", "....lgl....", "....lgl....", "...bbbb...."], colors:{g:"#428465",l:"#a1c77a",b:"#727065"} },
  { name: "Amazon sword", art: [".....l.....", "....glg....", ".g..glg..g.", ".gg.glg.gg.", "..ggglggg..", "...gglgg...", "....glg....", "....glg....", "...bbbbb..."], colors:{g:"#51924e",l:"#a0bf60",b:"#706252"} },
  { name: "Sea fan", art: ["p..p..p..p.", "p.p.p.p.p.p", ".pp.pp.pp.p", ".p.pp.pppp.", "..pplpppp..", "...plppp...", "....lpp....", "....lp.....", "...bbbbb..."], colors:{p:"#b460b8",l:"#e298d8",b:"#6f576c"} },
  { name: "Anemone", art: ["p.p..p.p..p", "p..p.p.p.p.", ".p.pppp.pp.", "..plllppp..", "...lllp....", "....llp....", "...bbbbb..."], colors:{p:"#cf6f8c",l:"#f7b397",b:"#7b536c"} },
  { name: "Sailing ship", art: ["......p.......", "......pss.....", ".....sp.ss....", "....ssp.sss...", "...sssp.ssss..", "..ssssp.ssss..", "......p.......", "wwwwwwwwwwwwww", ".wlllwlllwllw.", "..wwwwwwwwww.."], colors:{p:"#9f6d5d",s:"#f1d2ab",w:"#774958",l:"#d3956e"} },
  { name: "Shipwreck", art: ["....w..........", "....ww.........", ".....w....l....", ".....lw...ww...", "wwww..w..wwwwww", ".wllww.wwwlllw.", "..wwll.wwllww..", "...www.wwww...."], colors:{w:"#70505c",l:"#cb906c"} },
  { name: "Anchor", art: ["....ggg....", "....g.g....", "....ggg....", "..ggggggg..", ".....g.....", "g....g....g", "gg...g...gg", ".gg..g..gg.", "..ggggggg..", "....ggg...."], colors:{g:"#9bafba"} },
  { name: "Nautical star", art: [".....l.....", "....lll....", "....lgl....", "lllllglllll", ".lgglglggl.", "..lglglgl..", "...lgggl...", "..lgl.lgl..", "..l.....l.."], colors:{l:"#f3c97f",g:"#a66d60"} },
  { name: "Chained diver", art: [
    "....bbbb....", "...blllb....", "..blggglb...", "..bgkkkgb...", "..bgkkkgb...",
    "..blggglb...", "...bbbbbr...", "..jjjjjjjr..", ".jjjjjjjjrr.",
    ".j.jjjjjj.j.", ".h.jjjjjj.h.", "...dd.dd....", "...dd.dd....", "..ddd.ddd..."
  ], colors:{b:"#695548",l:"#c69556",g:"#67b6b8",k:"#234052",r:"#997446",j:"#596958",d:"#3a4355",h:"#aa9176"}, chain:true }
]

var silhouettes = {
  round: [".......ddd.....", "......daaad....", "d....daaaaad...", "dd..daaaaaabd..", "daadaaaaaabkbd.", "daaadaaaaabbbd.", "dd..daaaaabbd..", "d....ddaaadd...", ".......ddd....."],
  slim: ["d......ddd.....", "dd...ddaaadd...", "daaddbbbbbbkd..", "daacccccccbbbd.", "dd...ddaaadd...", "d......ddd....."],
  striped: [".......ddd.....", "d....daabaad...", "dd..daaabaabd..", "dbadaabbaaakbd.", "daadaabbaaabbd.", "dd..daaabaad...", "d.....ddbdd...."],
  angel: [".......d.......", "......da.d.....", ".....daada.....", "d...daabaad....", "dd.dabbaabkd...", "dabaaabbbbdb...", "dd.dabbbaad....", "d...daabaad....", ".....da.d.d....", "......d........"],
  piranha: [".......ddd.....", "d....daaaaad...", "dd..daaaaaaad..", "daddaaaaakbd...", "daadabbbbbddddd", "dd..dbbbbbdkkdd", "d....ddbbbbddd.", ".......dddd...."],
  crab: [
    ".................ddd...",
    "................dbbad.d",
    "d.d.............daaadad",
    "dad...dbbd.dbbd.daaaad.",
    ".add..bkkb.bkkb.dabbd..",
    "..dda..dkd..dkddaddd...",
    "...dd.daabdaad.dad.....",
    "....ddabaabaaadda......",
    "...ddaabaaaabaadd......",
    "..d..dabaaaaaad..d.....",
    ".d..d.dddddddd.d..d....",
    ".d.d..d......d..d.d...."
  ],
  crabSnap: [
    ".................ddddd.",
    "................dbbbbad",
    "dd..............daaaaad",
    "dad...dbbd.dbbd.dabbbd.",
    ".add..bkkb.bkkbddaaaa..",
    "..dda..dkd..dkdaddd....",
    "...dd.daabdaadadd......",
    "....ddabaabaaadd.......",
    "...ddaabaaaabaadd......",
    "..d..dabaaaaaad..d.....",
    ".d..d.dddddddd.d..d....",
    ".d.d..d......d..d.d...."
  ],
  star: [".....d.....", ".....a.....", "....aaa....", "d...aba...d", ".aaaaaaaaa.", "..aaabaaa..", "...ababa...", "...aaaaa...", "..aa...aa..", "..d.....d.."],
  shark: [".........d...............", "........daa..............", "d......daaaa.............", "dd....daaaaaaddddd.......", "daaaddaaaaaaaaaaaaadddd..", "daaaaaaaaaaaaaaaaaaakbbdd", "ddaabbbbbbbbbbbbbbbbbbbbd", "d.....dbbbbbbbbbbbbbddddd", ".......daaddddddddd......", "........dd..............."]
}

function box(ctx, x, y, w, h, color) {
  ctx.fillStyle = color
  ctx.fillRect(Math.round(x), Math.round(y), w, h)
}

var adultMeals = 60
var appetiteCooldownMs = 24 * 60 * 60 * 1000
var floorFoodCapacity = 32

function isSwimmingFish(type) {
  return fish[type].shape !== "star" && fish[type].shape !== "crab"
}

function appetiteAfterPellet(resident, now) {
  if (resident.fullUntil > now) return {}
  var pellets = resident.fullUntil > 0 ? 1 : (resident.appetitePellets || 0) + 1
  return pellets >= 2 ? { appetitePellets: 0, fullUntil: now + appetiteCooldownMs } :
                        { appetitePellets: pellets, fullUntil: 0 }
}
var wasteWarning = 10
var wasteDanger = 16
var wasteCapacity = 32
var toxicExposureLimit = 120
var predationCooldownMs = 24 * 60 * 60 * 1000
var seaStarStepMs = 10 * 60 * 1000
var defaultSandDepth = 11
var minSandDepth = 5
var maxSandDepth = 26

function fishScale(type, meals) {
  var maturity = Math.max(0, Math.min(1, meals / adultMeals))
  var adultIncrease = type.shape === "shark" ? 0.48 : 0.68
  return 1 + adultIncrease * (2 * maturity - maturity * maturity)
}

function canHunt(hunter, prey) {
  if (!hunter || !prey) return false
  var hunterType = fish[hunter.type]
  var preyType = fish[prey.type]
  return hunterType.predator === true && preyType.prey === true &&
    hunter.meals >= 45 && fishScale(hunterType, hunter.meals) >= fishScale(preyType, prey.meals) * 1.15
}

function sprite(ctx, rows, colors, x, y, reverse, scale) {
  scale = scale || 1
  var width = rows[0].length
  for (var row = 0; row < rows.length; row++) {
    for (var col = 0; col < rows[row].length; col++) {
      var color = colors[rows[row][col]]
      if (!color) continue
      var pixel = reverse ? width - col - 1 : col
      var left = Math.round(x + pixel * scale)
      var top = Math.round(y + row * scale)
      var right = Math.round(x + (pixel + 1) * scale)
      var bottom = Math.round(y + (row + 1) * scale)
      box(ctx, left, top, right - left, bottom - top, color)
    }
  }
}

function drawFish(ctx, type, x, y, reverse, time, index, scale, snapping, ultraviolet) {
  var rows = type.shape === "crab" && snapping ? silhouettes.crabSnap : silhouettes[type.shape]
  var fluorescent = ultraviolet && type.glow
  var colors = fluorescent || type.colors
  var palette = { a:colors[0], b:colors[1], c:colors[2], d:colors[2], k:"#172638" }
  var halfWidth = rows[0].length * scale / 2
  var halfHeight = rows.length * scale / 2
  if (fluorescent) {
    var alpha = ctx.globalAlpha
    var width = Math.round(halfWidth * 2)
    var height = Math.round(halfHeight * 2)
    ctx.globalAlpha = alpha * 0.11
    box(ctx, x - halfWidth - 3, y - halfHeight + 1, width + 6, height - 2, colors[2])
    box(ctx, x - halfWidth, y - halfHeight - 3, width, height + 6, colors[0])
    ctx.globalAlpha = alpha * 0.16
    box(ctx, x - halfWidth - 1, y - halfHeight, width + 2, height, colors[0])
    ctx.globalAlpha = alpha
  }
  sprite(ctx, rows, palette, x - halfWidth, y - halfHeight, reverse, scale)
  if (type.shape === "star" || type.shape === "crab") return
  var tail = rows[0].length * scale / 2 - scale
  var flutter = Math.floor(time * 8 + index) % 2
  box(ctx, x + (reverse ? tail : -tail), y - 1 + flutter, 2, 1, colors[0])
}

function ornamentGeometry(definition, size, angle) {
  var radians = (angle || 0) * Math.PI / 180
  var cos = Math.cos(radians)
  var sin = Math.sin(radians)
  var width = definition.art[0].length * size
  var height = definition.art.length * size
  return {
    width: width, height: height, cos: cos, sin: sin,
    halfX: Math.ceil((Math.abs(cos) * width + Math.abs(sin) * height) / 2 - 0.00001),
    halfY: Math.ceil((Math.abs(sin) * width + Math.abs(cos) * height) / 2 - 0.00001)
  }
}

function fitOrnamentPosition(definition, size, angle, x, y) {
  var geometry = ornamentGeometry(definition, size, angle)
  var minX = geometry.halfX + 2
  var minY = Math.ceil(geometry.height / 2 + geometry.halfY + 5)
  var maxY = Math.floor(geometry.height / 2 - geometry.halfY + 109)
  return {
    x: Math.max(minX, Math.min(224 - minX, Math.round(x))),
    y: Math.max(minY, Math.min(maxY, Math.round(y)))
  }
}

function ornamentAnchor(item, verticalOffset) {
  var geometry = ornamentGeometry(item.definition, item.size, item.angle)
  return {
    x: Math.round(item.x - geometry.sin * verticalOffset),
    y: Math.round(item.y - geometry.height / 2 + geometry.cos * verticalOffset)
  }
}

var rotatedOrnaments = {}

function rotatedPixels(item, geometry) {
  var key = item.definition.name + ":" + item.size + ":" + item.angle
  if (rotatedOrnaments[key]) return rotatedOrnaments[key]

  var art = item.definition.art
  var runs = []
  // Sample destination pixels in the sprite's coordinate system and group
  // adjacent pixels of the same color for subsequent animation frames.
  for (var y = -geometry.halfY; y <= geometry.halfY; y++) {
    var dy = y + 0.5 - (geometry.height % 2 ? 0.5 : 0)
    var previous = null
    var start = -geometry.halfX
    for (var x = -geometry.halfX; x <= geometry.halfX; x++) {
      var dx = x + 0.5
      var col = Math.floor((geometry.cos * dx + geometry.sin * dy + geometry.width / 2) / item.size)
      var row = Math.floor((-geometry.sin * dx + geometry.cos * dy + geometry.height / 2) / item.size)
      var color = x < geometry.halfX && art[row] && item.definition.colors[art[row][col]]
      if (color === previous) continue
      if (previous) runs.push({ x: start, y: y, width: x - start, color: previous })
      previous = color
      start = x
    }
  }
  rotatedOrnaments[key] = runs
  return runs
}

function drawDecoration(ctx, item) {
  var art = item.definition.art
  var geometry = ornamentGeometry(item.definition, item.size, item.angle)
  var height = geometry.height
  var width = geometry.width
  var centerY = item.y - height / 2
  if (item.definition.chain) {
    var foot = ornamentAnchor(item, height / 2 - 2)
    for (var y = foot.y; y < 107; y += 3) {
      box(ctx, foot.x, y, 2, 1, "#b1b5bd")
      box(ctx, foot.x + 1, y + 1, 1, 2, "#68788a")
    }
    box(ctx, foot.x - 3, 106, 7, 2, "#697486")
  }
  if (!item.angle) {
    sprite(ctx, art, item.definition.colors, item.x - width / 2, centerY - height / 2, false, item.size)
    return
  }

  var runs = rotatedPixels(item, geometry)
  for (var i = 0; i < runs.length; i++) {
    var run = runs[i]
    box(ctx, item.x + run.x, Math.floor(centerY) + run.y, run.width, 1, run.color)
  }
}

function outlineDecoration(ctx, item) {
  var geometry = ornamentGeometry(item.definition, item.size, item.angle)
  var left = Math.round(item.x - geometry.halfX)
  var top = Math.round(item.y - geometry.height / 2 - geometry.halfY)
  ctx.strokeStyle = "#85e7dc"
  ctx.strokeRect(left - 1.5, top - 1.5, geometry.halfX * 2 + 3, geometry.halfY * 2 + 3)
}

var backgrounds = [
  { name:"Open water", shades:["#153c54", "#16435c", "#153e58", "#12364f", "#102f47", "#102b41", "#10273b"], waterline:"#347589" },
  { name:"Coral reef", shades:["#166071", "#197486", "#1a647f", "#195971", "#1a4c66", "#203e60", "#223551"], waterline:"#60b3b3", scenery:"#3c657b" },
  { name:"Freshwater river", shades:["#3a6164", "#396e68", "#34635d", "#2b5654", "#234749", "#1f4245", "#1e373d"], waterline:"#79a597", scenery:"#3d5754" },
  { name:"Kelp forest", shades:["#285762", "#2b6567", "#26585c", "#204c54", "#1b414d", "#163543", "#142e3e"], waterline:"#69a499", scenery:"#225457" },
  { name:"Deep-sea trench", shades:["#252e54", "#272f52", "#20284d", "#1b2143", "#151b39", "#131833", "#11152c"], waterline:"#485274", scenery:"#202846" }
]

function backgroundScenery(ctx, theme, index) {
  if (index === 1 || index === 2 || index === 4) {
    for (var bank = 0; bank < 8; bank++) {
      var x = bank * 31 - 9
      var peak = index === 4 ? 28 + (bank * 27 % 45) : 62 + (bank * 13 % 22)
      for (var band = 0; band < 6; band++)
        box(ctx, x - band * 3, peak + band * 4, 9 + band * 6, 112 - peak - band * 4, theme.scenery)
      if (index === 1) {
        for (var stem = 0; stem < 3; stem++) {
          var tip = peak - 4 - (bank + stem * 7) % 13
          box(ctx, x + stem * 4, tip, 2, peak - tip + 6, "#4c6c83")
          box(ctx, x + stem * 4 - 2, tip + 3, 5, 2, "#4c6c83")
        }
      }
    }
  }
  if (index === 3) {
    for (var frond = 0; frond < 10; frond++) {
      var base = 8 + frond * 24
      var height = 32 + frond * 17 % 64
      for (var rise = 0; rise < height; rise += 3) {
        var sway = Math.round(Math.sin(rise / 13 + frond) * 6)
        box(ctx, base + sway, 107 - rise, 2, 3, theme.scenery)
        if (rise % 12 === 0)
          box(ctx, base + sway - (rise % 24 === 0 ? 7 : 0), 107 - rise, 8, 2, theme.scenery)
      }
    }
  }
}

function waterBackdrop(ctx, sandDepth, backgroundIndex, lightingIndex) {
  var theme = backgrounds[backgroundIndex] || backgrounds[0]
  var shades = theme.shades
  for (var band = 0; band < shades.length; band++)
    box(ctx, 0, band * 16, 224, 16, shades[band])
  backgroundScenery(ctx, theme, backgroundIndex)
  box(ctx, 0, 2, 224, 1, theme.waterline)
  sand(ctx, sandDepth)
  var lighting = lightingModes[lightingIndex] || lightingModes[0]
  if (lighting.tint) box(ctx, 0, 0, 224, 112, lighting.tint)
  if (lighting.ultraviolet) {
    box(ctx, 8, 3, 208, 1, "#6649a5")
    box(ctx, 32, 3, 160, 1, "#a885ea")
  }
}

function waterMotion(ctx, time, sandDepth) {
  for (var ray = 0; ray < 5; ray++) {
    var offset = Math.round(Math.sin(time * 0.6 + ray) * 4)
    for (var step = 0; step < 11; step++) {
      box(ctx, 8 + ray * 48 + step + offset, 5 + step * 6, 18 - step, 6, "rgba(156, 227, 239, 0.035)")
    }
  }
  for (var grain = 0; grain < 43; grain++) {
    var x = (grain * 73 + 12) % 224
    var y = 10 + (grain * 31 + Math.floor(time * (grain % 3 + 1))) % 86
    if (y < sandSurface(x, sandDepth))
      box(ctx, x, y, grain % 8 === 0 ? 2 : 1, 1, grain % 5 === 0 ? "#6b9a98" : "#28556a")
  }
}

function sandSurface(x, depth) {
  var column = Math.floor(Math.max(0, Math.min(223, x)) / 2)
  return 112 - depth + Math.round(Math.sin(column * 0.16) * 1.5 + Math.sin(column * 0.37))
}

function sand(ctx, depth) {
  var shades = ["#d5b08a", "#ac8778", "#8b6d69", "#6d575e", "#554650"]
  for (var column = 0; column < 112; column++) {
    var x = column * 2
    var surface = sandSurface(x, depth)
    var thickness = 112 - surface
    for (var layer = 0; layer < shades.length; layer++) {
      var start = surface + Math.ceil(thickness * layer / shades.length)
      var end = surface + Math.ceil(thickness * (layer + 1) / shades.length)
      if (end <= start) continue
      box(ctx, x, start, 2, end - start, shades[layer])
      var grain = (column * 17 + layer * 47) % 11
      if (grain < 4) {
        var shade = Math.max(0, Math.min(4, layer + (grain % 2 ? 1 : -1)))
        box(ctx, x + grain % 2, start + (column * 3) % (end - start), 1, 1, shades[shade])
      }
    }
    if (column % 5 === 0)
      box(ctx, x, surface - 1, 1 + column % 2, 1, "#e7c69d")
  }
}

function bubbles(ctx, x, y, time) {
  for (var index = 0; index < 7; index++) {
    var distance = (time * (11 + index % 3) + index * 13) % 94
    var yy = y - 4 - distance
    if (yy < 5) continue
    var xx = x + Math.sin(distance / 8 + index) * (1 + distance / 22)
    var diameter = distance > 35 ? 3 : 2
    box(ctx, xx + 1, yy, diameter - 1, 1, "#a5e3df")
    box(ctx, xx, yy + 1, 1, diameter - 1, "#78aebd")
    box(ctx, xx + diameter, yy + 1, 1, diameter - 1, "#477e98")
    box(ctx, xx + 1, yy + diameter, diameter - 1, 1, "#619cb3")
  }
}
