// Trace the dark interior of the passage in native screen pixels.
// Scan from the floor upwards. Do not follow a neighbouring hollow or the
// shadow behind a beam. Coordinates are absolute, right edge exclusive.
module.exports = function aperture(rgb, gate) {
  const x = Math.floor(gate.x), y = Math.floor(gate.y)
  const rows = []
  let centre = x - 5, previous
  for (let h = 16; h <= 90; h++) {
    let best, score = Infinity
    const dark = u => {
      const i = ((y-h)*1280+u)*3
      return Math.max(rgb[i],rgb[i+1],rgb[i+2]) < 39
    }
    for (let u=x-74; u<x+60;) {
      if (!dark(u)) {u++;continue}
      const l = u
      while (u<x+60 && dark(u)) u++
      const r = u, dist = Math.max(0,l-centre,centre-r)
      if (r-l < 4 || dist>13 || (previous && (l>=previous[1] || r<=previous[0]))) continue
      const cost = dist*4 - Math.min(60,r-l)
      if (cost < score) {best=[l,r];score=cost}
    }
    if (!best) {
      if (!previous && h<55) continue
      break
    }
    while (!previous && rows.length < h-16) rows.push([best[0], Math.max(x+10,best[1])])
    if (previous) {
      best[0]=Math.max(previous[0]-3,best[0])
      best[1]=Math.min(previous[1]+3,best[1])
    }
    previous=best
    centre=Math.min(x+15,Math.max(x-20,(best[0]+best[1])/2))
    rows.push(best)
  }
  if (rows.length<12) throw Error('Seuil introuvable '+x+','+y)
  // A lit floor may interrupt the dark span well above the paving.
  // Continue the inner walls downward across the floor, up to the sill.
  const interior=rows.map(pair=>pair.slice())
  const floor=Math.min(32,Math.floor(rows.length/2))
  for(let i=floor-1;i>=0;i--){
    rows[i][0]=Math.min(rows[i][0],rows[i+1][0]+1)
    rows[i][1]=Math.max(rows[i][1],rows[i+1][1]-1)
  }
  // A floor extension must never paint over a capital or the edge of a post.
  // Keep the red-lit floor of the furnace, measured under the third arch.
  for (let i=0;i<floor;i++) {
    const lit=u=>{
      const p=((y-16-i)*1280+u)*3
      if(x===374 && y===275 && u>=x && u<x+10 && rgb[p+1]<35) return false
      return Math.max(rgb[p],rgb[p+1],rgb[p+2])>75
    }
    const span=rows[i]
    for(let u=span[0];u<interior[i][0];u++)if(lit(u))span[0]=u+1
    for(let u=span[1]-1;u>=interior[i][1];u--)if(lit(u))span[1]=u
  }
  // Snap the hand guide to the painted jamb, including protruding capitals.
  // Retain the hand guide over the pavement and outside the scanned hollow.
  const guide=gate.front
  gate.front=[]
  for(let v=guide[0][1];v<=guide.at(-1)[1];v++){
    const i=guide.findIndex((p,i)=>i>0 && p[1]>=v)
    const [xa,ya]=guide[i-1], [xb,yb]=guide[i]
    const u=xa+(xb-xa)*(v-ya)/(yb-ya)
    const edge=rows[y-v-16]?.[0]
    const weight=Math.max(0,Math.min(1,(y-v-15)/5))
    // Dense hand traces (notably the bark in the Gué) take precedence.
    const delta=guide.length>6 || edge===undefined ? 0 : edge-u
    const snap=u+delta*Math.max(0,Math.min(1,(14-Math.abs(delta))/7))
    gate.front.push([Math.ceil(u+weight*(snap-u)),v])
  }
  return rows
}
