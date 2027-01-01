const vm = require('vm'),
  { fs, S } = require('./lib.cjs'),
  { createCanvas, loadImage } = require('@napi-rs/canvas')
const canvas = createCanvas(1280, 800),
  c = canvas.getContext('2d')
let els = {},
  frame
function el(id) {
  return (els[id] ??= {
    children: [],
    classList: { toggle() {} },
    getContext: () => c,
    append(a) {
      this.children.push(a)
    },
    replaceChildren() {
      this.children = []
    },
    click() {
      this.onclick()
    },
  })
}
;(async () => {
  let code = fs
    .readFileSync('galerie.html', 'utf8')
    .split('<script>')[1]
    .split('</script>')[0]
  let ctx = vm.createContext({
    document: {
      querySelector: el,
      getElementById: el,
      createElement: tag => tag === 'canvas' ? createCanvas(128,128) : el(Math.random()),
    },
    history: { replaceState() {} },
    location: { hash: '' },
    Image: class {},
    cancelAnimationFrame() {},
    requestAnimationFrame(f) {
      frame = f
    },
    performance: { now: () => 0 },
  })
  vm.runInContext(code.replace('const giant = new Image()', 'var giant'), ctx)
  let large = []
  for (let name of ['0_5', '0_14', '1_5', '0_7', '1_7', '0_10', '1_10'])
    large.push(await loadImage('grand' + name + '.webp'))
  els.acteur.value = 'x'
  els.acteur.selectedOptions = [{ text: 'test' }]
  vm.runInContext('large=true;mode="play"', ctx)
  // Probe the empty space between the painted jamb and the walker.
  // A second vertical crop used to remove the Golem's fist here (mission 46).
  const probe = createCanvas(128 * 12, 128 * 4)
  probe.naturalWidth = probe.width
  probe.getContext('2d').fillRect(0, 0, probe.width, probe.height)
  function checkOpening(n, gates) {
    ctx.giant = probe
    for (const step of [-12, 0, 10]) {
      for (const g of gates) {
        // Test the near side in isolation. Other walkers can legitimately
        // cover this area when their lane is closer to the camera.
        ctx.gate = g
        vm.runInContext('maps[n-1][1]=[gate]',ctx)
        frame((step + 29.01) / 0.042)
        ctx.allGates = gates
        vm.runInContext('maps[n-1][1]=allGates',ctx)
        const points = g.front
        for (let y = Math.floor(g.y) - 22; y <= g.y - 8; y += 2) {
          const jamb = points[y-points[0][1]][0]
          const edge = jamb - 1
          if (c.getImageData(edge, y, 1, 1).data[3] > 0)
            throw Error(['Débordement sur le montant', n, g.v, step, edge, y].join(' '))
          const u = g.ceiling < 51 ? Math.max(0, Math.min(1, (step + 11) / 16)) : 1
          const h=Math.floor(g.y)-y-16
          const aperture=step>0 ? null : h>=0 ? g.opening[h] : [0,g.opening[0][1]-2*Math.min(0,h+(g.drop||0))]
          const left = Math.ceil(Math.max(jamb + 2, g.x + step - 62, aperture?.[0]??0))
          const width = Math.min(Math.floor(g.x),aperture?.[1]??1280) - left
          if (width <= 0) continue
          const line = c.getImageData(left, y, width, 1).data
          for (let j = 0; j < width; j++)
            if (line[j * 4 + 3] < 250 * u*u*(3-2*u) * Math.min(1, (step + 26) / 22))
              throw Error(['Découpe dans le passage', n, g.v, step, left + j, y].join(' '))
        }
      }
    }
  }
  const stats = [],
    out = 'natif'
  fs.mkdirSync(out, { recursive: true })
  const first = +process.argv[2] || 1,
    last = +process.argv[3] || 200
  for (let n = first; n <= last; n++) {
    const source = await loadImage('plateaux/' + n + '.webp')
    const gates = vm.runInContext('show(' + n + ');maps[n-1][1]', ctx)
    checkOpening(n, gates)
    if (process.argv.includes('--seuils')) continue
    const whole = createCanvas(1280, 800),
      w = whole.getContext('2d')
    const reel = createCanvas(7 * 112, 7 * 98 * gates.length),
      p = reel.getContext('2d')
    w.drawImage(source, 0, 0)
    for (let [k, u] of large.entries()) {
      ctx.giant = u
      let previous = gates.map(() => 0)
      for (let dx = -26; dx < Math.max(...gates.map((g) => g.d)) + 44; dx++) {
        frame((dx + 29.01) / 0.042)
        if (k === (n - 1) % 7 && dx === 12) w.drawImage(canvas, 0, 0)
        for (let [j, g] of gates.entries()) {
          if (dx >= g.d + 44) continue
          let x = Math.round(g.x + dx),
            y = Math.round(g.y + dx / 2)
          let pixels = c.getImageData(x - 44, y - 71, 89, 79).data,
            area = 0
          for (let a = 3; a < pixels.length; a += 4) if (pixels[a] > 128) area++
          const row = (stats[n] ??= {
            n,
            count: 0,
            entrances: gates.length,
            alerts: [],
          })
          row.count++
          if (
            dx >= 1 &&
            dx <= g.d + 34 &&
            (area < 320 || area < previous[j] * 0.79)
          )
            row.alerts.push([k, j, dx, area])
          previous[j] = area
          const t = [-9, 0, 6, 12, 20, 30, g.d + 34].indexOf(dx)
          if (t < 0) continue
          const left = Math.round(g.x + Math.max(0, dx - 14)) - 42,
            top = Math.round(g.y + Math.max(0, dx - 14) / 2) - 75
          for (let pic of [source, canvas])
            p.drawImage(
              pic,
              left,
              top,
              112,
              98,
              t * 112,
              (7 * j + k) * 98,
              112,
              98,
            )
        }
      }
    }
    fs.writeFileSync(out + '/' + n + '.jpg', whole.toBuffer('image/jpeg', 96))
    fs.writeFileSync(out + '/s' + n + '.jpg', reel.toBuffer('image/jpeg', 95))
    console.log(n, stats[n].alerts.length)
  }
  if (process.argv.includes('--seuils')) return console.log('Seuils vérifiés', first, last)
  fs.writeFileSync(
    out + '/bilan' + first + '.json',
    JSON.stringify(stats.filter(Boolean)),
  )
})()
