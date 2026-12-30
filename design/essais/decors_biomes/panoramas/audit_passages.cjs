const {fs,S,M}=require('./lib.cjs')
const assert=require('node:assert/strict')
// Check the actual decoded Godot frames at 1:1, including occlusion by defenders.
// Compare with the first (empty) frame of the same sheet, excluding static HUD.
;(async()=>{
 const report=[]
 for(const {n} of M.slice((+process.argv[2]||41)-1,+process.argv[3]||200)){
  const {gates}=JSON.parse(fs.readFileSync('plateaux/'+n+'.json'))
  const length=Math.max(...gates.map(g=>g.d))+67
  for(const [j,g] of gates.entries())for(const k of [5,14]){
   const file='passages/'+n+'_'+k+'_gate'+j+'.webp'
   assert(fs.statSync(file).mtimeMs>=fs.statSync('plateaux/'+n+'.webp').mtimeMs,file)
   const {data,info}=await S(file).removeAlpha().raw().toBuffer({resolveWithObject:true})
   assert.equal(info.width,2592)
   assert.equal(info.height,Math.ceil(length/12)*168)
   const alerts=[]
   let last=0,first=null
   for(let f=1;f<=g.d+66;f++){
    const dx=f-26,base=3*(216*(f%12)+168*Math.floor(f/12)*info.width)
    let area=0
    for(let y=21+Math.floor(dx/2);y<101+Math.floor(dx/2);y++){
     for(let x=68+dx-40;x<68+dx+40;x++){
      const i=3*(y*info.width+x)
      if(Math.abs(data[i]-data[i+base])+Math.abs(data[i+1]-data[i+1+base])+Math.abs(data[i+2]-data[i+2+base])>55)area++
     }
    }
    if(first===null&&area>120)first=dx
    if(dx>=6&&(area<210||area<.69*last))alerts.push([dx,area])
    last=area
   }
   report.push({n,gate:j+1,k,first,count:g.d+67,alerts})
  }
 }
 const bad=report.filter(r=>r.alerts.length||r.first===null||r.first>5)
 console.log(report.length,report.reduce((a,r)=>a+r.count,0),bad.length,bad.slice(0,6))
 fs.writeFileSync('passages/mesures'+(process.argv[2]||41)+'.json',JSON.stringify(report))
})()
