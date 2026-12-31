const {fs,M}=require('./lib.cjs')
const rows=process.argv.slice(2).flatMap(first=>JSON.parse(fs.readFileSync('natif/bilan'+Number(first)+'.json')))
const list=new Map(rows.map(r=>[r.n,r]))
if(list.size!==M.length || M.some(m=>!list.has(m.n)))throw Error('Campagne incomplète')
let count=0,gates=0,alerts=0
let body=M.map(({n,title})=>{
  const r=list.get(n)
  gates+=r.entrances
  count+=r.count
  alerts+=r.alerts.length
  return `<tr><td>${n} · ${title}</td><td>${r.entrances}</td><td>${r.count}</td><td>${r.alerts.length}</td><td><a href="passages.html#${n}">Godot</a> · <a href="galerie.html?natif#${n}">Simulation</a> · <a href="natif/${n}.jpg">Plateau</a> · <a href="natif/s${n}.jpg">Séquences</a></td></tr>`
}).join('')
console.log(list.size,gates,count,alerts)
fs.writeFileSync('controle-natif.html',`<!doctype html><html lang="fr"><meta charset=utf-8><title>Passages · Contrôle natif</title>
<style>body{background:#0b1417;color:#e3e7df;font:16px/1.5 system-ui;max-width:1000px;margin:32px auto;padding:0 12px}a,h1{color:#edce95}table{width:100%;border-collapse:collapse}th,td{text-align:left;padding:7px;border-bottom:1px solid #264348}th{position:sticky;top:0;background:#16292c}tr:hover{background:#16292c}</style>
<h1>Entrées de campagne · 1280 × 800</h1>
<p>${list.size} missions · ${gates} entrées · ${count} positions simulées · ${alerts} alertes de visibilité</p>
<p>Le lien Godot montre les deux grandes unités. Les animations de la galerie simulent la sortie du passage et se terminent en fondu pour boucler. Les séquences montrent sept instants par entrée, du Colosse au Capitaine humain, à taille réelle. La capture de combat Godot est séparée.</p>
<p>Une alerte signale une surface visible inférieure à 320 pixels ou une chute de plus de 21 % entre deux positions dans la zone contrôlée. Le test ne mesure ni les collisions ni la perspective.</p>
<table><thead><tr><th>Mission</th><th>Entrées</th><th>Positions</th><th>Alertes</th><th>Vues</th></tr></thead><tbody>${body}</tbody></table></html>`)
