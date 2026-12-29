const { fs, S, M, grid, xy, svg, D, variant, camera } = require('./lib.cjs')
;(async () => {
  let layers = []
  for (let b = 3; b <= 10; b++)
    for (let bg of [0, 'B']) {
      let name = D + b + '/terrasse' + bg + '.webp',
        meta = await S(name).metadata()
      let paths = []
      for (let m of M.slice(b * 20 - 20, b * 20)) {
        let i = (m.n - 1) % 20
        if (variant(i) !== bg) continue
        let { cells } = grid(m),
          { sw, sh, sx, sy } = camera(meta, i)
        let draw = (p) =>
          'M' +
          p
            .map(([x, y]) =>
              [((x + sx) * 1280) / sw, ((y + sy) * 800) / sh].join(','),
            )
            .join('L') +
          'Z'
        for (let [u, v] of [...cells.values(), ...m.slots]) {
          if (u < 0) continue
          let [x, y] = xy([u, v])
          paths.push(
            draw([
              [x - 28, y],
              [x, y - 14],
              [x + 28, y],
              [x, y + 14],
            ]),
          )
        }
        paths.push(
          draw([
            [943, 492],
            [1000, 462],
            [1080, 503],
            [1023, 534],
          ]),
        )
      }
      let input = await S(name)
        .resize(1280, 800, { fit: 'fill' })
        .composite([
          {
            input: svg(
              '<path d="' + paths.join('') + '" fill="#00ffff" opacity=".46"/>',
            ),
          },
        ])
        .png()
        .toBuffer()
      layers.push({
        input: await S(input).resize(420).png().toBuffer(),
        top: ((b - 3) % 4) * 264,
        left: bg ? 420 : 0,
      })
      if ((b === 6 && bg) || (b === 10 && bg)) {
        await S({
          create: { width: 840, height: 1056, channels: 3, background: '#111' },
        })
          .composite(layers)
          .toFile('enveloppe' + b + '.jpg')
        layers = []
      }
    }
})()
