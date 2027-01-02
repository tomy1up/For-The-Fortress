"""Aile d'oiseau en trois rangs de plumes, chaque plume étant une lame dans l'espace. Repère : avant, droite, haut, depuis l'épaule droite ; l'aile gauche est symétrique."""
import numpy as np, cv2
ca,sa=np.cos(np.radians(35)),np.sin(np.radians(35)); se,ce=np.sin(np.radians(19.7)),np.cos(np.radians(19.7))
CAM={"se":np.array([[ca,sa*se],[-sa,ca*se],[0,-ce]]),"ne":np.array([[ca,-sa*se],[sa,ca*se],[0,-ce]])}   # les vues de l'ouest sont dessinées retournées
PLAN=(-.079,-.193,33.6)   # avant = a*droite + b*haut + c : l'aile n'est pas tout à fait de face
POIGNET=np.array([300.,92.])
# relevés sur les peintures sud-est et nord-est : base, bout (droite, haut), largeur, creux, part de la main
VOL=[((440,46),(917,143),70,13,1.),((430,10),(942,46),74,11,1.),((360,-26),(858,-46),76,9,.95),((240,-58),(683,-120),78,7,.72),((120,-70),(447,-155),76,5,.38),((60,-52),(254,-157),78,3,.14),((26,-34),(100,-146),80,2,0.)]
COUV=[((220,24),(516,30),62,7,.62),((130,-14),(404,-18),62,6,.34),((62,-34),(268,-62),60,4,.14),((30,-26),(140,-88),62,3,.03)]
BORD_HAUT=[(-36,-18),(-24,14),(12,42),(62,66),(122,90),(192,105),(280,110),(360,106),(450,103),(552,98)]
LOBES=[[(552,98),(526,72),(462,53),(390,47),(300,46)],[(300,46),(278,24),(228,8),(150,2)],[(150,2),(122,-22),(74,-40),(10,-44),(-22,-34),(-36,-18)]]   # bord clair : lobes arrondis, angles rentrants nets
def courbe(P,n=10):
    P=[np.array(q,float) for q in P]; P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]]; o=[]
    for a,b,c,d in zip(P,P[1:],P[2:],P[3:]):
        for u in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(-a+c)*u+(2*a-5*b+4*c-d)*u*u+(-a+3*b-3*c+d)*u**3))
    return np.array(o+[P[-2]])
def plume(base,bout,larg,courb,n=40):   # contour : bord avant presque droit, bord arrière bombé, bout arrondi
    A,B=np.array(base,float),np.array(bout,float); d=B-A; L=np.hypot(*d); t=d/L; q=np.array([t[1],-t[0]])   # q : côté arrière de l'aile
    s=np.sin(np.linspace(0,np.pi/2,n)); axe=A+np.outer(s,d)+np.outer(4*s*(1-s)*courb,q); rb=larg*.5/L*1.5
    av=larg*.36*(.8+.2*s)*np.sqrt(np.clip(1-np.clip((s-1+rb*.75)/(rb*.75),0,1)**2,0,1)); ar=larg*.64*(.72+.28*np.sin(np.pi*np.minimum(s/.6,1)/2))*np.sqrt(np.clip(1-np.clip((s-.5)/.5,0,1)**2.6,0,1)); return axe,av,ar,q,s
