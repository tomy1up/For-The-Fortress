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
let count=0,errors=0,low=[],entries=0
for(const m of data){
 if(process.argv.length>2 && !process.argv.slice(2).includes(String(m.n)))continue
 const base=await loadImage('passages/'+m.n+'.webp')
 const sheets=[]
 for(const k of [5,14])for(let j=0;j<m.gates.length;j++)sheets.push(await loadImage('passages/'+m.n+'_'+k+'_gate'+j+'.webp'))
 show(m,base,sheets)
 c.drawImage(base,0,0)
 const zones=m.gates.map(g=>{
   const x=Math.floor(g.x)-68,y=Math.floor(g.y)-92
   const limits=Array.from({length:132},(_,r)=>{
    const a=g.front,i=a.findIndex(p=>p[1]>=y+r+.5)
    if(i<0)return 0
    if(!i)return a[0][0]-x-2
    const [u,v]=a[i-1],[s,t]=a[i]
    return Math.floor(u+(s-u)*(y+r+.5-v)/(t-v))-x-2
   })
   return {g,x,y,limits,ref:c.getImageData(x,y,180,132).data}
 })
 entries+=zones.length
 for(let k=0;k<2;k++)for(let f=0;f<m.length;f++){
   draw(k*m.length+f)
   for(const {g,x,y,limits,ref} of zones){
     const pixels=c.getImageData(x,y,180,132).data
     let area=0
     for(let r=0;r<132;r++)for(let i=0;i<180;i++){
       const p=(r*180+i)*4
       const delta=Math.abs(pixels[p]-ref[p])+Math.abs(pixels[p+1]-ref[p+1])+Math.abs(pixels[p+2]-ref[p+2])
       if(i<limits[r]&&delta>3)errors++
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
