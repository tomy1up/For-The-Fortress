// Work in the two axes of the playing field. Every stone belongs to the
// ground plane, including stones around a turn and beneath the fortress.
const {xy, ease, clamp} = require('./lib.cjs')
const stone = {
  3: [205,157,92], 4: [193,143,109], 5: [210,177,128],
  6: [216,162,94], 7: [201,161,117], 8: [229,207,167],
  9: [201,164,115], 10: [181,170,159]
}
function paving(m,b,cells){
  const result=Buffer.alloc(1280*800*4)
  const [endU,endV]=m.path.at(-2)
  const seams=[]
  for(const [u,v] of cells.values()) {
    if(u<0)continue
    for(const [a,h] of [[1,0],[0,1]]){
      if(!cells.has([u+a,v+h].join()))continue
      const linked=m.path.some((p,i)=>{
        const q=m.path[i+1]
        return p && q && Math.min(p[0],q[0])<=u && Math.max(p[0],q[0])>=u+a &&
          Math.min(p[1],q[1])<=v && Math.max(p[1],q[1])>=v+h
      })
      if(!linked) seams.push([u+a/2,v+h/2,a])
    }
  }
  let seed=m.n*379
  function rand(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}
  const size=b===5?0.48:0.435
  const sites=new Map()
  for(let i=-22;i<76;i++)for(let j=-22;j<46;j++){
    const jitter=b===5?0.35:0.74
    sites.set(100*i+j,[i+jitter*(rand()-.5),j+jitter*(rand()-.5),rand()-.5])
  }
  const field=new Float32Array(1280*800).fill(-10)
  function bed(u,v,w,h){
    const [x,y]=xy([u,v])
    const r=Math.ceil(27*(w+h)+10)
    for(let Y=Math.max(0,Math.floor(y-r/2));Y<=Math.min(799,y+r/2);Y++)
      for(let X=Math.max(0,Math.floor(x-r));X<=Math.min(1279,x+r);X++){
        const a=(X-x)*.5, c=Y-y, z=1280*Y+X
        field[z]=Math.max(field[z],Math.min(27*w-Math.abs(a+c),27*h-Math.abs(c-a)))
      }
  }
  for(const [u,v] of cells.values())bed(u,v,.5,.5)
  bed(endU+1.21,endV-.46,1.66,1.24)
  // A timber deck carries a lighter strip of worn boards, laid along
  // the same axis all the way through bends and under the keep.
  const quay=[1165,1170].includes(require('./scenes.json')[m.n]?.[0])
  const tint=quay?[229,173,104]:stone[b]
  for(let z=0;z<field.length;z++){
    if(field[z]<-5)continue
    const x=z%1280,y=Math.floor(z/1280)
    const U=(x-658)/54+(y-174)/27,V=(y-174)/27-(x-658)/54
    const grit=rand()-.5
    let d=field[z]
    // Remove internal tile boundaries by taking distance to unpaved cells.
    if(d>=0 && d<4){
      const i=Math.round(U),j=Math.round(V)
      let nearest=5
      for(let k=i-1;k<=i+1;k++)for(let l=j-1;l<=j+1;l++){
        if(cells.has(k+','+l))continue
        nearest=Math.min(nearest,27*Math.hypot(Math.max(0,Math.abs(U-k)-.5),Math.max(0,Math.abs(V-l)-.5)))
      }
      d=Math.max(d,nearest)
    }
    for(const [a,h,vertical] of seams){
      const du=Math.abs(U-a),dv=Math.abs(V-h)
      d=Math.min(d,27*Math.hypot(vertical?du:dv,Math.max(0,(vertical?dv:du)-.5))-1.4)
    }
    const ripple=.58*Math.sin(x*.52+y*.32)+.41*Math.sin(x*.2-y*.63)+grit*.5
    d+=ripple
    const index=z*4
    if(d<-.45){
      result[index+3]=Math.round(95*ease((d+4.8)/4.4))
      continue
    }
    let level=0
    for(const da of [-.25,.25])for(const dc of [-.25,.25]){
      const u=(U+(da*.5+dc+.19*ripple)/27)/size
      const v=(V+(dc-da*.5+.15*ripple)/27)/size
      let min=10,second=10,third=10,variation=0
      for(let i=Math.round(u)-1;i<=Math.round(u)+1;i++)
        for(let j=Math.round(v)-1;j<=Math.round(v)+1;j++){
          const [a,c,value]=sites.get(i*100+j)
          const ds=(a-u)**2+(c-v)**2
          if(ds<min){third=second;second=min;min=ds;variation=value}
          else if(ds<second){third=second;second=ds}
          else if(ds<third)third=ds
        }
      const groove=(Math.sqrt(second)-Math.sqrt(min))*4.7
      const joint=ease((groove-.02-.38*(1-ease((third-second)*4)))/.89)
      level+=.25*(.775+.225*joint+.095*variation+.058*joint*(1-ease((groove-.7)/1.2)))
    }
    if(quay){
      const cross=U*3+.018*ripple, row=Math.floor(cross)
      const along=V*.53+.37*row
      const gap=Math.min(Math.abs(cross-Math.round(cross))*9,Math.abs(along-Math.round(along))*51)
      const grain=Math.sin(cross*35+1.6*Math.sin(along*4)+row)*.024
      level=(.96+.057*Math.sin(row*17+Math.floor(along)*3)+grain)*(.55+.45*ease(gap/.93))
      if(cross-row<.16)level+=.09
    }
    const edge=ease((d+.4)/1.8)
    level*=.38+.62*edge
    level*=.96+.04*ease(d/3)+.02*grit
    for(let c=0;c<3;c++)result[index+c]=Math.round(255*clamp(tint[c]*level/255))
    result[index+3]=Math.round(90+165*ease((d+.45)/1.15))
  }
  return result
}
module.exports=paving
