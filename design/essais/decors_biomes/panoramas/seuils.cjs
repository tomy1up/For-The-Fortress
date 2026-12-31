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
  let checked = 0
  for (let b = 1; b <= 10; b++) {
    let sheet = createCanvas(1256, 1000),
      p = sheet.getContext('2d')
    for (let i = 0; i < 20; i++) {
      let n = (b - 1) * 20 + i + 1,
        source = await loadImage('plateaux/' + n + '.webp')
      let gates = vm.runInContext('show(' + n + ');maps[n-1][1]', ctx)
      p.save()
      p.translate(Math.floor(i / 10) * 628, 100 * (i % 10))
      p.fillStyle = '#ffe'
      p.font = '12px Arial'
      p.fillText(n + '', 0, 50)
      for (let [k, u] of large.entries()) {
        ctx.giant = u
        for (let dx of [-5, 0, 12, 30, 'last']) {
          if (dx === 'last') {
            for (let g of gates) {
              const t = g.d + 34
              frame((t + 29.01) / 0.042)
              const rgba = c.getImageData(
                g.x + t - 43,
                g.y + t * 0.5 - 68,
                86,
                60,
              ).data
              let visible = 0
              for (let z = 3; z < rgba.length; z += 4)
                if (rgba[z] > 128) visible++
              if (visible < 300) throw Error([n, g.x, k, t, visible])
              checked++
            }
            continue
          }
          frame((dx + 29.01) / 0.042)
          for (let [j, g] of gates.entries()) {
            let a = c.getImageData(
                g.x + dx - 45,
                g.y + dx * 0.5 - 73,
                90,
                90,
              ).data,
              total = 0
            for (let z = 3; z < a.length; z += 4) if (a[z] > 50) total++
            if (total < 50) throw Error([n, j, k, dx, total])
            checked++
            if (k > 1 || dx !== 12) continue
            let x = 25 + j * 200 + k * 99
            for (let src of [source, canvas])
              p.drawImage(src, g.x - 37, g.y - 80, 98, 98, x, 0, 98, 98)
          }
        }
      }
      p.restore()
    }
    fs.writeFileSync('controle' + b + '.jpg', sheet.toBuffer('image/jpeg', 93))
  }
  const maps = vm.runInContext('maps', ctx)
  const rows = []
  for (const [i, [title, gates]] of maps.entries()) {
    const n = i + 1
    const terrain = await loadImage('plateaux/' + n + '.webp')
    const row = createCanvas(1260, 196),
      p = row.getContext('2d')
    const combat = await loadImage('combat/' + n + '.webp')
    p.drawImage(combat, 295, 49, 945, 565, 0, 0, 325, 195)
    vm.runInContext('show(' + n + ')', ctx)
    for (const [j, g] of gates.entries()) {
      for (const [k, sprite] of [null, large[0], large[1]].entries()) {
        ctx.giant = sprite
        if (k) frame(41 / 0.042)
        const x = 332 + j * 310 + k * 102
        for (const src of k ? [terrain, canvas] : [terrain])
          p.drawImage(src, g.x - 40, g.y - 111, 101, 150, x, 20, 101, 150)
      }
    }
    fs.mkdirSync('revue', { recursive: true })
    fs.writeFileSync('revue/' + n + '.jpg', row.toBuffer('image/jpeg', 95))
    rows.push(
      `<article id="m${n}"><a href="galerie.html#${n}">${n} · ${title}</a>　<a href="combat/${n}.webp">Combat 1:1</a>　<a href="plateaux/${n}.webp">Décor 1:1</a><br><img loading="lazy" src="revue/${n}.jpg" width="1260" height="196" alt="Mission ${n}"></article>`,
    )
  }
  fs.writeFileSync(
    'revue.html',
    `<!doctype html><meta charset="utf-8"><title>Revue des 200 missions</title><style>body{background:#101a1c;color:#eedfc5;font:16px system-ui;max-width:1260px;margin:auto}a{color:#b7dfd9}article{padding:10px 0;border-top:1px solid #57625a}img{max-width:100%;height:auto}nav{padding:16px 0}</style><h1>Revue des 200 missions</h1>Combat puis, pour chaque passage, seuil libre, Colosse champion et Golem de magma. Les sorties sont simulées à partir des sprites du jeu. Cliquer sur un titre pour les animer dans l’atlas.<nav>${Array.from({ length: 10 }, (_, i) => '<a href="#m' + (20 * i + 1) + '">' + (20 * i + 1) + '–' + (20 * i + 20) + '</a>').join('　')}</nav>${rows.join('')}`,
  )
  console.log(checked)
})()
