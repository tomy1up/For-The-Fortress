// Lancement et convention des cases dans README.md. Sortie dans le répertoire courant.
const sharp=require('sharp'), path=require('node:path')
const {origin,maps}=require('./cases.json')
const k=process.argv[2]||'common', centered=!process.argv.includes('--historique')
if(!Object.hasOwn(maps,k))throw Error('Carte inconnue : '+k)
const cl=x=>Math.min(1,Math.max(0,x)),s=x=>cl(x)**2*(3-2*cl(x))
;(async()=>{
let raw=(p,w)=>sharp(path.join(__dirname,p+'.png')).resize(w,w).removeAlpha().raw().toBuffer(),g=await raw('grass',900),b=await raw('wall',660),owl=await sharp(path.join(__dirname,'owl.png')).trim().png().toBuffer()
owl=await sharp(owl).resize(212).modulate({brightness:.78}).png().toBuffer()
await sharp(path.join(__dirname,'sky.png')).resize(1280,800).removeAlpha().toFile('fond_gue.png')
let A=new Map(),W=2560,H=1600,sol=Buffer.alloc(W*H*4),base=Buffer.alloc(sol.length)

maps[k].forEach((row,v)=>row.forEach((z,u)=>{
 if(z>=0) A.set((u+origin[0])*100+v+origin[1],z)
}))
let byte=x=>Math.max(0,Math.min(255,Math.round(x)))
for(let x=620;x<2500;x++){
let l=(x+.5-1316)/108
for(let y=220;y<1240;y++){
let t=(y+.5-348)/54,u=t+l,v=t-l,i=Math.floor(u),j=Math.floor(v),z=A.get(i*100+j)
if(z===undefined)continue
let a=u-i,c=v-j,U=centered?Math.round(u):i,V=centered?Math.round(v):j,h=(Math.sin(23.283*U+73.212*V)*16517.13%1+1)%1,edge=centered ? .5-Math.max(Math.abs(u-U),Math.abs(v-V)):Math.min(a,1-a,c,1-c),e=edge<.023?-.15:edge<.055?.055:0
let light=(z ? .69:1)*(.93+.115*h+e),p=3*((Math.floor(85*u)+900)%900+900*((Math.floor(v*85)+900)%900)),r=g[p],q=g[p+1],d=g[p+2],grey=h<.15?1:0
let out=z?base:sol,m=4*((y+z)*W+x)
out[m]=byte((22+r*.48+grey*9)*light);out[m+1]=byte((41+q*.5-grey*5)*light);out[m+2]=byte((43+d*.57+grey*13)*light);out[m+3]=255
if(Math.max(a,c)<1-1/54)continue
let right=a>c,n=A.get((i+Number(right))*100+j+Number(!right))
if(n!==undefined&&n<=z)continue
let f=(right?1.02:.74)*(.92+.08*h),w=(x+Math.floor(right?u:v)*73)%660
for(let depth=1;depth<650&&y+z+depth<1360;depth++){
let pillar=j==10&&i>=0&&i<5&&!right
if(pillar){w=x%660;f=.64+.15*s((x-955)/37)+.15*(1-s((x-722)/28))}
let Y=y+z+depth,P=(Y*W+x)*4,B=(w+660*depth)*3,L=f*(1-.46*s(depth/460))*(depth<6?.54:1)
if(pillar){
let dx=x-858,dy=Y-983
L*= (1-.42*s((1-(dx/132)**2-(dy/170)**2)*2))*(depth>32&&depth<40?.49:depth>=40&&depth<=44?1.38:1)
}
base[P]=byte(b[B]*L*.78);base[P+1]=byte(b[B+1]*L*.89+7);base[P+2]=byte(b[B+2]*L*.94+15);base[P+3]=byte(255*(1-s((Y-926)/404))*(1-s((depth-270)/355)))
}
}}
let from=B=>sharp(B,{raw:{width:W,height:H,channels:4}}),png={palette:true,effort:2,dither:0}
await from(sol).png(png).toFile('sol'+k+'.png')
await from(base).composite([{input:owl,left:748,top:828}]).png(png).toFile('socle'+k+'.png')
})()
