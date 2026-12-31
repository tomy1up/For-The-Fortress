const {fs,M}=require('./lib.cjs')
const profiles=JSON.parse(fs.readFileSync('occultation.json'))
const data=M.flatMap(({n,title})=>{
 const gates=profiles[n-1]
 const length=Math.min(131,Math.max(...gates.map(g=>g.d))+67)
 for(const k of [5,14])for(let j=0;j<gates.length;j++)
   if(!fs.existsSync('passages/'+n+'_'+k+'_gate'+j+'.webp'))return []
 return [{n,title,gates,length}]
})
if(data.length!==M.length)throw Error('Captures incomplètes '+data.length+'/'+M.length)
fs.writeFileSync('passages.html',`<!doctype html><html lang="fr"><meta charset="utf-8"><title>Épreuves de passage · 1280 × 800</title>
<style>body{background:#091313;color:#efeada;font:16px system-ui;margin:16px auto;width:1280px}select,button{background:#172d2a;border:1px solid #46716a;color:inherit;padding:9px 13px;border-radius:6px;cursor:pointer;margin:0 6px 12px 0;font:inherit}button.on{color:#15211d;background:#edca84}header{display:flex;align-items:center}strong{flex:1;color:#edca84}p{color:#b6c4be}</style>
<nav><button id="back">←</button><select aria-label="Mission"></select><button id="forward">→</button></nav><header><strong></strong><button id="auto">Enchaîner</button><button id="pause">Pause</button><button id="slow">×0,25</button><button id="prev">−1 image</button><button id="next">+1 image</button></header>
<canvas width="1280" height="800"></canvas><p>Essai Godot à taille native · Sortie du Colosse puis du Golem de magma. Retour au début après chaque sortie. Déplacement de contrôle, hors campagne publiée.</p>
<script>
const data=${JSON.stringify(data)},q=id=>document.querySelector(id),ctx=q('canvas').getContext('2d')
let auto=false,request=0,frames=[],base,m,pos=0,speed=1,paused=false,then=0
function img(name){let i=new Image;i.src='passages/'+name+'.webp';return i.decode().then(()=>i)}
async function select(item){
 const token=++request
 frames=[];q('strong').textContent='Chargement…'
 history.replaceState(null,'','#'+item.n)
 q('select').value=item.n
 const urls=[item.n]
 for(let k of [5,14])for(let j=0;j<item.gates.length;j++)urls.push(item.n+'_'+k+'_gate'+j)
 const images=await Promise.all(urls.map(img))
 if(token!==request)return
 m=item;base=images.shift();pos=0;frames=images;then=performance.now();paint()
}
function paint(){
 if(!frames.length)return
 const f=Math.floor(pos)%m.length,kind=Math.floor(pos/m.length)
 ctx.drawImage(base,0,0)
 m.gates.forEach((g,j)=>ctx.drawImage(frames[kind*m.gates.length+j],216*(f%12),168*Math.floor(f/12),216,168,Math.floor(g.x)-68,Math.floor(g.y)-92,216,168))
 // Each crop already contains every walker and the foreground drawn by Godot.
 q('strong').textContent=m.title+' · '+(kind?'Golem de magma':'Colosse')+' · '+m.gates.length+' entrée'+(m.gates.length>1?'s':'')+' · '+(f+1)+' / '+m.length
}
q('#auto').onclick=()=>{auto=!auto;q('#auto').classList.toggle('on',auto)}
function tick(t){
 if(frames.length&&!paused){
   pos+=Math.min(60,Math.max(0,t-then))*.042*speed
   if(pos>=2*m.length&&auto){
     const next=data[(data.indexOf(m)+1)%data.length]
     frames=[]
     select(next)
   }else{pos%=2*m.length;paint()}
 }
 then=t
 requestAnimationFrame(tick)
}
function pause(p){paused=p;q('#pause').textContent=p?'Reprendre':'Pause'}
q('#pause').onclick=()=>pause(!paused)
q('#slow').onclick=()=>{speed=speed===1?.25:1;q('#slow').classList.toggle('on',speed!==1)}
for(let i of [-1,1])q(i<0?'#prev':'#next').onclick=()=>{if(frames.length){pause(true);pos=(Math.floor(pos)+i+2*m.length)%(2*m.length);paint()}}
const list=q('select')
for(let item of data)list.add(new Option(item.n+' · '+item.title,item.n))
list.onchange=()=>select(data[list.selectedIndex])
for(let i of [-1,1])q(i<0?'#back':'#forward').onclick=()=>select(data[(list.selectedIndex+i+data.length)%data.length])
select(data.find(it=>it.n===Number(location.hash.slice(1)))||data[0]);requestAnimationFrame(tick)
</script></html>`)
