const fs = require('fs'),
  S = require('sharp'),
  M = require('./maps.json')
const xy = ([u, v]) => [658 + 27 * (u - v), 174 + 13.5 * (u + v)]
const D = require('path').join(__dirname, '/')
const palette = [
  null,
  null,
  null,
  ['#c39462', '#886446', '#ebc18e', '#302420'],
  ['#b28b76', '#684c48', '#f1b188', '#281922'],
  ['#c9b394', '#84715d', '#f6ddad', '#292637'],
  ['#e1bd7f', '#986037', '#fee3a2', '#643627'],
  ['#b3977b', '#755341', '#e4bc96', '#2c1f1b'],
  ['#dac9aa', '#9f8569', '#fff1da', '#4c4658'],
  ['#cba779', '#775e42', '#f3d996', '#403629'],
  ['#b6a695', '#685669', '#ebe2cf', '#32243a'],
]
const svg = (s) =>
  Buffer.from(
    '<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="800">' +
      s +
      '</svg>',
  )
const clamp = (t) => Math.max(0, Math.min(1, t)),
  ease = (t) => clamp(t) ** 2 * (3 - 2 * clamp(t))
function grid(m) {
  let cells = new Map(),
    starts = []
  for (let j = 0; j < m.path.length; j++) {
    let p = m.path[j],
      q = m.path[j + 1]
    if (!p) continue
    let [x, y] = p
    if (!m.path[j - 1]) {
      starts.push(y)
      for (let z = -4; z < 0; z++) cells.set([z, y].join(), [z, y])
    }
    cells.set(p.join(), p)
    if (q)
      while (x != q[0] || y != q[1]) {
        x += Math.sign(q[0] - x)
        y += Math.sign(q[1] - y)
        cells.set([x, y].join(), [x, y])
      }
  }
  return { cells, starts }
}
function road(b, cells, r) {
  let [base, joint, hi, line] = palette[b],
    body = '',
    edges = '',
    chips = '',
    light = ''
  for (let [u, v] of cells.values()) {
    let [x, y] = xy([u, v]),
      p = [
        [x, y - 13.5],
        [x + 27, y],
        [x, y + 13.5],
        [x - 27, y],
      ]
    for (let [i, [dx, dy]] of [
      [0, -1],
      [1, 0],
      [0, 1],
      [-1, 0],
    ].entries()) {
      if (cells.has([u + dx, v + dy].join())) continue
      edges += 'M' + p[i] + 'L' + p[(i + 1) % 4]
      if (r() > 0.65 && u > 0) {
        let a = r(),
          X = p[i][0] * a + p[(i + 1) % 4][0] * (1 - a),
          Y = p[i][1] * a + p[(i + 1) % 4][1] * (1 - a)
        chips +=
          '<path d="M' + X + ' ' + Y + 'l3 -1 3 2 -4 1Z" fill="' + joint + '"/>'
      }
    }
    let s = r() > 0.5 ? 1 : -1
    let seams =
      b === 3 || b === 9
        ? 'M-18 -4.5L9 9M-9 -9L18 4.5M-21 -2L-19 -1M18 2L20 3'
        : b === 8
          ? 'M0 -13.5L0 13.5M-27 0L27 0'
          : 'M-13.5 -6.75L13.5 6.75M-6.75 -3.4L-20.25 3.4M6.75 3.4L20.25 -3.4'
    body +=
      '<g transform="translate(' +
      x +
      ' ' +
      y +
      ') scale(' +
      s +
      ' 1)"><path d="M-27 0L0 -13.5L27 0 0 13.5Z" fill="' +
      base +
      '" stroke="' +
      joint +
      '" stroke-width=".9"/><path d="M-25 0L0 -12 23 0 0 12Z" opacity="' +
      r() * 0.22 +
      '" fill="' +
      (r() > 0.5 ? hi : joint) +
      '"/><path d="' +
      seams +
      '" stroke="' +
      joint +
      '" stroke-width=".85" fill="none"/><path d="M-24 0L0 -12" stroke="' +
      hi +
      '" opacity=".65"/></g>'
  }
  return (
    '<path d="' +
    edges +
    '" stroke="#110c14" stroke-width="9" opacity=".22" fill="none" stroke-linejoin="round"/>' +
    body +
    '<path d="' +
    edges +
    '" stroke="' +
    line +
    '" stroke-width="1.8" fill="none" stroke-linejoin="round"/>' +
    chips
  )
}
module.exports = { fs, S, xy, M, grid, svg, road, clamp, ease, D }
