"""Marche d'une créature faite de blocs rigides (golem) : chaque bloc de la peinture est découpé au trait, complété sous ses voisins, puis porté par un squelette calculé.
  python blocs.py pieces ID            découpe, planche des pièces et pose fixe comparée à la peinture
  python blocs.py essai ID [POSES]     quelques poses par vue (8 par défaut)
  python blocs.py film ID              marche en grand, .webm
  python blocs.py tout ID              toutes les poses, planches du jeu et animation.json
Réglages : design/unites_3d/ID/unite.json, bloc « blocs ». Les vues de gauche sont travaillées retournées, regard à droite, une demi-foulée plus tard : le pied droit se pose toujours à la première pose."""
import json, math, os, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

RACINE=Path(__file__).resolve().parents[3]; TRAVAIL=Path(os.environ.get("ANIMATION_TRAVAIL","C:/Projet/.tools/animation_3d")); VUES=("se","sw","ne","nw"); S=4; FOND=(160,190,168)
def unite(ident): return json.loads((RACINE/f"design/unites_3d/{ident}/unite.json").read_text(encoding="utf-8"))
def sur(i,bg=FOND): a=i[:,:,3:]/255.; return (i[:,:,:3]*a+np.array(bg)*(1-a)).round().clip(0,255).astype(np.uint8)
def disque(r): r=max(int(round(r)),1); return cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*r+1,2*r+1))
def rempli(poly,forme): m=np.zeros(forme,np.uint8); cv2.fillPoly(m,[np.round(np.array(poly,np.float64)).astype(np.int32)],1); return m>0

