const {
  fs,
  S,
  xy,
  svg,
  M,
  grid,


  ease,
  D,
  camera,
  variant,
} = require('./lib.cjs')
// Position of the interior threshold in each trimmed drawing
const portals = {
  9: [
    [0.565, 0.87, 150],
    [0.51, 0.865, 156],
  ],
  10: [
    [0.54, 0.833, 151],
    [0.54, 0.846, 159],
  ],
  6: [
    [0.57, 0.82, 187],
    [0.5, 0.8, 177],
  ],
  7: [
    [0.535, 0.8, 140],
    [0.53, 0.825, 144],
  ],
  8: [
    [0.55, 0.82, 167],
    [0.57, 0.85, 165],
  ],
  3: [
    [0.6, 0.865, 166],
    [0.58, 0.82, 147],
  ],
  4: [
    [0.53, 0.81, 145],
    [0.55, 0.8, 150],
  ],
  5: [
    [0.6, 0.865, 142],
    [0.51, 0.91, 152],
  ],
}
const minor = {
  3: [6, 7, 4],
  4: [7, 6],
  5: [7, 6, 2],
  6: [7, 6],
  7: [6, 7, 2],
  8: [5, 6, 7],
  9: [6, 5, 7],
  10: [7, 4, 6],
}
async function render(m) {
  let b = Math.ceil(m.n / 20),
    i = (m.n - 1) % 20,
    dir = D + b + '/',
    dest = 'plateaux/' + m.n + '.webp'
  if (b <= 2) {
    const src = S(
      b === 1
        ? '../qaGue/foret' + (1 + (i % 10)) + '.png'
        : '../qaArdoises/col' + (m.n == 40 ? 40 : 21 + (i % 10)) + '.png',
    ).resize(1280, 800)
    const details = []
    if (b === 1 && ![0, 2].includes(i % 10)) {
      // Carry the shadow of the lintel across the exposed cut of the first tile.
      let [x, y] = xy([0, grid(m).starts[0]])
      details.push({
        input: svg(
          `<defs><radialGradient id="depth"><stop stop-color="#010609" stop-opacity=".97"/><stop offset=".46" stop-color="#010609" stop-opacity=".79"/><stop offset="1" stop-color="#010609" stop-opacity="0"/></radialGradient></defs><ellipse cx="${x - 12}" cy="${y - 6}" rx="40" ry="25" fill="url(#depth)"/>`,
        ),
      })
    }
    // Give exposed slots a solid footing against the root or rock beneath them.
    const footing = {5:0,6:0,15:0,16:0,23:1,28:1,33:1,38:1,40:1}[m.n]
    if (footing !== undefined) {
      const [x,y] = xy(m.slots[footing])
      const [cap,left,right] = b === 1 ? ['#898460','#544f35','#363a28'] : ['#78879a','#435067','#273448']
      details.push({input:svg(
        `<g transform="translate(${x} ${y})" stroke="#131d21" stroke-linejoin="round">
        <path d="M-30 4L0 19L30 4L30 8L0 23L-30 8Z" opacity=".38"/>
        <path d="M-29 0L0 14.5V21L-29 6.5Z" fill="${left}"/>
        <path d="M29 0L0 14.5V21L29 6.5Z" fill="${right}"/>
        <path d="M-29 0L0 -14.5L29 0L0 14.5Z" fill="${cap}"/>
        <path d="M-15 7.5v6M15 7.5v6" stroke-opacity=".65"/>
        </g>` )})
    }
    // The combat demo replaces terrain layers, including the game's yard.
    const [ex, ey] = xy(m.path.at(-2))
    const court = b === 1 ? 'gue/cour_gue.png' : 'ardoises/cour.png'
    details.push({
      input: await S('../../prototype/assets/decor/' + court)
        .resize(123, 54)
        .png()
        .toBuffer(),
      left: ex - 12,
      top: Math.round(ey - 5),
    })
    return src.composite(details).webp({ quality: 93 }).toFile(dest)
  }
  const sceneId = require('./scenes.json')[m.n]
  if (sceneId) {
    // All relief, structural openings and scenery share one projection.
    const [id, width, left, top, mouths, brightness] = sceneId
    const {cells, starts} = grid(m)
    const gates = starts.sort((a,b)=>a-b).map((v,k)=>{
      const [d,lip,ceiling] = mouths[k], [x,y] = xy([0,v])
      return {x:x-d, y:y-d/2, d, v, lip, ceiling}
    })
    if (starts.length !== mouths.length) throw Error('Entrées '+m.n)
    const out = await S(D+'scenes/'+id+'.webp').resize(width)
      .extract({left,top,width:1280,height:800})
      .modulate({brightness,saturation:0.87}).ensureAlpha().raw().toBuffer()
    return finish(m,b,i,dest,out,gates,()=>0.5,cells,{scene:id,objects:[],camera:{width,left,top},gates})
  }
  let seed = 390167 * m.n,
    r = () =>
      (seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0) / 4294967296
  let { cells, starts } = grid(m),
    layers = [],
    objects = [],
    gates = [],
    avoid = []
  const bg = variant(i)
  const scene = S(dir + 'terrasse' + bg + '.webp')
  const { sw, sh, sx, sy } = camera(await scene.metadata(), i)
  let base = await scene
    .resize(sw)
    .extract({ left: sx, top: sy, width: 1280, height: 800 })
    .modulate({
      brightness: [0, 0, 0, 0.98, 1, 0.92, 0.89, 1, 0.87, 0.91, 0.99][b],
    })
    .removeAlpha()
    .raw()
    .toBuffer()
  // Back the whole playable edge with one continuous bank. For the first
  // row of tiles, y + x / 2 = 503. Leave room for both jambs on the bank.
  const width = 919 + ((i * 37) % 50)
  const left = 906 - width
  const source = S(dir + 'rive.webp')
  const { data, info } = await source
    .clone()
    .raw()
    .toBuffer({ resolveWithObject: true })
  // Seat the mouths against the actual rock / root silhouette at each lane.
  let top = 0
  for (const v of starts) {
    const [ex] = xy([0, v])
    let rim = 0
    for (let dx = -44; dx <= 23; dx++) {
      let x = Math.round(((ex + dx - left) * info.width) / width),
        y = info.height - 1
      while (y > 0 && data[(y * info.width + x) * 4 + 3] < 170) y--
      rim = Math.max(rim, ((y + x / 2) * width) / info.width)
    }
    top = Math.min(top, Math.floor(489 - rim - left / 2))
  }
  // Foundations project beyond the face of the Citadel. Clear the near
  // tower as well as the road, including the recessed third breach.
  if (b === 5) top -= starts.length === 3 ? 36 : 34
  if (b === 6) top -= 28
  if (b === 8 && starts.length === 3) top -= starts[1] + 2 === starts[2] ? 53 : 30
  if (b === 9 && starts.length === 3) top -= 26
  const bank = await source
    .resize(width)
    .sharpen({ sigma: 1, m1: 0.65, m2: 1.25 })
    .modulate({
      brightness: [0, 0, 0, 0.74, 0.83, 0.76, 0.76, 0.78, 0.76, 0.69, 0.79][b],
    })
    .raw()
    .toBuffer({ resolveWithObject: true })
  // Join the banks in a narrow recess aligned with the near cliff.
  const recess = (x, y) => y - (b === 9 ? 220 + x * 0.32 : 440 - x * 0.27) -
    8 * Math.sin(x / 32) - 4 * Math.sin(x / 9) + Math.max(0, 262 - x) * 0.08
  if (b === 9 || b === 10) {
    for (let y = 0; y < bank.info.height; y++)
      for (let x = 0; x < width && x + left < 330; x++)
        bank.data[4 * (y * width + x) + 3] *=
          1 - ease((312 - x - left) / 44) * ease(recess(x + left, y + top) / 12)
  }
  const shadeRim = await S(bank.data, {
    raw: { width, height: bank.info.height, channels: 4 },
  })
    .extractChannel('alpha')
    .blur(8)
    .raw()
    .toBuffer()
  for (let y = 0; y < bank.info.height; y++)
    for (let x = 0; x < width; x++) {
      let X = x + left + 4,
        Y = y + top + 6
      if (X < 0 || Y < 0) continue
      for (let k = 0; k < 3; k++)
        base[3 * (1280 * Y + X) + k] *=
          1 - (0.46 * shadeRim[width * y + x]) / 255
    }
  layers.push({
    input: bank.data,
    raw: { width, height: bank.info.height, channels: 4 },
    left,
    top,
  })
  for (let [u, v] of cells.values())
    if (u >= 0) avoid.push([...xy([u, v]), 29, 16])
  for (let p of m.slots) {
    let [x, y] = xy(p)
    avoid.push([x, y - 19, 32, 39])
  }
  let end = xy(m.path.at(-2))
  avoid.push([end[0] + 53, end[1] - 10, 88, 64])
  let imgs = await Promise.all(
    Array.from({ length: 8 }, (_, j) => S(dir + j + '.webp').metadata()),
  )
  function prop(j, x, y, w, check = true) {
    if (check && y + x / 2 < 535) return false
    if (j >= 2) w = Math.min(w, (134 * imgs[j].width) / imgs[j].height)
    let hh = (w * imgs[j].height) / imgs[j].width
    if (
      check &&
      avoid.some(
        ([X, Y, W, H]) =>
          Math.abs(X - x) < W + w * 0.44 &&
          Math.abs(Y - y + hh * 0.5) < H + hh * 0.47,
      )
    )
      return false
    objects.push({ j, x, y, w, hh })
    avoid.push([x, y - hh * 0.48, w * 0.46, hh * 0.46])
    return true
  }
  starts.sort((a, b) => a - b)
  for (let [k, v] of starts.entries()) {
    let j =
        m.n === 134 ? k % 2 :
        b === 6 && starts.length === 3 ? (k === 0 ? 1 : 0) :
        b === 5 && starts.length > 1
          ? starts.length === 3
            ? 1
            : 0
          : (i + k + (b == 3 ? 0 : 1)) % 2,
      [cx, cy, w] = portals[b][j],
      close = starts.some((t) => Math.abs(t - v) == 2)
    // Fit the largest walkers without stretching the drawings. Adjacent
    // mouths share one bank, so stagger them along their own roads.
    const factor = [
      0,
      0,
      0,
      [1.34, 1.24],
      [1.24, 1.25],
      [1.4, 1.19],
      [1.29, 1.2],
      [1.21, 1.29],
      [1.18, 1.22],
      [1.25, 1.35],
      [1.18, 1.16],
    ][b][j]
    const gap = Math.min(
      ...starts.filter((t) => t !== v).map((t) => Math.abs(t - v)),
    )
    w *= Math.min(
      factor,
      gap === 2
        ? b === 6
          ? 0.92
          : 0.98
        : gap === 3
          ? b === 6
            ? 0.93
            : 1.0
          : gap === 4
            ? 1.12
            : 1.4,
    )
    w = Math.min(
      w,
      ((xy([0, v])[1] - 10) * imgs[j].width) / (cy * imgs[j].height),
    )
    let [x, y] = xy([0, v]),
      d =
        close && starts[k + 1] == v + 2
          ? 4
          : close && starts[k - 1] == v - 2
            ? 60
            : gap === 3
              ? 4 + k * 18
              : 13
    x -= d
    y -= d / 2
    let hh = (w * imgs[j].height) / imgs[j].width
    prop(j, x + w * (0.5 - cx), y + hh * (1 - cy), w, false)
    const scale=w/portals[b][j][2]
    const lip=[[21,30],[24,22],[32,20],[16,20],[22,23],[16,16],[21,18],[17,21]][b-3][j]*scale
    const ceiling=[[39,53],[51,57],[34,58],[56,66],[64,48],[58,72],[43,47],[52,58]][b-3][j]*scale
    gates.push({ x, y, v, d, j, scale,lip,ceiling })
  }
  let list = minor[b],
    pick = () => list[Math.floor(r() * list.length)]
  let flank = [0, 0, 0, 6, 7, 7, 3, 6, 5, 6, 4][b]
  for (let g of gates) {
    // Let the base disappear into the neighbouring bank, clear of the lane.
    if (!gates.some((other) => other.v > g.v && other.v - g.v <= 3))
      prop(flank, g.x - 65, g.y + 29, 41, false)
  }
  // Keep the walkable surface quiet. Scatter only on genuine interior cells.
  for (let p of m.trees) {
    if (p[0] > 3 && p[0] < 14 && p[1] >= 2 && p[1] <= 8.4 && r() < 0.32) {
      let [x, y] = xy(p)
      prop(pick(), x, y, 22 + r() * 12)
    }
  }
  objects.sort((a, b) => a.y - b.y)
  for (let { x, y, j, w, hh } of objects) {
    let input = await S(dir + j + '.webp')
      .resize(Math.round(w))
      .modulate({
        brightness: [0, 0, 0, 0.91, 0.96, 0.94, 0.91, 0.95, 0.92, 0.9, 0.96][b],
      })
      .png()
      .toBuffer()
    let shadow = Buffer.from(
      '<svg width="420" height="180" xmlns="http://www.w3.org/2000/svg"><defs><radialGradient id="s"><stop stop-color="#070814" stop-opacity=".85"/><stop offset="1" stop-color="#070814" stop-opacity="0"/></radialGradient></defs><ellipse cx="210" cy="90" rx="' +
        w * (j < 2 ? 0.73 : 0.65) +
        '" ry="' +
        w * (j < 2 ? 0.25 : 0.19) +
        '" fill="url(#s)"/></svg>',
    )
    layers.push(
      {
        input: shadow,
        left: Math.round(x - 210),
        top: Math.round(y - hh * 0.09 - 90),
      },
      { input, left: Math.round(x - w / 2), top: Math.round(y - hh) },
    )
  }
  let raw = { width: 1280, height: 800, channels: 3 }
  let out = await S(base, { raw }).composite(layers).raw().toBuffer()
  return finish(m,b,i,dest,out,gates,r,cells,{bg,camera:{sw,sh,sx,sy},gates,objects},recess)
}
async function finish(m,b,i,dest,out,gates,r,cells,metadata,recess) {
  const raw={width:1280,height:800}
  const {exposure,crossings}=require('./terrain.cjs')
  const lit=exposure(m,cells)
  const path=require('./pavage.cjs')(m,b,cells)
  // One lighting pass over both the paving and the land.
  const pools = Array.from(
    { length: 1280 },
    (_, x) =>
      Math.sin(x * 0.019 + i * 0.72) * 0.045 + Math.sin(x * 0.009 + i) * 0.04,
  )
  for (let y = 0; y < 800; y++)
    for (let x = 0; x < 1280; x++) {
      let z = 4 * (1280 * y + x),
        shade =
          (0.56 + 0.44 * ease(y / 168)) *
          (0.62 + 0.38 * ease((800 - y) / 191)) *
          (0.67 + 0.33 * ease((1280 - x) / 181)) *
          (0.69 + 0.31 * ease(x / 272))
      shade *=
        1 -
        0.41 *
          (1 - ease((y - 70) / 84)) *
          (1 - ease((x - 258) / 180) * ease((891 - x) / 195))
      if (recess && (b === 9 || b === 10) && x < 340)
        shade *= 1 - 0.61 * ease((340 - x) / 65) *
          ease((63 - Math.abs(recess(x,y) - 6)) / 54)
      if (recess && b === 10 && x < 310)
        shade *= 1 - 0.83 * ease((310 - x) / 80) *
          ease((recess(x,y) + 10) / 22) * ease((540 - y) / 123)
      shade *= 0.97 + pools[(x + (y >> 1)) % 1280] * ease((800 - y) / 250)
      shade *= .82 + .18 * lit(x,y)
      let alpha = path[z + 3] / 255,
        light = 1
      if (x < 730 && y < 366)
        for (let g of gates) {
          let dx = x - g.x,
            dy = y - g.y,
            u = dx * 0.5 + dy,
            v = dx * 0.5 - dy
          if (g.lip) {
            // Light falls on the floor and paving together. Lose the seams
            // and outlines in the recess before reaching the near jamb.
            const side = ease((dx + g.lip) / Math.min(12,g.lip*.42))
            // The deck continues into the recess behind the paving.
            if (m.n===164 || m.n===177) {
              const back = ease(((g.v===9?42:36)-dx)/18)
              shade *= 1 - .8*side*back*ease((dy+93)/35)*ease((15-u)/34)
            }
            if (Math.abs(v) > 42 || u > 42) continue
            const floor = side * ease((42 - Math.abs(v)) / 26) *
              ease((u + 110) / 80) * ease((g.ceiling + dy) / 48)
            shade *= 1 - 0.66 * floor * (1 - ease((u + 19) / 51))
            const depth = Math.min(42, Math.max(12,g.lip - 5))
            alpha *= side * ease((u + depth) / (depth + 17))
            light = Math.min(light, 0.09 + 0.91 * ease((u + 24) / 59))
            continue
          }
          if (Math.abs(v) > 19 || u > 35) continue
          let t = ease((u + 14) / 45)
          alpha *= ease((u + 19) / 16)
          light = Math.min(light, 0.065 + 0.935 * t)
        }
      if (alpha) {
        let noise =
          Math.sin(x * 0.32 + y * 0.45) * 0.014 +
          Math.sin(x * 0.08 - y * 0.16) * 0.025
        light *= 0.9 + noise + out[z + 1] / 1530
        light *= 0.86 + (out[z]+out[z+1]) / 1580
        alpha *= 0.93
      }
      for (let c = 0; c < 3; c++)
        out[z + c] = Math.min(
          255,
          shade * (out[z + c] * (1 - alpha) + path[z + c] * alpha * light),
        )
    }
  const canvas=S(out, { raw: { ...raw, channels: 4 } })
  if(metadata.scene===1101)canvas.composite([{input:crossings()}])
  await canvas
    .removeAlpha()
    .webp({ quality: 97 })
    .toFile(dest)
  fs.writeFileSync(
    'plateaux/' + m.n + '.json',
    JSON.stringify(metadata),
  )
}
fs.mkdirSync('plateaux', { recursive: true })
;(async () => {
  if (process.argv[4]) {
    for (let n of process.argv.slice(2)) await render(M[n - 1])
    return
  }
  for (let m of M.slice(+process.argv[2] - 1, +process.argv[3])) await render(m)
})()
