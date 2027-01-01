const { fs, M, S, grid, xy } = require('./lib.cjs')
const contours = require('./avant_plan.json')
const scenes = require('./scenes.json')
const references = new Map()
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
  // Profiles sampled from native captures, starting 70 px above the
  // threshold, over a 100 px span. Reproject from the first camera of each scene.
  const [id,width,left,top] = scenes[n] || [index,1280,0,0]
  if (!references.has(id)) references.set(id,{n,width,left,top,gates})
  const ref = references.get(id)
  const profiles = contours[ref.n]
  if (profiles?.length !== gates.length) throw Error('Contours '+n)
  gates.forEach((g,j)=>{
    if(n<=40) g.ceiling=(n<=20?[70,78,74,60,78,80,74,77,80,40]:
      [g.x<500?77:58,72,65,58,68,39,80,57,38,64])[(n-1)%10]
    const anchor = ref.gates[j]
    const scale = width/ref.width
    g.front = profiles[j].map((x,i)=>[
      Math.ceil((Math.floor(anchor.x)-80+x+ref.left)*scale-left),
      Math.round((Math.floor(anchor.y)-70+i*100/(profiles[j].length-1)+ref.top)*scale-top)
    ])
  })
  const stage = n<=40 ? '' : require('./scenes.json')[n] ? ' · Peinture complète' : ' · Étude assemblée'
  return [m.title, gates, stage]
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
  const aperture = require('./ouverture.cjs')
  for (const {n} of M) {
    const pixels = await S('plateaux/'+n+'.webp').removeAlpha().raw().toBuffer()
    for (const [j,g] of data[n-1][1].entries()) {
      g.opening = aperture(pixels,g)
      // In these recessed doorways the far wall ends above the road.
      // Let the forward fist clear it before the shoulder crosses the sill.
      if(([25,35].includes(n) && j===1) || [104,107,110,120].includes(n)){
        const wall=n<100 ? 14 : 45
        const right=g.opening[wall][1]
        g.farEdge=g.opening.slice(0,wall).map(row=>row[1])
        for(let i=wall-1;i>=0;i--){
          g.opening[i][1]=Math.max(g.opening[i][1], Math.min(g.x+42,right+2*(wall-i)))
        }
      }
      if(n===29 || n===39){
        // The first lantern hangs lower. The other two end above the
        // far-side flare of the floor, which is lit even inside the tunnel.
        if(j===0) g.drop=7
        else {
          const edge=j===1 ? [22,21,20,19,18,17,16,15,14,13] : [25,24,23,22,21,20,19,18,17,16,15]
          edge.forEach((offset,i)=>g.opening[i][1]=g.x+offset)
        }
      }
    }
  }
  fs.writeFileSync('occultation.json', JSON.stringify(data.map(([,g])=>g)))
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