# --- Découpe -----------------------------------------------------------------
class Vue:
    """Peinture d'une vue, regard à droite, et ses pièces (image complète, alpha à part)."""
    def __init__(s,ident,v):
        s.ident,s.v=ident,v; u=unite(ident)["blocs"]; s.u=u; s.c=u["vues"][v]; s.gauche=v[1]=="w"; s.mode=u["modes"]["face" if v[0]=="s" else "dos"]; k=s.c.get("lecture",1)
        a=np.array(Image.open(RACINE/f"design/unites_3d/{ident}/peinture_{v}.png").convert("RGBA")); s.H,s.W=a.shape[:2]; s.a=a[:,::-1].copy() if s.gauche else a; s.ech=s.c["echelle"]
        s.pt=lambda p: np.array([(s.W-1-p[0]/k) if s.gauche else p[0]/k,p[1]/k],np.float64); s.poly=lambda P: [s.pt(p) for p in P]; s.trait=s.c["trait"]
        s.decoupe()
    def decoupe(s):
        a=s.a; rgb=a[:,:,:3].astype(np.float32); dur=a[:,:,3]>128; mx=rgb.max(2); pierre=(mx>=s.u.get("encre",38))&dur; n,l,st,_=cv2.connectedComponentsWithStats(pierre.astype(np.uint8),connectivity=4)
        petit=np.isin(l,np.where(st[:,4]<s.c.get("miettes",60))[0]); pierre&=~petit
        noms=list(s.c["pieces"]); carte=np.full(a.shape[:2],-1,np.int16)
        for i,nom in enumerate(noms):  # premier polygone servi
            for P in s.c["pieces"][nom]: z=rempli(s.poly(P),carte.shape); carte[z&(carte<0)]=i
        # un bloc entouré de trait appartient en entier à la pièce qui en a la plus grande part ; les éclats vont au voisin
        for q in range(1,n):
            if petit[l==q].any() if st[q,4]<400 else False: continue
            z=l==q; h=np.bincount(carte[z][carte[z]>=0],minlength=len(noms)); 
            if h.sum() and h.max()>=.8*h.sum(): carte[z]=h.argmax()
        for _ in range(3):
            for i in range(len(noms)):
                nn,ll,ss,_c=cv2.connectedComponentsWithStats(((carte==i)&pierre).astype(np.uint8),connectivity=4)
                for q in range(1,nn):
                    if ss[q,4]<s.c.get("eclat",.06)*ss[1:,4].max():
                        z=ll==q; t=cv2.dilate(z.astype(np.uint8),disque(2))>0; v=carte[t&pierre&(carte!=i)]
                        if v.size>.25*ss[q,4]**.5: carte[z]=np.bincount(v[v>=0]).argmax()
        d=[cv2.distanceTransform(1-((carte==i)&pierre).astype(np.uint8),cv2.DIST_L2,5) if ((carte==i)&pierre).any() else np.full(carte.shape,1e6,np.float32) for i in range(len(noms))]; D=np.stack(d); proche=D.argmin(0)
        bord=cv2.distanceTransform(dur.astype(np.uint8),cv2.DIST_L2,5)  # distance au vide
        s.noms=noms; s.pieces={}; s.visible={}; encre=np.array(s.c.get("couleur_trait",[20,15,18]),np.float32); corps=[k for k in s.c.get("reste",["torse","bassin"]) if k in noms]
        M={}
        for i,nom in enumerate(noms):
            if nom.startswith("_"): continue
            z=(carte==i)&pierre; e=dur&~pierre&((D[i]<=s.trait)|((proche==i)&(D[i]<=s.trait*1.35))); m=(z|e).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,disque(s.trait*.42))>0; m=(m&(D[i]<=s.trait*1.35))|z; nn,ll=cv2.connectedComponents(m.astype(np.uint8)); garde=np.unique(ll[z]); m&=np.isin(ll,garde); M[nom]=m
        libre=dur&~pierre&~np.any(list(M.values()),axis=0); qui=np.stack([D[noms.index(k)] for k in corps]).argmin(0)
        for q,k in enumerate(corps):
            i=noms.index(k); x=M[k]|(libre&(qui==q)&(D[i]<=s.trait*s.c.get("coin",3.5))); x=cv2.morphologyEx(x.astype(np.uint8),cv2.MORPH_OPEN,disque(s.trait*.7)); x=(cv2.GaussianBlur(x.astype(np.float32),(0,0),s.trait*.45)>.5)&dur; nn,ll=cv2.connectedComponents((x|M[k]).astype(np.uint8)); M[k]=np.isin(ll,np.unique(ll[(carte==i)&pierre]))&(x|M[k])
        for i,nom in enumerate(noms):
            if nom.startswith("_"): continue
            z=(carte==i)&pierre; m=M[nom]|(cv2.dilate(M[nom].astype(np.uint8),disque(1.5))>0)&(a[:,:,3]>0)&~dur; seul=m&~z&(proche==i); partage=m&~z&(proche!=i)&dur; al=np.where(m,a[:,:,3]/255.,0).astype(np.float32); col=rgb.copy(); s.visible[nom]=m
            for g_ in s.c.get("greffes",{}).get(nom,[]):  # bande peinte du voisin, gardée aussi sous lui : la couture ne s'ouvre pas
                e=rempli(s.poly(g_["poly"]),z.shape)&M[g_["de"]]&~m; al[e]=a[:,:,3][e]/255.; m=m|e; s.visible[nom]=m
            # prolongement sans trait, sous les pièces de devant
            r=s.c.get("prolonge",{}).get(nom)
            if r:
                dessous=np.isin(np.array([1 if noms[q] in r["sous"] else 0 for q in range(len(noms))])[proche],[1])&dur&~m; dessous&=bord>s.trait*1.5; lave=(rgb[:,:,0]-rgb[:,:,2]>45); zs=z&~(cv2.dilate(lave.astype(np.uint8),disque(s.trait*.3))>0) if r.get("sans_lave") else z; q=cv2.distanceTransformWithLabels(1-zs.astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); ou=q[0]<=r["px"]; yx=np.zeros((q[1].max()+1,2),np.int32); Y,X=np.where(zs); yx[q[1][Y,X]]=np.stack([Y,X],1); src=yx[q[1]]; c2=rgb[src[:,:,0],src[:,:,1]]; c2=cv2.GaussianBlur(c2,(0,0),1.2); e=ou&dessous; col[e]=c2[e]*r.get("ombre",.9); al[e]=1; col[partage&~seul&ou]=rgb[partage&~seul&ou]
                # le trait partagé reste à la pièce de devant : dessous, la matière continue
                if r.get("sans_trait"): e=partage&~seul&dur; col[e]=c2[e]*r.get("ombre",.9)
            # blocs refermés : polygone complet, rempli de pierre et cerné d'encre
            for f in s.c.get("formes",{}).get(nom,[]):
                X=rempli(s.poly(f["poly"]),z.shape); U=z|X; U2=cv2.dilate(U.astype(np.uint8),disque(s.trait*.5))>0; I=cv2.erode(U.astype(np.uint8),disque(s.trait*.5))>0; neuf=(X|(U2&~m))&~z; neuf&=cv2.dilate(X.astype(np.uint8),disque(s.trait))>0
                L=(z if f.get("teinte") is None else rempli(s.poly(f["teinte"]),z.shape)&pierre); w=L.astype(np.float32); g=s.trait*2.2; base=cv2.GaussianBlur(rgb*w[:,:,None],(0,0),g)/np.maximum(cv2.GaussianBlur(w,(0,0),g),1e-4)[:,:,None]; moy=rgb[L].mean(0); part=np.clip(cv2.GaussianBlur(w,(0,0),g)*6,0,1)[:,:,None]; c2=(base*part+moy*(1-part))*f.get("ombre",.86)
                for fa in f.get("facettes",[]): w=cv2.GaussianBlur(rempli(s.poly(fa["poly"]),z.shape).astype(np.float32),(0,0),.8)[:,:,None]; c2=c2*(1-w)+np.array(fa["ton"],np.float32)*w
                ok=neuf&U2; fin=ok&I; col[fin]=c2[fin]; col[ok&~I]=encre; al[ok]=1
                couture=partage&~seul&I&(cv2.dilate(X.astype(np.uint8),disque(3))>0)&f.get("ouvre",True); col[couture]=c2[couture]
            for R_ in s.c.get("retire",{}).get(nom,[]): e=rempli(s.poly(R_),z.shape)&~z; al[e]=0; m=m&~e; s.visible[nom]=m
            s.pieces[nom]=np.dstack([col*al[:,:,None],al*255]).astype(np.float32)
        s.peint=a
    # --- Mise à l'échelle du rendu et pose ------------------------------------
    def prepare(s):
        g=s.ech*S; s.grand={}
        for nom,p in s.pieces.items():
            y,x=np.where(p[:,:,3]>0); x0,x1,y0,y1=max(x.min()-4,0),min(x.max()+5,s.W),max(y.min()-4,0),min(y.max()+5,s.H); q=p[y0:y1,x0:x1]; w,h=max(int(round((x1-x0)*g)),1),max(int(round((y1-y0)*g)),1); s.grand[nom]=(cv2.resize(q,(w,h),interpolation=cv2.INTER_AREA if g<1 else cv2.INTER_CUBIC).clip(0,255),x0,y0,(x1-x0)/w,(y1-y0)/h)
        s.sol=s.pt(s.c["appui"])
    def pose_piece(s,nom,pivot,angle,dep):
        """Matrice vers la toile : rotation autour de pivot (px de peinture), puis déplacement."""
        im,x0,y0,kx,ky=s.grand[nom]; c,z=math.cos(angle),math.sin(angle); R=np.array([[c,-z],[z,c]]); A=np.array([[kx,0],[0,ky]]); t=np.array([x0+.5*kx-.0,y0+.5*ky]); g=s.ech*S; o=np.array(s.u["appui"],np.float64)*S
        return im,np.hstack([g*R@A,(g*(R@(t-pivot)+pivot+dep-s.sol)+o)[:,None]])
    def rend(s,G,taille=None):
        n=s.u["case"]*S; T=np.zeros((n,n,4),np.float32); M={k:s.pose_piece(k,*G[k]) for k in s.grand if k in G}; g=s.ech*S; o=np.array(s.u["appui"],np.float64)*S
        def ecran(nom,p): p=np.asarray(p,np.float64); piv,an,dep=G[nom]; c,z=math.cos(an),math.sin(an); return g*(np.array([[c,-z],[z,c]])@(p-piv)+piv+dep-s.sol)+o
        for nom in s.c["ordre"]:
            if nom.startswith("joint:"):  # articulation sombre entre deux blocs, derrière eux
                _,A,B=nom.split(":"); j=s.c["joints"][A+":"+B]; p,q=ecran(A,s.pt(j["de"])),ecran(B,s.pt(j["a"])); L=np.zeros((n,n),np.uint8); cv2.line(L,tuple(int(round(v*16)) for v in p),tuple(int(round(v*16)) for v in q),255,max(int(round(j["large"]*g/s.c.get("lecture",1))),1),cv2.LINE_AA,4); l=(L/255.)[:,:,None].astype(np.float32); e=np.array(s.c.get("couleur_trait",[20,15,18])+[255],np.float32); T=e*l+T*(1-l); continue
            if nom not in M: continue
            im,A=M[nom]; w=cv2.warpAffine(im,A,(n,n),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT); T=w+T*(1-w[:,:,3:]/255.)
        T=cv2.resize(T,(taille or s.u["case"],)*2,interpolation=cv2.INTER_AREA); al=T[:,:,3:]; rgb=np.where(al>0,T[:,:,:3]*255/np.maximum(al,1e-3),0); I=np.dstack([rgb,al[:,:,0]]).round().clip(0,255).astype(np.uint8); I=I[:,::-1].copy() if s.gauche else I
        return I
    def repos(s): z=np.zeros(2); return {k:(z,0.,z) for k in s.grand}

