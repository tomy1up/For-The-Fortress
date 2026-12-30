const {xy,ease,svg}=require('./lib.cjs')
// Soft broken canopy / rock shadows along the outside of the playable space.
// Derive the lit area from each mission, including the last turn and the court.
function exposure(m,cells) {
  const values=new Float32Array(161*101)
  function clear(x,y,w,h){
    for(let j=Math.max(0,Math.floor((y-h)/8));j<=Math.min(100,(y+h)/8);j++)
      for(let i=Math.max(0,Math.floor((x-w)/8));i<=Math.min(160,(x+w)/8);i++){
        const d=((8*i-x)/w)**2+((8*j-y)/h)**2
        values[j*161+i]=Math.max(values[j*161+i],ease((1-d)*1.24))
      }
  }
  for(const [u,v] of cells.values())if(u>=0)clear(...xy([u,v]),199,122)
  for(const p of m.slots)clear(...xy(p),141,95)
  const [x,y]=xy(m.path.at(-2))
  clear(x+55,y,196,131)
  return (x,y)=>{
    const i=(y>>3)*161+(x>>3),a=(x&7)/8,h=(y&7)/8
    return (values[i]*(1-a)+values[i+1]*a)*(1-h)+(values[i+161]*(1-a)+values[i+162]*a)*h
  }
}
// Surveyed stream crossings in the dune painting. Project boards and stringers
// on the same pair of axes as the attackers. No railing over the near feet.
function crossings(){
  let s=''
  for(const [x,v] of [[908,1],[806,4],[693,8]]){
    const y=174+(x-658)/2+27*v
    s+='<g transform="translate('+x+' '+y+') matrix(1 .5 -1 .5 0 0)" stroke="#482619" stroke-linejoin="round"><rect x="-18" y="-14" width="38" height="30" fill="#432319"/>'
    for(let i=-18;i<18;i+=6){
      s+='<rect x="'+i+'" y="-14" width="6" height="28" fill="'+(i%12?'#b67034':'#cb8746')+'"/><path d="M'+(i+1)+' -12v24" stroke="#f6bf66" stroke-width=".8"/>'
    }
    for(const j of [-14,12]){
      s+='<rect x="-20" y="'+j+'" width="40" height="2.5" fill="#834324"/>'
      for(const i of [-16,16])s+='<circle cx="'+i+'" cy="'+(j+1)+'" r="1.45" fill="#e1ae61"/>'
    }
    s+='</g>'
  }
  return svg(s)
}
module.exports={exposure,crossings}
