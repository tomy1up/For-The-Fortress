"""Quatre planches de 48 poses en cases de 256 px, épaules au centre de la case dans les quatre vues. python planches_vol.py SORTIE [cle=valeur]"""
import sys,os,json,numpy as np,cv2; from multiprocessing import Pool; from PIL import Image; import vol; from vol import *
C=.153; SUR=4; N=48; vol.ECH=C*SUR; FOOT=[128.,195.]; HAUT=72.0; FOULEE=36.
def case(a):
    v,k,g=a; cv2.setNumThreads(1); im=image(v,k/N,g,ss=1).astype(np.float32); im[:,:,:3]*=im[:,:,3:]/255; t=(np.array(J["vues"][v][2:4])*100+MARGE)*vol.ECH; h=128*SUR; im=cv2.copyMakeBorder(im,h,h,h,h,cv2.BORDER_CONSTANT); x,y=np.round(t).astype(int); z=im[y:y+2*h,x:x+2*h]; z=cv2.resize(z,(256,256),interpolation=cv2.INTER_AREA); z[:,:,:3]=np.where(z[:,:,3:]>0,z[:,:,:3]/np.maximum(z[:,:,3:],1e-3)*255,0); z=z.clip(0,255).round().astype(np.uint8); return z[:,::-1] if v[1]=="w" else z
if __name__=="__main__":
    out=sys.argv[1]; g=reglages(sys.argv[2:]); os.makedirs(out,exist_ok=True); vs=("se","sw","ne","nw")
    with Pool(6) as p: L=p.map(case,[(v,k,g) for v in vs for k in range(N)],chunksize=4)
    B=[]
    for i,v in enumerate(vs):
        q=np.concatenate(L[i*N:i*N+N],1); Image.fromarray(q).save("%s/walk_%s.png"%(out,v)); a=np.array(L[i*N:i*N+N])[:,:,:,3]; bord=max(a[:,0].max(),a[:,-1].max(),a[:,:,0].max(),a[:,:,-1].max()); y,x=np.where(a.max(0)>40); B.append((x.min(),y.min(),x.max()+1,y.max()+1)); d=np.abs(np.diff(np.concatenate([a,a[:1]]).astype(float),axis=0)).mean((1,2)); print(v,"étendue",B[-1],"alpha au bord",bord,"écart entre poses min/moy/max %.2f %.2f %.2f"%(d.min(),d.mean(),d.max()),"raccord %.2f"%d[-1])
    an={"walk"+s:{"file":"walk_%s.png"%f,"frames":N,"frame_size":[256,256],"mode":"distance","stride":FOULEE} for s,f in (("","se"),("_se","se"),("_sw","sw"),("_ne","ne"),("_nw","nw"))}
    json.dump({"version":1,"id":"enemy.neutral.eagle","display_height":HAUT,"foot":FOOT,"facing":"right","directions":"four","body":[38,62,180,112],"animations":an},open(out+"/animation.json","w"),indent=2); print("display_height",HAUT,"foot",FOOT)
