// Run in dist/qaGue with g10.png.
const S=require('sharp'),M=require(process.cwd()+'/maps.json')
let origins={10:[514,189]}
let xy=(u,v)=>[658+27*(u-v),174+13.5*(u+v)]
;(async()=>{for(let [n,o] of Object.entries(origins)){
let m=M[n-1], [ex,ey]=xy(...m.path[0]),seed=884*n,r=()=>((seed=seed*16807%2147483647)/2147483647)

let file='g'+n+'.png', {width:W,height:H}=await S(file).metadata()
let ax=o[0]*W/1280,ay=o[1]*H/800
let scale=Math.max(ex/ax,ey/ay,(1280-ex)/(W-ax),(800-ey)/(H-ay))+.002
let width=Math.ceil(W*scale),height=Math.round(width*H/W),left=Math.round(ax*width/W-ex),top=Math.round(ay*height/H-ey)
// Raise the whole fortress before projecting its road.
top+=10
let out=await S(file).resize({width}).extract({left,top,width:1280,height:800}).removeAlpha().raw().toBuffer()
console.log(n,width,height,left,top)
for(let y=0;y<800;y++){
let light=(n==8?.70:.83)-.53*Math.max(0,(160-y)/160)**1.5-.16*Math.max(0,(y-540)/260)
for(let j=y*3840;j<(y+1)*3840;j++)out[j]=Math.round(out[j]*light)}
let a=new Map(),edges='',bricks='',chinks='',joint=''
for(let j=1;j<m.path.length;j++){let [u,v]=m.path[j-1],[x,y]=m.path[j];while(u!=x||v!=y){a.set(u+','+v,[u,v]);u+=Math.sign(x-u);v+=Math.sign(y-v)}a.set(x+','+y,[x,y])}
for(let [u,v] of a.values()){
let [x,y]=xy(u,v),p=[[x,y-13.5],[x+27,y],[x,y+13.5],[x-27,y]]
for(let [j,[du,dv]] of [[0,-1],[1,0],[0,1],[-1,0]].entries()){
let z='M'+p[j]+'L'+p[(j+1)%4]
if(a.has([u+du,v+dv].join(','))) {if(j<2)joint+=z;continue}
if(u===0&&j===3)continue
edges+=z
for(let h=0;h<3;h++){
let l=r(),X=p[j][0]*(1-l)+p[(j+1)%4][0]*l,Y=p[j][1]*(1-l)+p[(j+1)%4][1]*l
chinks+='<path d="M'+[X,Y]+'l2 -1 3 1 -2 1z" fill="#584528" opacity=".58"/>'}}
let flip=r()>.5?-1:1
bricks+='<g transform="translate('+x+' '+y+') scale('+flip+' 1)"><path d="M0 -13.5L27 0 0 13.5 -27 0Z" fill="'+['#d2ac70','#ceaa72','#d2a469','#d5aa70','#d3a66c'][Math.floor(r()*5)]+'" stroke="#b48b52" stroke-width=".7"/><path d="M-13.5 -6.75L-5 -3 1 .8 7 3.5 13.5 6.75 M-6.75 -3.4l-7 4 -6.5 2.8 M6.75 3.4l8 -4 5.5 -2.8" fill="none" stroke="#936338" stroke-width=".85"/><path d="M-18 4l10 -5 5 2 -10 5Z M5 -9l4 2 -10 5 -4 -2Z" fill="#ffe5aa" opacity=".35"/></g>'}
let svg=s=>Buffer.from('<svg xmlns="http://www.w3.org/2000/svg" width="2560" height="1600" viewBox="0 0 1280 800">'+s+'</svg>')
let road=svg('<path d="'+edges+'" stroke="#342312" stroke-width="4" fill="none" stroke-linejoin="round"/>'+'<g opacity=".92">'+bricks+'</g>'+'<path d="'+joint+'" stroke="#946339" stroke-width="1" fill="none"/>'+chinks+'<defs><linearGradient id="l" x1="32%" x2="82%" y1="25%" y2="78%"><stop stop-color="#090905"/><stop offset="1" stop-color="#261604" stop-opacity="0"/></linearGradient></defs><path d="M'+[ex-28,ey-1]+'l27 -13.5 35 17.5 -27 13.5z" fill="url(#l)"/>')
let shadow=await S(svg('<path d="'+edges+'" stroke="#140e0a" opacity=".6" stroke-width="7" fill="none"/>')).resize(1280).blur(2).png().toBuffer()
await S(out,{raw:{width:1280,height:800,channels:3}}).composite([{input:shadow},{input:await S(road).resize(1280).png().toBuffer()}]).png().toFile('foret'+n+'.png')
}})()
