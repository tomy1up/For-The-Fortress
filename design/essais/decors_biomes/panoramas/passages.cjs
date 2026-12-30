const {fs,M}=require('./lib.cjs')
const scenes=require('./scenes.json')
const data=Object.keys(scenes).map(n=>{
 const g=JSON.parse(fs.readFileSync('plateaux/'+n+'.json')).gates
 if(g.length!==1)throw Error('Une entrée par étude')
 return {n,title:M[n-1].title,...g[0]}
})
fs.writeFileSync('passages.html',`<!doctype html><html lang="fr"><meta charset="utf-8"><title>Épreuves de passage · 1280 × 800</title>
<style>body{background:#091313;color:#efeada;font:16px system-ui;margin:16px auto;width:1280px}button{background:#172d2a;border:1px solid #46716a;color:inherit;padding:9px 13px;border-radius:6px;cursor:pointer;margin:0 6px 12px 0;font:inherit}button.on{color:#15211d;background:#edca84}header{display:flex;align-items:center}strong{flex:1;color:#edca84}p{color:#b6c4be}</style>
<nav></nav><header><strong></strong><button id="pause">Pause</button><button id="slow">×0,25</button><button id="prev">−1 image</button><button id="next">+1 image</button></header>
<canvas width="1280" height="800"></canvas><p>Essai Godot à taille native · Sortie du Colosse puis du Golem de magma. Retour au début après chaque sortie. Déplacement de contrôle, hors campagne publiée.</p>
<script>
const data=${JSON.stringify(data)},q=id=>document.querySelector(id),ctx=q('canvas').getContext('2d')
let request=0,frames=[],base,m,pos=0,speed=1,paused=false,then=0
function img(name){let i=new Image;i.src='passages/'+name+'.webp';return i.decode().then(()=>i)}
async function select(item){
 const token=++request
 frames=[];q('strong').textContent='Chargement…'
 history.replaceState(null,'','#'+item.n)
 document.querySelectorAll('nav button').forEach((b,i)=>b.classList.toggle('on',item===data[i]))
 const urls=[item.n]
 for(let k of [5,14])for(let x=-26;x<=item.d+40;x++)urls.push(item.n+'_'+k+'_'+x)
 const images=await Promise.all(urls.map(img))
 if(token!==request)return
 m=item;base=images.shift();pos=0;frames=images;then=performance.now();paint()
}
function paint(){
 if(!frames.length)return
 ctx.drawImage(base,0,0);ctx.drawImage(frames[Math.floor(pos)],Math.floor(m.x)-80,Math.floor(m.y)-104)
 q('strong').textContent=m.title+' · '+(pos<frames.length/2?'Colosse':'Golem de magma')
}
function tick(t){if(frames.length&&!paused){pos=(pos+Math.min(60,Math.max(0,t-then))*.042*speed)%frames.length;paint()}then=t;requestAnimationFrame(tick)}
function pause(p){paused=p;q('#pause').textContent=p?'Reprendre':'Pause'}
q('#pause').onclick=()=>pause(!paused)
q('#slow').onclick=()=>{speed=speed===1?.25:1;q('#slow').classList.toggle('on',speed!==1)}
for(let i of [-1,1])q(i<0?'#prev':'#next').onclick=()=>{if(frames.length){pause(true);pos=(Math.floor(pos)+i+frames.length)%frames.length;paint()}}
for(let item of data){const b=document.createElement('button');b.textContent=item.n+' · '+item.title;b.onclick=()=>select(item);q('nav').append(b)}
select(data.find(it=>it.n===location.hash.slice(1))||data[0]);requestAnimationFrame(tick)
</script></html>`)
