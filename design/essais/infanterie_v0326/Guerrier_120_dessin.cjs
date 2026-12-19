const {Resvg}=require('@resvg/resvg-js'), fs=require('fs')
const {PNG}=require('pngjs')
const pi=Math.PI,cos=Math.cos,sin=Math.sin
const atlas=new PNG({width:2000,height:2400})
function cel(t){
let s='<svg xmlns="http://www.w3.org/2000/svg" width="600" height="600" viewBox="0 0 200 200" stroke-linecap="round" stroke-linejoin="round">'
const ink='#201514',green='#c9cc58',shade='#929432',red='#cb382c',leather='#9a6044'
function P(d,c,w=1.85,l=ink){s+='<path d="'+d+'" fill="'+c+'" stroke="'+(w?l:'none')+'" stroke-width="'+w+'"/>'}
function E(x,y,a,b,c,w=1.7){s+='<ellipse cx="'+x+'" cy="'+y+'" rx="'+a+'" ry="'+b+'" fill="'+c+'" stroke="'+(w?ink:'none')+'" stroke-width="'+w+'"/>'}
function at(x,y){s+='<g transform="translate('+x+' '+y+')">'}
function end(){s+='</g>'}
const z=cos(2*pi*(t-.03)),rise=3.1*cos(4*pi*(t-.065)), sway=1.8*sin(2*pi*t)
function leg(f,near){
let x=near?89:98,y=111+rise,h=near?190:187
let u=Math.max(0,(f-.51)/.49),a=2*pi*u
let boot=x+48.45-190*f+190*(u-sin(a)/(2*pi))
let up=30*sin(pi*u)**2*(1+.45*cos(pi*u)), heel=h-up
let bend=sin(pi*u)**2
let k=x+.55*(boot-x)+8+13*bend, v=y+.49*(heel-21-y)-8*bend-3
let reach=Math.max(0,k-boot-13)*.25
let c=near?green:'#68652b',d=near?shade:'#454523',b=near?'#a16a4d':'#603e32',m=near?'#75432f':'#432c27'
P(`M${x-13} ${y-6} Q${x-17} ${y+9} ${k-13} ${v+2} Q${boot-13} ${heel-31-reach} ${boot-11} ${heel-17} L${boot+10} ${heel-15} Q${boot+10} ${heel-25+reach} ${k+9} ${v+10+reach*.7} Q${k+21} ${v-3} ${k+5} ${v-13} L${x+9} ${y-13} Z`,c)
P(`M${x-11} ${y-4} Q${x-14} ${y+9} ${k-11} ${v+2} Q${boot-11} ${heel-30} ${boot-9} ${heel-18} L${boot+2} ${heel-20} Q${boot-4} ${heel-28} ${k-4} ${v+3} L${k+2} ${v} Q${k-7} ${v+1} ${x+10} ${y-8} Z`,d,0)
let drop=14*sin(a)*sin(pi*u)**2,lean=8*Math.tanh((k-boot)/19)
at(boot,heel)
P(`M-11 -22 L12 -21 L11 -13 Q28 ${-17+drop} 27 ${-3+drop} Q19 ${1+drop} -12 0 Q-16 -5 -11 -22Z`,b)
P(`M-10 -20 L11 -19 L10 -14 Q-5 -14 -6 -5 L-12 -4 Z`,m,0)
P(`M-12 -4 Q8 ${-2+drop} 27 ${-7+drop} L27 ${-3+drop} Q17 ${1+drop} -12 0 Z`,m,1.3)
P(`M${lean-14} -32 Q${lean} -29 ${lean+14} -31 L13 -18 Q-1 -16 -14 -20 Z`,b)
P(`M${lean-12} -30 l6 1 L-7 -20 L-12 -21 Z`,m,0)
P(`M12 -12 Q17 ${-12+drop} 20 ${-10+drop}`,'none',1.6,near?'#d89b72':'#916249')
end()
}
leg((t+.5)%1,false);leg(t,true)
let bx=94+sway,by=92+rise
at(bx,by)
let j=53+15*z, q=-3-6*z*z+4*sin(2*pi*t)
P(`M16 -29 Q33 -32 ${j-13} ${q-11} Q${j+6} ${q-11} ${j-3} ${q+10} Q23 18 12 -5Z`,shade)
P(`M${j-16} ${q-10} l9 -2 -1 23 -10 -2Z`,leather)
at(j,q)
P('M-9 8 Q-17 -10 -4 -12 Q12 -16 13 -4 Q15 5 7 11 Q-2 14 -9 8Z',green)
P('M-10 -3 Q-8 9 10 5 Q3 16 -9 7Z',shade,0)
P('M-7 1 Q-5 -7 0 -7 L3 -6 L2 -2 L-2 -1 Q-3 3 3 4 L9 3 M4 3 L6 -2','none',1.5)
end()
P('M-22 -8 L-36 25 L-23 23 L-25 34 L-7 27 L2 41 L12 30 L23 37 L25 23 L34 25 L21 -8 Z',red)
P('M-17 20 L-12 26 L-5 18 L1 35 L6 18Z','#e54b37',0)
P('M-24 13 L22 18 L28 23 L15 21 L12 27 L4 22 L-11 30 L-10 21 L-27 21 Z','#93211f',0)
P('M-22 8 Q-31 -37 -10 -46 L20 -48 Q44 -26 22 13Z',red)
P('M-23 -29 Q-17 -7 18 2 L17 10 L-22 7 Z','#952322',0)
P(`M${25+3*z} -44 Q17 -17 ${-20+3*z} 3 L-9 12 Q23 -9 ${35+3*z} -39Z`,leather)
P('M-26 -1 Q-2 8 26 6 L24 18 Q2 19 -28 10Z',leather)
E(11+3*z,12,9,10,'#747782');E(12+3*z,11,6,7,'#bfc4c1',1);E(14+3*z,9,2,2,'white',0)
end()
at(109+sway*.55,42+rise*.78)
P('M-16 -14 Q-29 -21 -40 -16 L-32 -11 L-45 -6 Q-37 1 -21 -4Z',red)
P('M-20 1 Q-18 -26 19 -16 Q34 -13 33 6 Q46 10 41 18 Q43 30 29 29 L9 26 L1 21 L-11 20Z',green)
P('M-16 -1 L29 -7 L34 0 L12 -1 L18 9 L8 12 Q6 21 34 27 L14 25 L-9 17 Z',shade,0)
P('M-20 -9 Q-13 -34 12 -28 Q29 -25 34 -8 L36 -4 Q11 -8 -20 -6Z',red)
P('M-18 -9 Q-4 -20 27 -12 Q9 -10 -18 -8Z','#962220',0)
P('M-9 -21 Q0 -29 15 -24 Q4 -25 -9 -21Z','#ff7252',0)
P('M-16 -7 Q-4 -14 22 -10 L4 -9 L-1 -5 Z','#a72b23',0)
P('M-8 12 Q-20 9 -34 -9 Q-17 -10 -5 1',green)
P('M-13 6 L-25 -5 Q-11 -2 -13 6Z','#777b27',1)
P('M12 -4 L27 1 Q17 11 12 -4Z M29 1 L34 -2 Q35 5 29 4Z','#ffd445',1.5)
E(22,1,1.9,2,ink,0)
P('M26 3 Q30 12 36 7 M10 15 Q24 11 41 16','none',1.6)
P('M12 15 Q8 11 14 6 L20 14Z M37 13 L41 8 L42 15Z','#fff2c4',1.6)
P('M27 21 L36 22 L36 24 L28 24 Z','#9ea444',0)
P('M22 18 Q34 17 38 20 L32 21Z','#eced89',0)
end()
let X=56-14*z,Y=83+rise-6*z*z-2*z,el=54-12*z
P(`M${bx-9} ${by-33} C${bx-24} ${by-50} ${el} ${by-26} ${el-10} ${by-10} Q${el-14} ${by+6} ${el+5} ${by+4} Q${bx+13} ${by-7} ${bx-9} ${by-33}Z`,green)
P(`M${el-9} ${by-10} Q${el} ${by-3} ${bx-6} ${by-16} Q${bx-16} ${by} ${el+5} ${by+2} Q${el-10} ${by+3} ${el-9} ${by-10}`,shade,0)
P(`M${el+13} ${by-6} Q${el+10} ${by+13} ${el-10} ${by+7} Q${el-24} ${by+2} ${X-11} ${Y-4} L${X+9} ${Y-3}Z`,green)
P(`M${X-13} ${Y+4} Q${X} ${Y+13} ${X+12} ${Y+3} L${el+11} ${by-1} Q${el} ${by+8} ${el-14} ${by-1}Z`,leather)
P(`M${bx-13} ${by-16} q-7 5 -15 4 q7 5 15 -4`,'#78752b',0)
P(`M${bx-14} ${by-29} q-7 -10 -17 -2 q8 -13 17 2Z`,'#e3e876',0)
E(bx-19,by-26,4,2,'#eced86',0)
at(X,Y)
let h=9*z-2
P(`M${h+2} -55 Q${h-40} -36 ${h-22} -7 Q${h-17} -24 ${h+5} -24 L${h+6} -34 Q${h-2} -39 ${h+2} -55Z`,'#979599')
P(`M${h-1} -52 Q${h-35} -35 ${h-22} -12 Q${h-26} -33 ${h-1} -52Z`,'#e5e3df',0)
P(`M${h-6} -46 l-2 14 -11 8 Z`,'#c9cbcd',0)
P(`M${h-6} -32 q6 -5 12 0 L${6-h*.65} 23 q-7 6 -13 0Z`,leather)
P(`M${h*.65-6} -19 q6 -4 12 0 M${-h*.55-6} 18 q6 -3 12 0`,'none',1.6)
P('M-11 9 Q-16 3 -12 -9 Q-10 -16 4 -14 Q13 -13 10 -7 Q14 -4 11 0 Q13 5 9 7 Q10 15 0 13Z',green)
P('M-11 -7 Q-9 9 7 11 Q-9 15 -12 5Z',shade,0)
P('M10 -7 Q6 -10 -1 -9 M11 0 Q5 -3 -1 -2 M9 7 Q6 4 -1 4','none',1.45)
end()
return s+'</svg>'
}
for(let n=0;n<120;n++){
const a=PNG.sync.read(new Resvg(cel(n/120),{font:{loadSystemFonts:false},fitTo:{mode:'width',value:400}}).render().asPng())
const b=new PNG({width:200,height:200})
for(let i=0;i<40000;i++){let p=8*(i+Math.floor(i/200)*200),l=[p,p+4,p+1600,p+1604],w=l.reduce((v,k)=>v+a.data[k+3],0)
for(let c=0;c<3;c++)b.data[4*i+c]=Math.round(l.reduce((v,k)=>v+a.data[k+c]*a.data[k+3],0)/(w||1))
b.data[4*i+3]=Math.round(w/4)}
PNG.bitblt(b,atlas,0,0,200,200,n%10*200,Math.floor(n/10)*200)
if(n%10==0)fs.writeFileSync('test'+n+'.png',PNG.sync.write(b))
}
fs.writeFileSync('cycle120.png',PNG.sync.write(atlas))
