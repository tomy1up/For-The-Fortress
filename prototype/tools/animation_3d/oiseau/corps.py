"""Corps sans ailes : peinture de Codex gardée, ailes ôtées, dos refermé sous l'aile proche. Coordonnées de gros_VUE ; les vues de l'ouest sont retournées (x' = 1560 - x)."""
from pathlib import Path
import numpy as np, cv2
from PIL import Image
from reperes_ailes import O,LARG
PEINTURES=Path(__file__).resolve().parents[4]/"design/unites_3d/enemy.neutral.eagle"   # peintures de Codex aux teintes accordées
NOIR=(28,12,5); MARGE=(60,330); TOILE=(1720,1500)   # place laissée aux ailes levées et baissées
def vers(v,P):
    ox,oy,z=O[v]; P=np.array(P,float); x0=LARG[v]-ox-1560/z if v[1]=="w" else ox; return P/z+[x0+MARGE[0],oy+MARGE[1]]
def toile(v):
    p=Image.open(PEINTURES/("peinture_%s.png"%v)).convert("RGBA"); p=p.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if v[1]=="w" else p; B=Image.new("RGBA",TOILE); B.paste(p,MARGE); return np.array(B)
# ote_pres, ote_loin : ailes à retirer ; dos : surface refermée ; bord : partie du dos à cerner
V={"se":dict(face=[(1070,260),(1100,215),(1180,205),(1290,250),(1300,300),(1240,345),(1180,380),(1135,450),(1105,440),(1090,390),(1095,330)],ote_pres=[(-60,-60),(868,-60),(868,186),(884,206),(912,232),(925,262),(916,300),(897,338),(866,382),(818,420),(770,442),(735,440),(700,432),(650,449),(600,453),(560,457),(480,470),(320,486),(-60,530)],ote_loin=[(868,186),(868,-60),(1620,-60),(1620,330),(1300,300),(1000,300),(925,262),(884,206)],
        dos=[(985,264),(932,234),(872,240),(800,284),(735,336),(672,388),(612,436),(560,478),(640,520),(800,500),(940,420),(990,300)],bord=(0,7),teinte=(122,62,35)),
   "sw":dict(face=[(1085,290),(1110,235),(1200,225),(1300,265),(1310,310),(1260,350),(1190,385),(1160,445),(1140,440),(1130,395),(1110,330)],ote_pres=[(-60,-60),(870,-60),(870,200),(890,222),(922,246),(938,280),(934,318),(914,364),(868,400),(818,420),(770,428),(735,430),(700,436),(662,444),(622,450),(600,453),(500,467),(370,484),(-60,530)],ote_loin=[(870,200),(870,-60),(1620,-60),(1620,330),(1300,300),(1000,300),(938,280),(890,222)],
        dos=[(1002,268),(946,238),(884,246),(806,292),(742,342),(682,390),(630,432),(600,470),(660,510),(800,490),(940,420),(990,300)],bord=(0,7),teinte=(118,60,35)),
   "ne":dict(ote_pres=[(1620,-60),(1000,-60),(1000,222),(935,258),(874,294),(806,326),(745,346),(712,352),(676,376),(690,414),(722,446),(727,480),(760,560),(1620,760)],ote_loin=[(-60,-60),(600,-60),(600,262),(560,286),(520,310),(496,322),(452,350),(424,382),(404,408),(300,404),(-60,420)],
        dos=[(868,296),(858,330),(836,378),(800,424),(760,460),(722,486),(690,470),(664,390),(700,330),(780,300)],bord=(0,6),teinte=(108,53,32)),
   "nw":dict(ote_pres=[(1620,-60),(1020,-60),(1020,214),(960,256),(905,292),(850,322),(790,340),(735,350),(690,376),(672,392),(686,432),(706,446),(738,498),(770,580),(1620,760)],ote_loin=[(-60,-60),(625,-60),(625,262),(590,290),(560,304),(536,314),(490,350),(466,384),(450,408),(330,420),(-60,420)],
        dos=[(918,296),(908,334),(884,384),(842,432),(790,470),(734,506),(700,490),(664,400),(700,330),(800,300)],bord=(0,6),teinte=(108,53,32))}
def tete(a,face=None):   # masse dorée, oeil et bec, avec leur trait
    r,g,b=(a[:,:,i].astype(int) for i in range(3)); op=a[:,:,3]>120; or_=op&(r>185)&(g>112)&(r-b>90); blanc=op&(r>190)&(g>180)&(b>130); m=(or_|blanc).astype(np.uint8); n,l,s,c=cv2.connectedComponentsWithStats(cv2.dilate(m,np.ones((15,15))),connectivity=8)
    k=1+np.argmax(s[1:,4]); m=((l==k)&(m>0)).astype(np.uint8); G=lambda n:cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(n,n)); zone=cv2.morphologyEx(cv2.copyMakeBorder(m,80,80,80,80,cv2.BORDER_CONSTANT),cv2.MORPH_CLOSE,G(91))[80:-80,80:-80]>0   # face brune et menton, pris entre les plumes dorées et le bec
    m=cv2.morphologyEx((m>0).astype(np.uint8),cv2.MORPH_CLOSE,G(21)); h=m.copy(); ct,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(h,ct,-1,1,-1)
    if face is not None: z=np.zeros_like(h); cv2.fillPoly(z,[face.round().astype(np.int32)],1); h|=z&op.astype(np.uint8)
    large=cv2.dilate(h,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(25,25))); sombre=(a[:,:,:3].max(2)<62)&op; return ((h>0)|((large>0)&sombre))
