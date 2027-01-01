// Run from dist/qaMondes after gallery.cjs. This is a review queue, not a collision test.
const {M,fs,S}=require('./lib.cjs')
const scenes=require('./scenes.json')
const profiles=JSON.parse(fs.readFileSync('occultation.json'))
const groups=new Map()
for(const {n} of M){
  const id=scenes[n]?.[0] ?? (n===40?n:n-1-10*Math.floor((n-1)%20/10)+1)
  if(!groups.has(id))groups.set(id,[])
  groups.get(id).push(n)
}
async function height(kind){
  const {data,info}=await S('grand0_'+kind+'.webp').ensureAlpha().raw().toBuffer({resolveWithObject:true})
  let top=100
  for(let i=3;i<data.length;i+=4)if(data[i]>64)top=Math.min(top,Math.floor(i/4/info.width)%128)
  return 100-top
}
;(async()=>{
 const target=Math.max(await height(5),await height(14))+2
 let total=0,short=0
 const rows=M.map(({n,title})=>{
   const similar=[...groups.values()].find(a=>a.includes(n)).filter(k=>k!==n)
   const heights=profiles[n-1].map((g,j)=>{
     const h=g.opening.length+15
     total++
     if(h<target)short++
     return '<span class="'+(h<target?'low':'')+'">'+(j+1)+' · '+h+' px</span>'
   })
   const links=similar.map(i=>'<a href="passages.html#'+i+'">'+i+'</a>').join(' ')
   return '<tr><td><a href="passages.html#'+n+'">'+n+' · '+title+'</a></td><td>'+heights.join(' / ')+'</td><td>À examiner</td><td>À comparer '+links+'</td></tr>'
 })
 console.log({total,short,target})
 fs.writeFileSync('gabarits.html',`<!doctype html><meta charset="utf-8"><title>Revue des entrées</title>
 <style>body{background:#0b1417;color:#e3e7df;font:16px/1.5 system-ui;max-width:1180px;margin:auto}td,th{padding:9px;text-align:left;border-bottom:1px solid #264348}a,h1{color:#edce95}.low{color:#ff9272}th{position:sticky;top:0;background:#16292c}</style>
 <h1>Revue des entrées · ${M.length} missions</h1>
 <p>${short} profils sous ${target} px sur ${total}. Hauteur indicatrice de la zone sombre, plafonnée à 90 px. Les ombres, arches et parois peuvent fausser cette mesure. Vérifier aussi la largeur, les armes et les appuis dans la séquence. Aucun résultat automatique ne valide le dessin.</p>
 <p>Cliquer sur une mission pour revoir les deux unités. Les liens de droite signalent les autres missions qui partagent la peinture. Comparer aussi les entrées entre elles sur chaque carte.</p>
 <table><tr><th>Mission</th><th>Voie · hauteur détectée</th><th>Perspective</th><th>Originalité</th></tr>${rows.join('')}</table>`)
})()
