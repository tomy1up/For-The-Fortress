const { fs, S, xy, M, grid, svg } = require('./lib.cjs')
async function sheet(b) {
  for (let type of ['portes', 'vue']) {
    let layers = [],
      w = type == 'vue' ? 245 : 270,
      h = type == 'vue' ? 153 : 124
    for (let m of M.slice(b * 20 - 20, b * 20)) {
      let src = 'plateaux/' + m.n + '.webp',
        idx = (m.n - 1) % 20,
        p = S(src)
      if (type == 'portes') {
        let pts = grid(m).starts.map((v) => xy([0, v])),
          x = Math.min(...pts.map((t) => t[0])),
          X = Math.max(...pts.map((t) => t[0])),
          y = Math.min(...pts.map((t) => t[1])),
          Y = Math.max(...pts.map((t) => t[1]))
        p.extract({
          left: x - 97,
          top: Math.round(y - 115),
          width: X - x + 169,
          height: Math.round(Y - y + 166),
        })
      }
      layers.push({
        input: await p
          .resize(w, h, { fit: 'contain', background: '#111' })
          .png()
          .toBuffer(),
        top: h * Math.floor(idx / 4),
        left: (idx % 4) * w,
      })
    }
    await S({
      create: { width: w * 4, height: h * 5, channels: 3, background: '#111' },
    })
      .composite(layers)
      .jpeg({ quality: 89 })
      .toFile(type + b + '.jpg')
  }
}
;(async () => {
  for (let b of process.argv.slice(2)) await sheet(+b)
})()
