"""Vol de l'Aigle : deux ailes en plumes, corps et tête peints par Codex. python vol.py poses SORTIE VUE[,VUE] [cle=valeur...]"""
import os, sys, json, numpy as np, cv2
from PIL import Image
from aile import *; from corps import MARGE,TOILE
J=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"aile3d.json"))); D=np.radians; TAU=2*np.pi; ECH=.5; T2=lambda:(round(TOILE[0]*ECH),round(TOILE[1]*ECH))
R=dict(haut=29,bas=-31,main=-6,main_amp=17,souple=.07,replie=.14,vrille=5,vrille_amp=10,porte=20,tete=.45,queue=3.5,asym=.06)
def phase(x,a): return x-a*np.sin(TAU*x)/TAU*2   # la descente est un peu plus vive que la remontée
def pose(v,x,lointain,g=R):
    cab,ouv,tx,ty,rou=J["vues"][v]; c,s=np.cos(TAU*x),np.sin(TAU*x); m=(g["haut"]+g["bas"])/2; a=(g["haut"]-g["bas"])/2
    ro=rou*g.get("roulis",.6)   # léger roulis de la peinture
    return dict(bat=D(m+a*c)+(-ro if lointain else ro),main=D(g["main"]+g["main_amp"]*np.sin(TAU*(x-.02))),souple=g["souple"]*np.sin(TAU*(x-.06)),replie=g["replie"]*(.5-.5*np.sin(TAU*(x-.03))),vrille=D(g["vrille"]+g["vrille_amp"]*s),cabre=cab)
_C={}
def charge(v):
    if v not in _C: _C[v]=[pre(np.array(Image.open("%s_%s.png"%(k,v)))) for k in ("corps","tete")]; _C[v]=[cv2.resize(k,T2(),interpolation=cv2.INTER_AREA) if ECH!=1 else k for k in _C[v]]
    return _C[v]
def pre(a): a=a.astype(np.float32).copy(); a[:,:,:3]*=a[:,:,3:]/255; return a
def sur(b,h): return h+b*(1-h[:,:,3:]/255)
AN=json.load(open("ancre.json"))
def queue(im,v,ang):   # la queue pivote autour du croupion, par une déformation douce
    from corps import vers
    c=vers(v,[(700,500)] if v[0]=="s" else [(560,470)])[0]*ECH; yy,xx=np.mgrid[0:im.shape[0],0:im.shape[1]].astype(np.float32); d=np.array([-.86,.5]) if v[0]=="s" else np.array([-.72,.69]); t=(xx-c[0])*d[0]+(yy-c[1])*d[1]; w=np.clip(t/170/ECH,0,1); w=w*w*(3-2*w)*ang
    co,si=np.cos(w),np.sin(w); X,Y=xx-c[0],yy-c[1]; return cv2.remap(im,(c[0]+X*co+Y*si).astype(np.float32),(c[1]-X*si+Y*co).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT)
def decale(im,dx,dy): return cv2.warpAffine(im,np.float32([[1,0,dx],[0,1,dy]]),(im.shape[1],im.shape[0]),flags=cv2.INTER_LINEAR)
def image(v,x,g=R,ss=2):
    x=phase(x%1,g["asym"]); w="se" if v[0]=="s" else "ne"; cab,ouv,tx,ty,rou=J["vues"][v]; t=(np.array([tx,ty])*100+MARGE)*ECH; y=ECH*g["porte"]*np.cos(TAU*(x-.06)); A=Aile(J["demi"]); corps,tete=charge(v)
    L=[]
    for lo in (True,False):
        po=pose(v,x,lo,g); po["trait"]=10.2
        if not lo: po["ancre"]=np.array(AN[v]["ancre"])*ECH+[0,y]
        L.append(pre(fin(dessine(T2(),A.formes(w,t+[0,y],lo,po,ECH),TEINTES["loin" if lo and w=="se" else "pres"],trait=10.2*ECH,ss=ss,fond=AN[v]["fond"]),T2())))
    corps=decale(queue(corps,v,D(g["queue"])*np.sin(TAU*(x-.15))),0,y); tete=decale(tete,0,y*(1-g["tete"])); im=sur(L[0],corps); im=sur(sur(im,L[1]),tete) if w=="se" else sur(sur(im,tete),L[1])
    a=im[:,:,3:]; im[:,:,:3]=np.where(a>0,im[:,:,:3]/np.maximum(a,1)*255,0); return im.clip(0,255).round().astype(np.uint8)
def reglages(a): g=dict(R); g.update({k:float(x) for k,x in (q.split("=") for q in a if "=" in q)}); return g
if __name__=="__main__":
    _,out,vs=sys.argv[1:4]; g=reglages(sys.argv[4:]); n=8; L=[]
    for v in vs.split(","):
        for k in range(n):
            i=Image.fromarray(image(v,k/n,g)); i=i.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if v[1]=="w" else i; B=Image.new("RGBA",i.size,(168,190,160,255)); B.alpha_composite(i); L.append(B.resize((470,410),Image.LANCZOS))
    G=Image.new("RGB",(4*476,(len(L)+3)//4*416),"white"); [G.paste(i,((k%4)*476,(k//4)*416)) for k,i in enumerate(L)]; G.save(out); print(out,G.size)