# --- Mouvement ----------------------------------------------------------------
def lisse(u): return 3*u*u-2*u**3
def pied(t,m):
    """Position du pied le long du chemin (en foulées), levée et bascule. Repris de la marche approuvée."""
    x=t%1.; h=m["appui"]
    if x<h: return h/2-x,0.,0.
    u=(x-h)/(1-h); return -h/2+h*lisse(u)-(1-h)*(2*u**3-3*u*u+u),math.sin(math.pi*u)**2,math.sin(2*math.pi*u)*math.sin(math.pi*u)
def angle(v): return math.atan2(v[1],v[0])
def ecart(a,b): return (a-b+math.pi)%(2*math.pi)-math.pi
def geste(V,t):
    """Place de chaque pièce au temps t (0 à 1). Longueurs des réglages : pixels de la peinture sud-est."""
    u=V.u; m=V.mode; c=V.c; f=u["vues"]["se"]["echelle"]/V.ech; q=t+(.5 if V.gauche else 0.); th=2*math.pi*q; G={}; P=V.pt
    av=np.array([.8944,.4472*(1 if V.v[0]=="s" else -1)]); tr=u["tronc"]
    coeur=f*np.array([tr["cote"][0]*math.sin(th+tr["cote"][1]),tr["haut"][0]*math.sin(2*th+tr["haut"][1])+tr["haut"][2]]); roule=tr["roule"][0]*math.sin(th+tr["roule"][1]); cp=P(c["pivots"]["torse"])
    for k in ("torse","bassin"): G[k]=(cp,roule*(1 if k=="torse" else tr.get("bassin",.4)),coeur*(1 if k=="torse" else 1.))
    def suit(p,nom="torse"): piv,an,dep=G[nom]; p=np.asarray(p,np.float64); co,si=math.cos(an),math.sin(an); return np.array([[co,-si],[si,co]])@(p-piv)+piv+dep-p
    if "tete" in V.grand: h=P(c["pivots"]["tete"]); te=u["tete"]; G["tete"]=(h,roule*te["suit"]+te["hoche"]*math.sin(2*th+te["phase"]),suit(h)+f*np.array([0,te["haut"]*math.sin(2*th+te["phase"])]))
    b=u["bras"]
    for cote,sg in (("p",1),("l",-1)):
        s_=sg*math.sin(th+b["phase"]); amp=c.get("bras",{}).get(cote,{})
        e=P(c["pivots"]["coude_"+cote]); 
        if "epaule_"+cote in V.grand:
            C=P(c["pivots"]["epaule_"+cote]); an=G["torse"][1]+b["epaule"]*amp.get("epaule",1)*s_; d=suit(C)+f*np.array(b.get("glisse",[0,0]))*s_; G["epaule_"+cote]=(C,an,d); base="epaule_"+cote
        else: base="torse"
        ra=amp.get("retard",b["retard"]); s2=sg*math.sin(th+b["phase"]-ra); G["avant_"+cote]=(e,G[base][1]+b["avant"]*amp.get("avant",1)*s2,suit(e,base)+f*np.array(amp.get("pousse",[0,0]))*s2)
    j=u["jambes"]; unit=f*j["foulee"]
    for cote,ph in (("p",0.),("l",.5)):
        K=c["jambes"][cote]; d,lev,bas=pied(q-ph,j); off=av*d*unit+f*np.array([0,-j["leve"]*lev])+np.array(K["neutre"],np.float64)*f
        hp,ch=P(K["hanche"]),P(K["cheville"]); h2=hp+suit(hp,"bassin"); c2=ch+off; r0,r1=ch-hp,c2-h2; L0,L1=np.linalg.norm(r0),np.linalg.norm(r1); Lm=K["long"]/c.get("lecture",1); pli=lambda L: .5*math.sqrt(max(Lm*Lm-L*L,0)); dp=(pli(L1)-pli(L0))*j.get("genou",.6); rot=ecart(angle(r1),angle(r0))
        G["pied_"+cote]=(ch,j["bascule"]*bas,off)
        for nom,part,tour in (("cuisse_"+cote,K["cuisse"],K.get("tour",[.75,.6])[0]),("tibia_"+cote,K.get("tibia"),K.get("tour",[.75,.6])[1])):
            if nom not in V.grand: continue
            ce=P(part["centre"]); fr=part["part"]; vise=h2+r1*fr+av*dp*part.get("avance",1)-(hp+r0*fr); G[nom]=(ce,rot*tour,vise)
    return G

