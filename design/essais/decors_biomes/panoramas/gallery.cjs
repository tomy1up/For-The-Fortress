const { fs, M, S, grid, xy } = require('./lib.cjs')
const data = M.map((m) => {
  let n = m.n,
    index =
      n <= 20
        ? ((n - 1) % 10) + 1
        : n === 40
          ? 40
          : n <= 39
            ? ((n - 1) % 10) + 21
            : n
  let gates =
    n > 40
      ? JSON.parse(fs.readFileSync('plateaux/' + n + '.json', 'utf8')).gates
      : grid(m).starts.map((v, k) => {
          let [x, y] = xy([0, v]),
            d = index === 22 ? [52, 78][k] : 0
          return { x: x - d, y: y - d / 2, d }
        })
  const stage = n<=40 ? '' : require('./scenes.json')[n] ? ' · Peinture complète' : ' · Étude assemblée'
  return [m.title + stage, gates]
})
const names = [
  'Le Gué',
  'Les Ardoises',
  'Les Marais',
  'Les Cendres',
  'La Citadelle',
  'Le Désert',
  'Les Mines',
  'Les Nuées',
  'La Côte',
  'La Nécropole',
]
async function build() {
  let tiles = []
  fs.mkdirSync('mini', { recursive: true })
  for (let m of M) {
    let n = m.n
    await S('plateaux/' + n + '.webp')
      .resize(256)
      .toFile('mini/' + n + '.webp')
  }
  for (let [k, n] of [1, 22, 45, 65, 91, 103, 124, 145, 164, 200].entries()) {
    let input = await S('plateaux/' + n + '.webp')
        .resize(480)
        .png()
        .toBuffer(),
      top = Math.floor(k / 2) * 331,
      left = (k % 2) * 487
    tiles.push(
      { input, top, left },
      {
        input: Buffer.from(
          '<svg xmlns="http://www.w3.org/2000/svg" width="480" height="31"><text x="8" y="21" font-family="Segoe UI" font-size="15" font-weight="bold" fill="#efcf91">' +
            n +
            '  ·  ' +
            M[n - 1].title +
            '</text></svg>',
        ),
        top: top + 300,
        left,
      },
    )
  }
  await S({
    create: { width: 967, height: 1655, channels: 3, background: '#101e22' },
  })
    .composite(tiles)
    .jpeg({ quality: 91 })
    .toFile('panorama.jpg')
  await S('../../prototype/assets/animations/enemy.neutral.wolf/walk_se.png')
    .resize(48 * 96, 96)
    .webp({ lossless: true })
    .toFile('loup.webp')
  fs.writeFileSync(
    'galerie.html',
    fs
      .readFileSync(__dirname + '/page.html', 'utf8')
      .replace('DATA_JSON', JSON.stringify(data))
      .replace('NAMES_JSON', JSON.stringify(names)),
  )
}
build()
