// Run from dist/qaArdoises. Keep the original foreground, reposition only the ridge.
const S = require('sharp'),
  M = require(process.cwd() + '/maps.json')
let xy = (u, v) => [658 + 27 * (u - v), 174 + 13.5 * (u + v)]
;(async () => {
  for (const n of [23,24,26,27,28,29,30,40]) {
    if (process.argv[2] && !process.argv.slice(2).includes(String(n))) continue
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
      26: [642/1280, 198, 33],
      27: [1, 0, -94],
      28: [1, 21, -40],
      29: [702/1280, 205, 31],
      30: [1, 19, -17],
      40: [1, 27, -12],
    }[n]
    const width = Math.round(1280 * scale)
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
                ? 365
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
    } else {
      // One uniform camera for all three openings. Join on bare slate only.
      const ridge = await S(__dirname+'/scenes/ardoises'+n+'.webp')
        .resize(width).removeAlpha().raw().toBuffer()
      const base=Buffer.from(out)
      const lift=n===29?50:75
      for(let y=0;y<800;y++) for(let x=0;x<1280;x++){
        const end=(n===26?314:344)-Math.max(0,x-400)*0.14
        const start=n===29?75+Math.max(0,600-x)*0.19:Math.max(33,104-(x-250)*0.32)
        const a=smooth((end-y)/20)*smooth((y-start)/(n===26?4:10))*
          smooth((x-(n===26?262:235))/32)*smooth(((n===29?748:820)-x)/(n===29?25:55))
        const shift=Math.round(lift*smooth((800-y)/180))
        for(let j=0;j<3;j++){
          const p=3*(y*1280+x)+j
          const bg=base[p+3*1280*shift]
          out[p]=a ? Math.round(bg*(1-a)+ridge[3*((y-Y)*width+x-X)+j]*a) : bg
        }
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
    depths = require("./galeries.json")[n] ?? depths ?? [0, 0, 0]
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
        for(let k=1;k<=Math.ceil(depths[i]/27);k++) a.set(-k+','+v, [-k,v])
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
      for (let y = Math.floor(ey) - 88; y < ey + 50; y++)
        for (let x = ex - 130; x < ex + 82; x++) {
          let u = (x - ex) * 0.5 + (y - ey),
            v = (x - ex) * 0.5 - (y - ey)
          if (Math.abs(v) > (n===26||n===29?80:26) || u > 55 || u < -125) continue
          let a = (x + 1280 * y) * c,
            b = (x + 1280 * y) * 3
          let distance = u + depths[i],
            reveal = (n===26||n===29) ? smooth((distance+22)/30) : smooth((distance + 13) / 31),
            lum = (n===26||n===29) ? smooth((distance+20)/40) : smooth((distance + 11) / 43)
          let falloff =
            (1 - smooth((Math.abs(v) - 11) / 15)) *
            smooth((distance + 38) / 26) *
            (1 - smooth((distance - 1) / 34))
          for (let j = 0; j < 3; j++) {
            let base = out[b + j],
              lit = result[a + j],
              shade = [4, 7, 13][j]

            let ground = base + (lit - base) * reveal * (0.145 + 0.855 * lum)
            let amount = (n == 29 ? 0.42 : 0.27) * falloff
            if (n===29 || n===26) {
              // The cool reflected light dies away behind the sill.
              const recess = smooth((42-Math.abs(x-ex+depths[i]))/14) *
                smooth((10-distance)/32)*smooth((distance+75)/26)
              amount=Math.max(amount,0.68*recess)
            }
            result[a + j] = Math.round(ground * (1 - amount) + shade * amount)
          }
        }
    }
    await S(result, { raw: { width: 1280, height: 800, channels: c } })
      .png()
      .toFile('col' + n + '.png')
  }
})()