# --- Commandes -----------------------------------------------------------------
def dossier(ident): d=TRAVAIL/ident; d.mkdir(parents=True,exist_ok=True); return d
def police(n): return ImageFont.truetype("arialbd.ttf",n)
def attendu(V):  # la peinture, à l'échelle de la planche
    g=V.ech*S; n=V.u["case"]*S; p=V.peint.astype(np.float32); p[:,:,:3]*=p[:,:,3:]/255.; h,w=int(round(V.H*g)),int(round(V.W*g)); q=cv2.resize(p,(w,h),interpolation=cv2.INTER_AREA if g<1 else cv2.INTER_CUBIC).clip(0,255); o=np.array(V.u["appui"])*S-V.sol*g; T=cv2.warpAffine(q,np.array([[1,0,o[0]],[0,1,o[1]]],np.float64),(n,n)); T=cv2.resize(T,(V.u["case"],)*2,interpolation=cv2.INTER_AREA); al=T[:,:,3:]; I=np.dstack([np.where(al>0,T[:,:,:3]*255/np.maximum(al,1e-3),0),al[:,:,0]]).round().clip(0,255).astype(np.uint8); return I[:,::-1].copy() if V.gauche else I
def pieces(ident):
    D=dossier(ident)
    for v in VUES:
        V=Vue(ident,v); V.prepare(); r=V.rend(V.repos()); a=attendu(V); d=np.abs(sur(r).astype(int)-sur(a).astype(int)).max(2); print(f"POSE {v} écart moyen {d.mean():.2f} pixels à plus de 40 : {(d>40).sum()}")
        cv2.imwrite(str(D/f"pose_{v}.png"),cv2.resize(cv2.hconcat([sur(a),sur(r),np.repeat((d*3).clip(0,255).astype(np.uint8)[:,:,None],3,2)]),None,fx=2.4,fy=2.4,interpolation=cv2.INTER_CUBIC)[:,:,::-1])
        C=[]; k=430/max(V.H,V.W)
        for nom,p in V.pieces.items():
            al=p[:,:,3:]; i=np.dstack([np.where(al>0,p[:,:,:3]*255/np.maximum(al,1e-3),0),al[:,:,0]]).clip(0,255).astype(np.uint8); g=sur(i,(214,90,190)); vis=V.visible[nom]; neuf=(p[:,:,3]>128)&~vis; e=neuf^(cv2.erode(neuf.astype(np.uint8),np.ones((3,3),np.uint8))>0); g[e]=(0,255,120); g=cv2.resize(g,(430,int(V.H*k)),interpolation=cv2.INTER_AREA); I=Image.fromarray(g); ImageDraw.Draw(I).text((6,4),nom,font=police(20),fill="white"); C.append(np.array(I))
        while len(C)%4: C.append(np.zeros_like(C[0]))
        Image.fromarray(np.vstack([np.hstack(C[q:q+4]) for q in range(0,len(C),4)])).save(D/f"pieces_{v}.png")
