// Exercise the actual player, including the overlap of neighbouring gates.
const {fs}=require('./lib.cjs'),vm=require('vm'),assert=require('node:assert/strict')
const {createCanvas,loadImage}=require('@napi-rs/canvas')
const code=fs.readFileSync('passages.html','utf8').split('<script>')[1].split('</script>')[0]
const canvas=createCanvas(1280,800),c=canvas.getContext('2d')
const box={document:{querySelector(){return {getContext:()=>c,add(){}}}},Option:class{},location:{hash:''},requestAnimationFrame(){},performance:{now:()=>0}}
const {data,show,draw}=vm.runInNewContext(code.slice(0,code.indexOf('select(data.find'))+
';({data,show:(item,b,s)=>{m=item;base=b;frames=s},draw:i=>{pos=i;paint()}})',vm.createContext(box))
assert.equal(data.length,160)
;(async()=>{
const source=createCanvas(216,168).getContext("2d")
let count=0,errors=0,low=[],entries=0
for(const m of data){
 if(process.argv.length>2 && !process.argv.slice(2).includes(String(m.n)))continue
 const base=await loadImage('passages/'+m.n+'.webp')
 const sheets=[]
 for(const k of [5,14])for(let j=0;j<m.gates.length;j++)sheets.push(await loadImage('passages/'+m.n+'_'+k+'_gate'+j+'.webp'))
 show(m,base,sheets)
 c.drawImage(base,0,0)
 const zones=m.gates.map((g,j)=>{
   const x=Math.floor(g.x)-68,y=Math.floor(g.y)-92
   // A photograph of the empty gate is not a valid reference when a
   // neighbouring lane crosses it. Check the visible part of each Godot
   // crop against its own decoded frame, including heads and weapons.
   const visible=new Uint8Array(216*168).fill(1)
   for(const next of m.gates.slice(j+1)){
     const dx=Math.floor(next.x)-68-x,dy=Math.floor(next.y)-92-y
     if(Math.abs(dx)>=216)continue
     for(let r=Math.max(0,dy);r<Math.min(168,dy+168);r++)
       visible.fill(0,r*216+Math.max(0,dx),r*216+Math.min(216,dx+216))
   }
   return {g,j,x,y,visible,ref:c.getImageData(x,y,216,168).data}
 })
 entries+=zones.length
 for(let k=0;k<2;k++)for(let f=0;f<m.length;f++){
   draw(k*m.length+f)
   for(const {g,j,x,y,visible,ref} of zones){
     const pixels=c.getImageData(x,y,216,168).data
     source.drawImage(sheets[k*zones.length+j],216*(f%12),168*Math.floor(f/12),216,168,0,0,216,168)
     const raw=source.getImageData(0,0,216,168).data
     const actual=new Uint32Array(pixels.buffer),expected=new Uint32Array(raw.buffer)
     for(let i=0;i<visible.length;i++)
       if(visible[i] && actual[i]!==expected[i]) errors++
     let area=0
     for(let r=0;r<132;r++)for(let i=0;i<180;i++){
       const p=(r*216+i)*4
       const delta=Math.abs(pixels[p]-ref[p])+Math.abs(pixels[p+1]-ref[p+1])+Math.abs(pixels[p+2]-ref[p+2])
       if(delta>55&&Math.abs(i-68-f+26)<40&&Math.abs(r-63-(f-26)/2)<38)area++
     }
     if(f>=32&&f<=g.d+66&&area<210)low.push([m.n,g.v,k,f,area])
     count++
   }
 }
}
console.log({entries,count,errors,low:low.length,examples:low.slice(0,10)})
assert.equal(errors,0)
assert.equal(low.length,0)
})()
