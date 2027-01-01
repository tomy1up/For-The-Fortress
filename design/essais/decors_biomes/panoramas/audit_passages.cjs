const {fs,S,M}=require('./lib.cjs')
const assert=require('node:assert/strict')
// Check the actual decoded Godot frames at 1:1, including occlusion by defenders.
// Compare with the first (empty) frame of the same sheet, excluding static HUD.
;(async()=>{
 const report=[],profiles=JSON.parse(fs.readFileSync('occultation.json'))
 for(const {n} of M.slice((+process.argv[2]||1)-1,+process.argv[3]||200)){
  const gates=profiles[n-1]
  const paint=await S('plateaux/'+n+'.webp').removeAlpha().raw().toBuffer()
  // Independent of the stored profiles: protect the lit edges above the
  // floor, including the lower parts of the three hanging mine lanterns.
  for(const [j,g] of gates.entries()){
   for(let h=30;h<=90;h++){
    const span=g.opening[h-16]
    if(!span) continue
    // Only the far wall behind the forward arm is excluded here.
    const end=g.farEdge?.[h-16] ?? span[1]
    for(let x=span[0];x<end;x++){
     const p=3*((Math.floor(g.y)-h)*1280+x)
     if(n===110 && j===2 && h<=35 && x>=373 && x<384 && paint[p+1]<35)continue
     assert(Math.max(paint[p],paint[p+1],paint[p+2])<=75,
       'Bord éclairé dans le passage '+n+' voie '+(j+1)+' en '+x+','+(Math.floor(g.y)-h))
    }
   }
  }
  // Detect stale Godot captures that still anchor labels on the first tile.
  if(gates.length>1){
   const frame=await S('passages/'+n+'.webp').removeAlpha().raw().toBuffer()
   for(const {x,y} of gates){
    let inside=0
    for(let j=-9;j<=9;j++)for(let i=-11;i<=11;i++){
     const p=((Math.round(y-92)+j)*1280+Math.round(x)+i)*3
     // Dark teal badge interior, allowing for the number and WebP compression.
     if(frame[p]<36&&frame[p+1]>30&&frame[p+1]<59&&frame[p+2]>29&&frame[p+2]<60)inside++
    }
    assert(inside>=300,'Numéro décalé à la mission '+n+' en '+x+','+y)
   }
  }
  const length=Math.min(131,Math.max(...gates.map(g=>g.d))+67)
  for(const [j,g] of gates.entries())for(const k of [5,14]){
   const file='passages/'+n+'_'+k+'_gate'+j+'.webp'
   assert(fs.statSync(file).mtimeMs>=fs.statSync('plateaux/'+n+'.webp').mtimeMs,file)
   const {data,info}=await S(file).removeAlpha().raw().toBuffer({resolveWithObject:true})
   assert.equal(info.width,2592)
   assert.equal(info.height,Math.ceil(length/12)*168)
   const alerts=[]
   let last=0,first=null
   for(let f=1;f<length&&f<=g.d+66;f++){
    const dx=f-26,base=3*(216*(f%12)+168*Math.floor(f/12)*info.width)
    // Native crop coordinates measured on the low trunk, independent of g.front.
    // The mace must never repaint the bark, even if total visible area is stable.
    if(n===4||n===14){
     for(let y=32;y<=48;y++)for(let x=28;x<=60-1.4*(y-32);x++){
      const i=3*(y*info.width+x)
      for(let channel=0;channel<3;channel++){
       const p=i+channel
       assert(Math.abs(data[p]-data[p+base])<=5,
        file+' écorce recouverte à la pose '+f+' en '+x+','+y)
      }
     }
    }
    if((n===29||n===39) && dx<=0){
     for(let y=22;y<=(j===0?81:68);y++)for(let x=69;x<108;x++){
      const i=3*(y*info.width+x)
      if(data[i]>130)for(let k=0;k<3;k++)assert.equal(data[i+k+base],data[i+k],
        file+' lanterne recouverte à la pose '+f)
     }
    }
    // Until the threshold, no changed pixel above the floor may lie outside
    // the hollow. Exclude neighbouring lanes only where they can actually draw.
    if(dx<=0){
     for(let y=6;y<=76;y++){
      const span=g.opening[76-y]
      for(let x=2;x<112;x++){
       const wx=Math.floor(g.x)+x-68, wy=Math.floor(g.y)+y-92
       if(span && wx>=span[0] && wx<span[1])continue
       const i=3*(y*info.width+x)
       if(data[i]===data[i+base] && data[i+1]===data[i+base+1] && data[i+2]===data[i+base+2])continue
       if(gates.some(other=>{
        if(other===g || Math.abs(wx-other.x-dx)>44 || wy>other.y+dx*.5+9)return false
        const h=Math.floor(other.y)-wy-16
        const lane=other.opening[h]
        return h<0 || (lane && wx>=lane[0] && wx<lane[1])
       }))continue
       throw Error(file+' débordement à la pose '+f+' en '+wx+','+wy)
      }
     }
    }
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
   report.push({n,gate:j+1,k,first,count:Math.min(length,g.d+67),alerts})
  }
 }
 const bad=report.filter(r=>r.alerts.length||r.first===null||r.first>5)
 console.log(report.length,report.reduce((a,r)=>a+r.count,0),bad.length,bad.slice(0,6))
 fs.writeFileSync('passages/mesures'+(process.argv[2]||1)+'.json',JSON.stringify(report))
 assert.equal(bad.length,0)
})()