def rot(P,a,c): x,y=P[...,0]-c[0],P[...,1]-c[1]; C,S=np.cos(a),np.sin(a); return np.stack([x*C-y*S+c[0],x*S+y*C+c[1]],-1)
SUITE=150.
class Aile:
    """bat : angle de l'épaule ; main : angle du poignet ; souple : flexion du bout des plumes ; replie : rapproche les plumes ; vrille : incline la corde vers l'arrière."""
    def __init__(s,demi=70): s.demi=demi
    def espace(s,P,part,pose,lointain):
        P=rot(P,pose["main"]*part,POIGNET); r,u=P[...,0],P[...,1]; av=np.interp(r,[0,120,300,900],[20,88,108,130]); ch=u-av; v=pose["vrille"]; f=PLAN[0]*r+PLAN[1]*u+PLAN[2]+ch*np.sin(v); u=av+ch*np.cos(v)
        Q=rot(np.stack([r,u],-1),pose["bat"],(0,0)); r,u=Q[...,0]+s.demi,Q[...,1]; c,k=np.cos(pose["cabre"]),np.sin(pose["cabre"]); f,u=f*c-u*k,f*k+u*c; return np.stack([f,-r if lointain else r,u],-1)
    def formes(s,vue,t,lointain,pose,ech=1.):
        """liste de (rang, contour écran, contour élargi au trait, base, bout)"""
        C=CAM[vue]; o=[]; souple,rep=pose["souple"],pose["replie"]; trait=pose.get("trait",13.)
        an=pose.get("ancre"); E2=np.array([[46.,58.],[10.,-44.]]); k=lambda P:np.exp(-np.sum((np.asarray(P,float)[...,None,:]-E2)**2,-1)/SUITE**2)   # la base de l'aile suit ses deux attaches, cou et dos, de moins en moins en s'éloignant
        if an is None: dep=np.zeros((2,2))
        elif vue=="ne": dep=np.linalg.solve(k(E2),np.array(an)-(s.espace(E2,0.,pose,lointain)@C*ech+t))
        else: dep=np.stack([np.zeros(2),an[1]-(s.espace(E2[1:],0.,pose,lointain)@C*ech+t)[0]])   # au sud l'aile cache le cou : une seule attache, dans le dos
        def ec(P,part): P=np.asarray(P,float); return s.espace(P,part,pose,lointain)@C*ech+t+k(P)@dep
        for rang,L in (("vol",VOL),("couv",COUV)):
            for i,(a,b,l,c,p) in reversed(list(enumerate(L))):
                a,b=np.array(a,float),np.array(b,float); b=rot(b,-rep*p,a); axe,av,ar,q,u=plume(a,b,l,c); fl=souple*(.35+.65*p)*(u**2)*np.hypot(*(b-a)); axe=axe-fl[:,None]*q
                W=trait*np.interp(u,[0,.35,.8,1],[.25,.45,1,1]); K=np.concatenate([axe-av[:,None]*q,(axe+ar[:,None]*q)[::-1]]); g=np.gradient(K,axis=0); g=g/np.maximum(np.hypot(*g.T),1e-6)[:,None]; nn=np.stack([-g[:,1],g[:,0]],1); nn*=np.sign(np.sum(nn*(K-axe.mean(0)),1).sum()); N=[K,K+nn*np.concatenate([W,W[::-1]])[:,None]]   # contour : normale à la plume, bout arrondi
                o.append((rang,i,ec(N[0],p),ec(N[1],p),ec(axe[[0,-1]],p)))
        def bord(M):
            M=np.array(M,float); pm=np.interp(M[:,0],[200,440],[0,1]); pm=pm*pm*(3-2*pm); return ec(rot(M,-rep*pm,np.array([330.,60.])),pm)
        if an is None: G=np.concatenate([courbe(bord(BORD_HAUT))]+[courbe(bord(l),8) for l in LOBES]); o.append(("bord",0,G,None,None)); return o
        H=np.vstack([an[0],bord(BORD_HAUT[4 if vue=="ne" else 3:])]); B=np.vstack([bord(LOBES[2][:3]),an[1]]); G=np.concatenate([courbe(H)]+[courbe(bord(l),8) for l in LOBES[:2]]+[courbe(B,12)]); o.append(("bord",0,G,None,np.vstack([an,np.mean(an,0)+((0,99) if vue=="ne" else (-50,-85))]))); return o   # racine effilée jusqu'au cou, ouverte sur le dos