def une(a):
    ident,v,ts=a; V=Vue(ident,v); V.prepare(); return v,[V.rend(geste(V,t)) for t in ts]
def essai(ident,n=8,vues=VUES):
    D=dossier(ident); z=2.; 
    with ProcessPoolExecutor(len(vues)) as ex: R=dict(ex.map(une,[(ident,v,[i/n for i in range(n)]) for v in vues]))
    B=unite(ident)["blocs"]; x0,y0,x1,y1=B.get("cadre",[0,0,B["case"],B["case"]])
    for v in vues:
        L=[cv2.resize(sur(i)[y0:y1,x0:x1],None,fx=z,fy=z,interpolation=cv2.INTER_CUBIC) for i in R[v]]; 
        while len(L)%4: L.append(np.full_like(L[0],255))
        I=Image.fromarray(np.vstack([np.hstack(L[q:q+4]) for q in range(0,len(L),4)])); d=ImageDraw.Draw(I); [d.text((i%4*L[0].shape[1]+6,i//4*L[0].shape[0]+4),str(i*48//n+1),font=police(18),fill="black") for i in range(n)]; I.save(D/f"essai_{v}.png")
def tout(ident):
    B=unite(ident)["blocs"]; n=B["poses"]; D=dossier(ident)/"planches"; D.mkdir(exist_ok=True); lots=[(ident,v,[i/n for i in range(k,n,3)]) for v in VUES for k in range(3)]
    with ProcessPoolExecutor(12) as ex: R=list(ex.map(une,lots))
    c=B["case"]; bornes=[]
    for q,v in enumerate(VUES):
        P=np.zeros((c,c*n,4),np.uint8)
        for k in range(3):
            for j,i in enumerate(range(k,n,3)): P[:,i*c:i*c+c]=R[q*3+k][1][j]
        P[P[:,:,3]==0]=0; Image.fromarray(P).save(D/f"walk_{v}.png",optimize=True); m=(P[:,:,3]>40).reshape(c,n,c).any(1); y,x=np.where(m); bornes.append((x.min(),y.min(),x.max()+1,y.max()+1))
    b=np.array(bornes); x0,y0=b[:,:2].min(0); x1,y1=b[:,2:].max(0); A={k:{"file":f"walk_{v}.png","frames":n,"frame_size":[c,c],"mode":"distance","stride":B["foulee_jeu"]} for k,v in [("walk","se")]+[("walk_"+v,v) for v in VUES]}
    (D/"animation.json").write_text(json.dumps({"version":1,"id":ident,"display_height":B["hauteur_jeu"],"foot":[float(x) for x in B["appui"]],"facing":"right","directions":"four","body":[int(x0),int(y0),int(x1-x0),int(y1-y0)],"animations":A},indent=2)+"\n",encoding="utf-8"); print("PLANCHES",n,"poses, bornes",bornes,"poids",sum((D/f"walk_{v}.png").stat().st_size for v in VUES)//1024,"Ko")
def premul(im,e): h=max(int(round(im.shape[1]*e)),1); q=im.astype(np.float32); q[:,:,:3]*=q[:,:,3:]/255.; return cv2.resize(q,(h,h),interpolation=cv2.INTER_AREA if e<1 else cv2.INTER_LINEAR)
def colle(T,im,e,x,y,B):
    h=im.shape[0]; x0,y0=int(round(x-B["appui"][0]*e)),int(round(y-B["appui"][1]*e)); X0,Y0,X1,Y1=max(x0,0),max(y0,0),min(x0+h,T.shape[1]),min(y0+h,T.shape[0]); b=im[Y0-y0:Y1-y0,X0-x0:X1-x0]; T[Y0:Y1,X0:X1]=np.clip(T[Y0:Y1,X0:X1]*(1-b[:,:,3:]/255.)+b[:,:,:3],0,255)
def panneau_film(a):
    """Un morceau du film d'une direction : images déjà calculées ici, renvoyées en bandes."""
    ident,v,L=a; cv2.setNumThreads(1); u=unite(ident); B=u["blocs"]; n=B["poses"]; W,H,bas=620,440,150; z=B.get("grossit",2.); pas=B["foulee_jeu"]*z*B["case"]/B["hauteur_jeu"]; pj=B["hauteur_jeu"]*u["jeu"]["taille"]/B["case"]; V=Vue(ident,v); V.prepare(); C={}; R=[]
    sx,sy=(1 if v[1]=="e" else -1),(1 if v[0]=="s" else -1); P=np.random.RandomState(3).uniform(-1,1,(90,2))
    for t in L:
        i=int(t*n)%n
        if i not in C: im=V.rend(geste(V,i/n),512); C[i]=[(premul(im,e*B["case"]/512),e) for e in (z,pj,2*pj)]
        Z=np.zeros((H+bas,W,3),np.uint8); Z[:]=(120,134,104)
        for a_,b_ in P: w=(a_*W*.8-t*pas*.8944+W*.8)%(W*1.6)-W*.8; cv2.ellipse(Z,(int(W/2+sx*w),int(H*.72+sy*w*.5+b_*H*1.1)),(11,5),0,0,360,(104,117,90),-1,cv2.LINE_AA)
        Z[H:]=(96,110,84); colle(Z[:H],*C[i][0],W/2,H*.86,B); [colle(Z[H:],*C[i][j],230+(j-1)*170,bas-14,B) for j in (1,2)]; R.append(Z)
    return R
def film(ident):
    """Marche en grand, quatre directions, sol qui défile à l'allure du jeu : 8 s à ×1,5 puis 5 s au ralenti ×0,5, et la taille réelle sous chaque vue."""
    u=unite(ident); B=u["blocs"]; D=dossier(ident); cyc=1.5*u["jeu"]["vitesse"]*30.187/(B["foulee_jeu"]*u["jeu"]["taille"]); print("cycles par seconde à ×1,5 :",round(cyc,3)); T_=[]; t=0.
    for s_,k,nom in ((8,1.,"vitesse ×1,5"),(5,1/3,"ralenti ×0,5")):
        for _ in range(s_*60): T_.append((t,nom)); t+=cyc/60*k
    N=75; ordre=("nw","ne","sw","se"); NOM={"se":"sud-est","sw":"sud-ouest","ne":"nord-est","nw":"nord-ouest"}; E={}
    for v in ordre:
        for nom in ("vitesse ×1,5","ralenti ×0,5"): I_=Image.new("L",(620,34)); ImageDraw.Draw(I_).text((12,4),f"{NOM[v]}   {nom}",font=police(20),fill=255); E[v,nom]=np.array(I_)[:,:,None]/255.
    f=cv2.VideoWriter(str(D/"marche_en_grand.webm"),cv2.VideoWriter_fourcc(*"VP80"),60,(1240,1180))
    with ProcessPoolExecutor(14) as ex:
        F={(v,q):ex.submit(panneau_film,(ident,v,[x[0] for x in T_[q:q+N]])) for q in range(0,len(T_),N) for v in ordre}
        for q in range(0,len(T_),N):
            R=[F.pop((v,q)).result() for v in ordre]
            for i in range(len(R[0])):
                P=[]
                for v,r in zip(ordre,R): z=r[i]; e=E[v,T_[q+i][1]]; z[:34]=(z[:34]*(1-e)+255*e).astype(np.uint8); P.append(z)
                G_=np.vstack([np.hstack(P[:2]),np.hstack(P[2:])]); f.write(G_[:,:,::-1])
                if q+i in (100,): Image.fromarray(G_).save(D/"marche_image.png")
    f.release(); print("FILM",(D/"marche_en_grand.webm").stat().st_size//1024,"Ko")
if __name__=="__main__":
    os.environ.setdefault("PYTHONUTF8","1"); c,i=sys.argv[1:3]
    if c=="pieces": pieces(i)
    elif c=="essai": essai(i,int(sys.argv[3]) if len(sys.argv)>3 else 8,sys.argv[4].split(",") if len(sys.argv)>4 else VUES)
    elif c=="tout": tout(i)
    elif c=="film": film(i)