def courbe(P,n=12):
    P=[np.array(q,float) for q in P]; P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]]; o=[]
    for a,b,c,d in zip(P,P[1:],P[2:],P[3:]):
        for u in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(-a+c)*u+(2*a-5*b+4*c-d)*u*u+(-a+3*b-3*c+d)*u**3))
    return np.array(o+[P[-2]])
ANCRE={"se":[(964,264),(906,297)],"sw":[(982,268),(931,305)],"ne":[(817,320),(721,347)],"nw":[(836,327),(714,368)]}   # racine de l'aile proche, relevée sur la peinture : haut au cou, bas dans le dos
def doux(m,s=1.3): return np.clip(cv2.GaussianBlur(m.astype(np.float32),(0,0),s),0,1)
def corps(v):
    a=toile(v).astype(np.float32); D=V[v]; op=a[:,:,3]>120; T=tete(a.astype(np.uint8),vers(v,D["face"]) if "face" in D else None); E=lambda n:cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(n,n)); M=np.zeros(a.shape[:2],np.uint8)
    for k in ("ote_pres","ote_loin"): cv2.fillPoly(M,[vers(v,D[k]).round().astype(np.int32)],1)
    Tl=cv2.dilate(T.astype(np.uint8),E(9 if v[0]=="s" else 31)); ote=(M>0)|(Tl>0); clair=((a[:,:,3]>230)&(a[:,:,:3].max(2)>66)&(a[:,:,0]<165)&~(cv2.dilate(ote.astype(np.uint8),E(7))>0)).astype(np.float32)
    fond=np.zeros(a.shape[:2]+(3,),np.float32); poids=np.zeros(a.shape[:2],np.float32)   # couleur du dos sous l'aile et la tête : moyenne douce du pelage peint voisin
    Q=4; pt=(a.shape[1]//Q,a.shape[0]//Q); cl=cv2.resize(clair,pt,interpolation=cv2.INTER_AREA); co=cv2.resize(a[:,:,:3]*clair[...,None],pt,interpolation=cv2.INTER_AREA); fond=np.zeros(co.shape,np.float32); poids=np.zeros(cl.shape,np.float32)
    for sg in (22,60,160):
        w=cv2.GaussianBlur(cl,(0,0),sg/Q); c=cv2.GaussianBlur(co,(0,0),sg/Q)/np.maximum(w,1e-5)[...,None]; g=np.clip(w/.12,0,1)*(1-poids); fond+=c*g[...,None]; poids+=g
    fond/=np.maximum(poids,1e-5)[...,None]; fond=cv2.resize(fond,(a.shape[1],a.shape[0]),interpolation=cv2.INTER_LINEAR); bas=a.copy(); bas[:,:,3]*=1-doux(ote)
    ss=2; F=np.zeros((a.shape[0]*ss,a.shape[1]*ss),np.uint8); q=vers(v,D["dos"]); i,j=D["bord"]; c=courbe(q)[i*12:j*12+1]; cv2.fillPoly(F,[(courbe(np.vstack([q,q[:1]]))*ss).round().astype(np.int32)],255); tr=np.zeros_like(F); cv2.polylines(tr,[(c*ss).round().astype(np.int32)],False,255,10*ss,cv2.LINE_AA)
    F,tr=(cv2.resize(k.astype(np.float32),(a.shape[1],a.shape[0]),interpolation=cv2.INTER_AREA)/255 for k in (F,tr)); sous=(cv2.dilate(Tl,E(13))>0)&(cv2.dilate(((bas[:,:,3]>200)|(F>.5)).astype(np.uint8),E(41))>0)&op&(M==0); al=np.maximum(np.maximum(F,tr),doux(sous)); rgb=fond*(1-tr[...,None])+np.array(NOIR,np.float32)*tr[...,None]
    h=bas[:,:,3]/255; A=h+al*(1-h); c=np.dstack([(bas[:,:,:3]*h[...,None]+rgb*(al*(1-h))[...,None])/np.maximum(A,1e-4)[...,None],A*255])
    t=a.copy(); t[:,:,3]*=np.clip(doux(T|(~op&(Tl>0)),1.5)*2-.5,0,1); N=vers(v,ANCRE[v]); m=N.mean(0).astype(int); return c.round().clip(0,255).astype(np.uint8),t.round().astype(np.uint8),N,fond[m[1],m[0]]
def vue(v):
    c,t,N,f=corps(v); Image.fromarray(c).save("corps_%s.png"%v,compress_level=1); Image.fromarray(t).save("tete_%s.png"%v,compress_level=1); B=Image.new("RGBA",TOILE,(168,190,160,255)); B.alpha_composite(Image.fromarray(c)); x=vers(v,[(150,20),(1480,740)]); return v,dict(ancre=N.tolist(),fond=f.tolist()),B.crop(tuple(x.ravel().astype(int))).resize((940,round(940*720/1330)),Image.LANCZOS)
if __name__=="__main__":   # la planche montre le corps seul, sans la tête, pour voir ce qu'elle cachait
    import json; from multiprocessing import Pool
    with Pool(4) as p: L=p.map(vue,("se","sw","ne","nw"))
    json.dump({v:d for v,d,_ in L},open("ancre.json","w")); S=[i for *_,i in L]; G=Image.new("RGB",(1888,S[0].height*2+8),"white"); [G.paste(k,((n%2)*948,(n//2)*(S[0].height+8))) for n,k in enumerate(S)]; G.save("corps.png"); print(G.size)
