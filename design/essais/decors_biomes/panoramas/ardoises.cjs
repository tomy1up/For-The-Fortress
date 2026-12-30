// Run from dist/qaArdoises. Keep the original foreground, reposition only the ridge.
const S = require('sharp'),
  M = require(process.cwd() + '/maps.json')
let xy = (u, v) => [658 + 27 * (u - v), 174 + 13.5 * (u + v)]
;(async () => {
  for (const n of [23,24,26,27,28,29,30,40]) {
    let m = M[n - 21],
      seed = 884 * n,
      r = () => (seed = (seed * 16807) % 2147483647) / 2147483647
    let file = 'art' + ([22, 27].includes(+n) ? 200 + Number(n) : n) + '.png'

    let out = await S(file).resize(1280).removeAlpha().raw().toBuffer()
    let [scale, X, Y] = {
      22: [1, 22, -36],
      23: [1, 16, -15],
      24: [1, 60, -27],
      25: [0.84, 93, 0],
      26: [0.7, 168, 45],
      27: [1, 0, -94],
      28: [1, 21, -33],
      29: [0.66, 203, 49],
      30: [1, 19, -13],
      40: [1, 27, -1],
    }[n]
    let width = Math.round(1280 * scale),
      layer = await S(file).resize(width).removeAlpha().raw().toBuffer()
    if (n != 26 && n != 29) {
      let base = Buffer.from(out)
      if (n == 24) {
        base = await S(file)
          .resize(1420)
          .extract({ left: 0, top: 0, width: 1280, height: 800 })
          .removeAlpha()
          .raw()
          .toBuffer()
        X = 0
        Y = -49
      }
      if (n == 30 || n == 40)
        out = await S(file)
          .resize(1280)
          .extract({ left: 0, top: 0, width: 1280, height: 732 })
          .extend({ top: 68, bottom: 0, left: 0, right: 0 })
          .removeAlpha()
          .raw()
          .toBuffer()
      for (let y = 0; y < 800; y++)
        for (let x = 0; x < 1280; x++) {
          // Transition in bare ground, above the trees, flagpoles and ice.
          let end =
            n == 30 || n == 40
              ? Math.min(450, 395 + x * 0.14)
              : n == 27
                ? 320
                : n == 28
                  ? 408
                  : n == 24
                    ? 392
                    : 378
          if (y > end) continue
          let mix = smooth((end - y) / (n == 30 || n == 40 ? 15 : 46))
          for (let j = 0; j < 3; j++)
            out[(y * 1280 + x) * 3 + j] = Math.round(
              (1 - mix) * out[(y * 1280 + x) * 3 + j] +
                mix *
                  base[(Math.min(799, y - Y) * 1280 + Math.abs(x - X)) * 3 + j],
            )
        }
    } else
      for (let y = Math.max(0, Y); y < 490; y++)
        for (let x = X; x < Math.min(1280, width + X); x++) {
          let f = Math.max(
            0,
            Math.min(
              1,
              (x - X) / 60,
              (width + X - x) / 80,
              (490 - y) / 95,
              (y - Y) / 24,
              x < 270 || x > 850 ? (365 - y) / 65 : 1,
            ),
          )
          if (n == 27)
            f = Math.max(
              0,
              Math.min(1, (x - X) / 60, (width + X - x) / 80, (350 - y) / 45),
            )
          if (n == 26 || n == 29)
            f = Math.max(
              0,
              Math.min(
                1,
                (x - X) / 63,
                (width + X - x) / 75,
                (420 - y) / 55,
                (y - Y) / 24,
              ),
            )
          let l = x / 2,
            t = y / 2
          let top =
            n == 29
              ? Math.max(63, 92 - (l - 135) * 0.24)
              : 113 - (l - 130) * 0.28
          let bot = n == 29 ? 212 - (l - 130) * 0.27 : 220 - (l - 130) * 0.28
          f = Math.min(
            1,
            Math.max(0, (l - 108) / 18),
            Math.max(0, (406 - l) / 20),
            Math.max(0, (t - top) / 6),
            Math.max(0, (bot - t) / 10),
          )
          // Resolve the spare pool of lantern light and camp edge with the slate floor layer.
          if (x < 446 && y > 314) {
            let a =
              smooth((x - 265) / 23) *
              smooth((446 - x) / 30) *
              smooth((y - 314) / 16) *
              smooth((420 - y) / 20)
            for (let j = 0; j < 3; j++) {
              let i = 3 * (y * 1280 + x) + j
              out[i] = Math.round(out[i] * (1 - a) + out[i + 3 * 170] * a)
            }
          }
          f *= smooth(
            (n == 26 ? 342 - y : 332 - y) / 19 + Math.max(0, (x - 318) / 25),
          )
          f = f * f * (3 - 2 * f)
          for (let j = 0; j < 3; j++) {
            let p = 3 * (y * 1280 + x) + j
            out[p] = Math.round(
              out[p] * (1 - f) + layer[3 * ((y - Y) * width + x - X) + j] * f,
            )
          }
        }
    for (let y = 0; y < 800; y++)
      for (let x = 0; x < 1280; x++) {
        let light =
          0.925 -
          0.54 * Math.max(0, (160 - y) / 160) ** 1.5 -
          0.43 * Math.max(0, (y - 540) / 260) -
          0.21 * Math.max(0, (300 - x) / 300)
        for (let j = (y * 1280 + x) * 3, k = j + 3; j < k; j++)
          out[j] = Math.round(out[j] * light)
      }
    let dark = ''
    let depths = {
      22: [0, 18],
      23: [0, 10],
      25: [0, 16],
      28: [0, 13],
      29: [0, 0, 9],
      30: [0, 12],
      40: [0, 10],
    }[n]
    depths ??= [0, 0, 0]
    let a = new Map(),
      edges = '',
      bricks = '',
      chinks = '',
      joint = ''
    for (let j = 1; j < m.path.length; j++) {
      if (!m.path[j - 1] || !m.path[j]) continue
      let [u, v] = m.path[j - 1],
        [x, y] = m.path[j]
      while (u != x || v != y) {
        a.set(u + ',' + v, [u, v])
        u += Math.sign(x - u)
        v += Math.sign(y - v)
      }
      a.set(x + ',' + y, [x, y])
    }
    m.path
      .filter((p) => p && p[0] === 0)
      .forEach(([u, v], i) => {
        if (depths[i]) a.set('-1,' + v, [-1, v])
      })
    for (let [u, v] of a.values()) {
      let [x, y] = xy(u, v),
        p = [
          [x, y - 13.5],
          [x + 27, y],
          [x, y + 13.5],
          [x - 27, y],
        ]
      for (let [j, [du, dv]] of [
        [0, -1],
        [1, 0],
        [0, 1],
        [-1, 0],
      ].entries()) {
        let z = 'M' + p[j] + 'L' + p[(j + 1) % 4]
        if (a.has([u + du, v + dv].join(','))) {
          if (j < 2) joint += z
          continue
        }
        if (u === 0 && j === 3) continue
        edges += z
        for (let h = 0; h < 3; h++) {
          let l = r(),
            X = p[j][0] * (1 - l) + p[(j + 1) % 4][0] * l,
            Y = p[j][1] * (1 - l) + p[(j + 1) % 4][1] * l
          chinks +=
            '<path d="M' +
            [X, Y] +
            'l2 -1 3 1 -2 1z" fill="#584528" opacity=".58"/>'
        }
      }
      let flip = r() > 0.5 ? -1 : 1
      bricks +=
        '<g transform="translate(' +
        x +
        ' ' +
        y +
        ') scale(' +
        flip +
        ' 1)"><path d="M0 -13.5L27 0 0 13.5 -27 0Z" fill="' +
        ['#cdb891', '#c5b188', '#c8ae8a', '#d1b994', '#cdb490'][
          Math.floor(r() * 5)
        ] +
        '" stroke="#b48b52" stroke-width=".7"/><path d="M-13.5 -6.75L-5 -3 1 .8 7 3.5 13.5 6.75 M-6.75 -3.4l-7 4 -6.5 2.8 M6.75 3.4l8 -4 5.5 -2.8" fill="none" stroke="#936338" stroke-width=".85"/><path d="M-18 4l10 -5 5 2 -10 5Z M5 -9l4 2 -10 5 -4 -2Z" fill="#ffe5aa" opacity=".35"/></g>'
    }
    let svg = (s) =>
      Buffer.from(
        '<svg xmlns="http://www.w3.org/2000/svg" width="2560" height="1600" viewBox="0 0 1280 800">' +
          s +
          '</svg>',
      )
    let road = svg(
      '<path d="' +
        edges +
        '" stroke="#342312" stroke-width="4" fill="none" stroke-linejoin="round"/>' +
        '<g opacity=".92">' +
        bricks +
        '</g>' +
        '<path d="' +
        joint +
        '" stroke="#946339" stroke-width="1" fill="none"/>' +
        chinks +
        '<defs><linearGradient id="l" x1="32%" x2="82%" y1="25%" y2="78%"><stop stop-color="#090905"/><stop offset="1" stop-color="#261604" stop-opacity="0"/></linearGradient></defs>' +
        dark,
    )
    let shadow = await S(
      svg(
        '<path d="' +
          edges +
          '" stroke="#140e0a" opacity=".6" stroke-width="7" fill="none"/>',
      ),
    )
      .resize(1280)
      .blur(2)
      .png()
      .toBuffer()

    let combined = await S(out, {
      raw: { width: 1280, height: 800, channels: 3 },
    })
      .composite([
        { input: shadow },
        { input: await S(road).resize(1280).png().toBuffer() },
      ])
      .removeAlpha()
      .raw()
      .toBuffer({ resolveWithObject: true })
    let result = combined.data,
      c = combined.info.channels
    function smooth(x) {
      x = Math.max(0, Math.min(1, x))
      return x * x * (3 - 2 * x)
    }
    let gates = m.path.filter((p) => p && p[0] === 0)
    for (let [i, p] of gates.entries()) {
      let [ex, ey] = xy(...p)
      for (let y = Math.floor(ey) - 50; y < ey + 50; y++)
        for (let x = ex - 70; x < ex + 82; x++) {
          let u = (x - ex) * 0.5 + (y - ey),
            v = (x - ex) * 0.5 - (y - ey)
          if (Math.abs(v) > 26 || u > 55 || u < -60) continue
          let a = (x + 1280 * y) * c,
            b = (x + 1280 * y) * 3
          let distance = u + depths[i],
            reveal = smooth((distance + 13) / 31),
            lum = smooth((distance + 11) / 43)
          let falloff =
            (1 - smooth((Math.abs(v) - 11) / 15)) *
            smooth((distance + 38) / 26) *
            (1 - smooth((distance - 1) / 34))
          for (let j = 0; j < 3; j++) {
            let base = out[b + j],
              lit = result[a + j],
              shade = [4, 7, 13][j]

            let ground = base + (lit - base) * reveal * (0.145 + 0.855 * lum)
            let amount = (n == 29 ? 0.68 : 0.27) * falloff
            result[a + j] = Math.round(ground * (1 - amount) + shade * amount)
          }
        }
    }
    await S(result, { raw: { width: 1280, height: 800, channels: c } })
      .png()
      .toFile('col' + n + '.png')
  }
})()
