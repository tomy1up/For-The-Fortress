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
// Two adjacent tiles may be different arms of a hairpin.
function dividers(m, cells) {
  let lines = ''
  for (const [x, y] of cells.values()) {
    if (x < 0) continue
    for (const [u, v] of [
      [1, 0],
      [0, 1],
    ]) {
      if (!cells.has([x + u, y + v].join())) continue
      if (
        m.path.some((p, i) => {
          const q = m.path[i + 1]
          return (
            p &&
            q &&
            Math.min(p[0], q[0]) <= x &&
            Math.min(p[1], q[1]) <= y &&
            Math.max(p[0], q[0]) >= x + u &&
            Math.max(p[1], q[1]) >= y + v
          )
        })
      )
        continue
      const [a, h] = xy([x, y])
      lines += 'M' + a + ' ' + (h + 13.5) + 'l' + (u ? 27 : -27) + ' -13.5'
    }
  }
  return lines
}
function road(b, cells, r, m) {
  const separators = dividers(m, cells)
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
    // Each plank crosses the road. Where axes meet, use a paved landing.
    const alongU = cells.has([u - 1, v].join()) || cells.has([u + 1, v].join())
    const alongV = cells.has([u, v - 1].join()) || cells.has([u, v + 1].join())
    const timber = (b === 3 || b === 9) && alongU !== alongV
    if (timber) s = alongU ? -1 : 1
    const seams = timber
      ? 'M-20.25 -3.375L6.75 10.125M-13.5 -6.75L13.5 6.75M-6.75 -10.125L20.25 3.375'
      : b === 8
        ? 'M0 -13.5L0 13.5M-27 0L27 0'
        : 'M-13.5 -6.75L-5 -2.5L-4 -1 0 0 13.5 6.75M-6.75 -3.4L-20.25 3.4M6.75 3.4L20.25 -3.4'
    let texture = ''
    if (timber) {
      for (let k = 0; k < 4; k++) {
        let x = 6.75 * (k - 1.5)
        texture +=
          '<path d="M' +
          (x - 12) +
          ' ' +
          (-x * 0.5 - 6) +
          'l24 12" stroke="' +
          (r() > 0.5 ? hi : joint) +
          '" stroke-width="4" opacity=".22" />'
        for (let side of [-1, 1])
          texture +=
            '<ellipse cx="' +
            (x + 10 * side) +
            '" cy="' +
            (5 * side - x * 0.5) +
            '" rx=".82" ry=".55" fill="' +
            joint +
            '" />'
      }
    } else {
      for (let k = 0; k < 6; k++) {
        let a = r() * 22 - 11,
          h = r() * 22 - 11
        texture +=
          '<path d="M' +
          (a - h) +
          ' ' +
          (a + h) / 2 +
          'l3 -1 2 1 -3 1Z" opacity=".32" fill="' +
          (r() < 0.5 ? hi : joint) +
          '"/>'
      }
    }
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
      '"/>' +
      texture +
      '<path d="' +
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
    '" stroke="#110c14" stroke-width="6" opacity=".16" fill="none" stroke-linejoin="round"/>' +
    body +
    '<path d="' +
    edges +
    '" stroke="' +
    line +
    '" stroke-width="1.8" fill="none" stroke-linejoin="round"/>' +
    chips +
    (separators
      ? '<path d="' +
        separators +
        '" fill="none" stroke="' +
        line +
        '" stroke-width="4.25" stroke-linecap="round"/><path d="' +
        separators +
        '" stroke="' +
        joint +
        '" stroke-width="1.5" stroke-dasharray="6 1" fill="none"/>'
      : '')
  )
}
function variant(i) {
  return [1, 4, 6, 9, 10, 12, 15, 17, 18, 19].includes(i) ? 'B' : 0
}
function camera(meta, i) {
  const bg = variant(i)
  // One uniform zoom and one translation for the complete painting.
  const scale = (bg === 0 ? 1.16 : 1.18) + (i % 3) * 0.018
  const sw = Math.max(
    Math.round(1280 * scale),
    Math.ceil((800 * meta.width) / meta.height),
  )
  const sh = Math.round((sw * meta.height) / meta.width)
  const sx = Math.max(
    0,
    Math.min(sw - 1280, Math.round(((bg ? 727 : 717) * sw) / 1280 - 747)),
  )
  const sy = Math.max(
    0,
    Math.min(
      sh - 800,
      Math.round(((bg ? 315 : 309) * sh) / 800 - (bg ? 365 : 342)),
    ),
  )
  return { sw, sh, sx, sy }
}
module.exports = {
  camera,
  dividers,
  variant,
  fs,
  S,
  xy,
  M,
  grid,
  svg,
  road,
  clamp,
  ease,
  D,
}
