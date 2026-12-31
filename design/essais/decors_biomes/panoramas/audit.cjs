const { fs, M, xy, grid, S } = require('./lib.cjs')
const assert = require('node:assert/strict')
const html = fs.readFileSync('galerie.html', 'utf8')
const script = html.split('<script>')[1].split('</script>')[0]
const data = JSON.parse(script.split('const maps=')[1].split(',names=')[0])
new Function(script)
let passages = 0,
  stale = [],
  modes = ['plateaux', 'combat', 'mini'],
  high = []
;(async () => {
  assert.equal(data.length, 200)
  for (let m of M) {
    let n = m.n,
      starts = grid(m).starts
    let [title, gates] = data[n - 1]
    assert.equal(title, m.title)
    assert.equal(gates.length, starts.length)
    for (let g of gates) {
      let v = (658 - g.x - g.d) / 27
      assert(starts.includes(v))
      let [x, y] = xy([0, v])
      assert.equal(g.y + g.d / 2, y)
      assert(g.d + 44 + 29 < 156)
      for (let t = -10; t <= g.d + 44; t++) {
        let X = g.x + t,
          Y = g.y + t * 0.5
        // In the Godot review the 28 × 24 number is centred on its opening.
        if (gates.length > 1) for (const badge of gates) {
          const touches = Math.abs(X - badge.x) <= 57 &&
            Y - 66 <= badge.y - 80 && Y + 5 >= badge.y - 104
          assert(!touches, 'Numéro sur une unité, mission ' + n)
        }
        // The foreground jamb clips the sprite in both viewers. Check the
        // contact shadow separately since it can extend past the jamb.
        const jamb = Math.min(...g.front.map(([fx]) => fx))
        const left = Math.min(X - 22, Math.max(jamb, X - 43))
        assert(left > 302 && X + 43 < 946 && Y + 5 < 608 && Y - 68 > 0)
        assert(Math.abs(X - x - 2 * (Y - y)) < 0.001)
      }
      passages++
    }
    for (let mode of modes) {
      let path = mode + '/' + n + '.webp',
        info = await S(path).metadata()
      assert.equal(info.width, mode === 'mini' ? 256 : 1280)
      assert.equal(info.height, mode === 'mini' ? 160 : 800)
      if (
        mode !== 'plateaux' &&
        fs.statSync(path).mtimeMs <
          fs.statSync('plateaux/' + n + '.webp').mtimeMs
      )
        stale.push(path)
    }
    // Timestamps miss captures started before a repaint and saved after it.
    // This strip is outside the HUD, the road and the fortress.
    const [battle, terrain] = await Promise.all(
      ['combat', 'plateaux'].map((dir) =>
        S(dir + '/' + n + '.webp')
          .extract({ left: 310, top: 508, width: 473, height: 87 })
          .removeAlpha()
          .raw()
          .toBuffer(),
      ),
    )
    let delta = 0
    for (let i = 0; i < terrain.length; i++)
      delta += Math.abs(battle[i] - terrain[i])
    assert(
      delta / terrain.length < 2,
      'Cadrage du combat à vérifier pour la mission ' + n,
    )
    if (n > 40) {
      let { objects } = JSON.parse(
        fs.readFileSync('plateaux/' + n + '.json', 'utf8'),
      )
      for (let o of objects) if (o.y - o.hh < 0) high.push([n, o.j])
    }
  }
  console.log({ passages, stale: stale.length, first: stale[0], high })
  assert(!stale.length)
  assert(!high.length)
})()