TEINTES={"pres":{"vol":(109,54,33),"vol2":(86,41,26),"couv":(80,38,24),"bord":(134,69,35)},"loin":{"vol":(91,44,28),"vol2":(76,36,24),"couv":(74,36,24),"bord":(94,46,29)}}; NOIR=(28,12,5)
def ligne(im,q,ep,ss,ouvert):   # trait du bord clair : fermé, ou ouvert et effilé aux deux bouts
    if not ouvert: cv2.polylines(im,[np.round(q*ss*16).astype(np.int32)],True,(*NOIR,255),round(ep*ss),cv2.LINE_8,4); return
    d=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(q,axis=0).T))]); r=np.minimum(d,d[-1]-d); L=7*ep; k=np.where(r>=L*.9)[0]; cv2.polylines(im,[np.round(q[k[0]:k[-1]+1]*ss*16).astype(np.int32)],False,(*NOIR,255),round(ep*ss),cv2.LINE_8,4)
    g=np.gradient(q,axis=0); g/=np.maximum(np.hypot(*g.T),1e-6)[:,None]; n=np.stack([-g[:,1],g[:,0]],1)*(ep/2*np.interp(r,[0,L],[.2,1]))[:,None]
    for z in (slice(0,k[0]+2),slice(k[-1]-1,None)): cv2.fillPoly(im,[np.round(np.concatenate([q[z]-n[z],(q[z]+n[z])[::-1]])*ss*16).astype(np.int32)],(*NOIR,255),cv2.LINE_8,4)
def dessine(T,formes,teintes,trait=10.2,ss=2,fond=None):
    """Aile en aplats cernés : d'abord la silhouette élargie, puis les plumes du fond vers le dessus."""
    W,H=T; im=np.zeros((H*ss,W*ss,4),np.uint8); im[:]=(*NOIR,0); P=lambda q:[np.round(q*ss*16).astype(np.int32)]; f=lambda q,c:cv2.fillPoly(im,P(q),(*c,255),cv2.LINE_8,4)
    for r,i,q,g,an in formes:
        f(q if g is None else g,NOIR)
        if g is None: ligne(im,q,2*trait,ss,an is not None)
        else: cv2.polylines(im,P(q),True,(*NOIR,255),round(2*trait*ss),cv2.LINE_8,4)
    for rang in ("vol","couv","bord"):
        for r,i,q,g,bb in formes:
            if r!=rang: continue
            if g is not None: f(g,NOIR)
            else: ligne(im,q,1.5*trait,ss,bb is not None)
            f(q,teintes["vol2" if r=="vol" and i>=5 and "vol2" in teintes else r])
            if r=="bord" and bb is not None and fond is not None:   # la racine prend peu à peu la couleur du dos
                m=np.zeros(im.shape[:2],np.uint8); cv2.fillPoly(m,P(q),1,cv2.LINE_8,4); x0,y0,w,h=cv2.boundingRect(np.round(q*ss).astype(np.int32)); x0,y0=max(x0,0),max(y0,0); z=im[y0:y0+h,x0:x0+w]; yy,xx=np.mgrid[y0:y0+z.shape[0],x0:x0+z.shape[1]]; A,B=np.array(bb[:2])*ss; d=B-A; n=np.array([d[1],-d[0]])/np.hypot(*d); e=np.abs((xx-A[0])*n[0]+(yy-A[1])*n[1])/(13*trait*ss); e=np.clip(e,0,1); e=(e*e*(3-2*e))[...,None]; c=np.array(fond)*(1-e)+np.array(teintes["bord"])*e; z[:,:,:3]=np.where(m[y0:y0+h,x0:x0+w][...,None]>0,c,z[:,:,:3])
    for r,i,q,g,bb in formes:   # rien ne dépasse de la racine du côté du dos
        if r=="bord" and bb is not None:
            A,B,W0=np.array(bb)*ss; d=B-A; L=np.hypot(*d); d=d/L; n=np.array([d[1],-d[0]]); n=n*np.sign((W0-A)@n); e=60*trait/10*ss; c=np.array([A-d*.15*L,B+d*.02*L,B+d*.02*L-n*e,A-d*.15*L-n*e]); cv2.fillPoly(im,[np.round(c*16).astype(np.int32)],(*NOIR,0),cv2.LINE_8,4)
    return im
def fin(im,T):   # réduction en couleurs prémultipliées : pas de liseré sombre au bord ouvert
    im=im.astype(np.float32); im[:,:,:3]*=im[:,:,3:]/255; im=cv2.resize(im,T,interpolation=cv2.INTER_AREA); im[:,:,:3]/=np.maximum(im[:,:,3:]/255,1e-4); return im
