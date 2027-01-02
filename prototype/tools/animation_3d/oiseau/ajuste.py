"""Une seule aile 3D (avant, droite, haut), symétrique, vue dans les quatre peintures. Gauss-Newton ; par vue : position, cabré du corps, ouverture de l'aile."""
import numpy as np, json
from reperes_ailes import points
ca,sa=np.cos(np.radians(35)),np.sin(np.radians(35)); se,ce=np.sin(np.radians(19.7)),np.cos(np.radians(19.7))
CAM={"e":np.array([[ca,sa*se],[-sa,ca*se],[0,-ce]]),"n":np.array([[ca,-sa*se],[sa,ca*se],[0,-ce]])}   # lignes : avant, droite, haut ; colonnes : x, y écran (vue de l'est)
R=points(); N=sorted({k for v in R.values() for a in v.values() for k in a}-{"S"}); V=["se","sw","ne","nw"]
def proj(X,v,aile,cab,ouv,t,w):   # X : points de l'aile droite, depuis l'épaule
    f,r,u=X[:,0],X[:,1],X[:,2]; c,s=np.cos(ouv),np.sin(ouv); r,u=r*c-u*s,r*s+u*c; r=r+w; r=r if aile=="pres" else -r
    c,s=np.cos(cab),np.sin(cab); f,u=f*c-u*s,f*s+u*c; return np.stack([f,r,u],1)@CAM["e" if v[0]=="s" else "n"]+t
def lire(p):
    X=p[:3*len(N)].reshape(-1,3); q=p[3*len(N):]; return X,q[0],{v:q[1+5*i:6+5*i] for i,v in enumerate(V)}
def res(p,detail=False):
    X,w,Q=lire(p); r=[]; D=[]
    for v in V:
        cab,ouv,tx,ty,rou=Q[v]
        for a,P in R[v].items():
            n=[k for k in P]; Y=proj(np.array([X[N.index(k)] if k!="S" else np.zeros(3) for k in n]),v,a,cab,ouv+(rou if a=='pres' else -rou),np.array([tx,ty])*100,w*100); e=Y-np.array([P[k] for k in n]); r.append(e.ravel()/100); D+=[(v,a,k,*d) for k,d in zip(n,e)]
    if detail: return D
    # aile presque plate : la hauteur suit une surface lisse ; cabré et ouverture voisins d'une vue à l'autre
    A=np.stack([X[:,0],X[:,1],X[:,1]**2/400,np.ones(len(X))],1); z=X[:,2]-A@np.linalg.lstsq(A,X[:,2],rcond=None)[0]; r.append(z/100*.6)
    C=np.array([Q[v][0] for v in V]); U=np.array([Q[v][1] for v in V]); r.append((C-C.mean())*1.2); r.append((U-U.mean())*.8); r.append([U.mean()*3]); r.append((C-.5)*.8); r.append(np.array([Q[v][4] for v in V])*.4); r.append([(w-.5)*1.]); return np.concatenate([np.ravel(x) for x in r])
X0={"W":(60,190,60),"M":(20,330,90)}
for i in range(1,8): X0["P%d"%i]=(-20-38*i,560-62*i,110-12*i)
for i in range(1,6): X0["C%d"%i]=(-20-25*i,360-60*i,80-10*i)
p=np.concatenate([np.array([X0[k] for k in N],float).ravel(),[.3]]+[np.array([.5,0,(R[v]["pres"]["S"][0])/100,(R[v]["pres"]["S"][1])/100,0.]) for v in V])
ech=np.concatenate([np.full(3*len(N),10.),np.ones(len(p)-3*len(N))*.05]); lam=1e-2
for it in range(80):
    r=res(p); J=np.stack([(res(p+np.eye(len(p))[i]*ech[i]*1e-3)-r)/(ech[i]*1e-3) for i in range(len(p))],1)*ech
    d=np.linalg.solve(J.T@J+lam*np.eye(len(p)),-J.T@r)*ech; n=res(p+d)
    if n@n<r@r: p=p+d; lam=max(lam/3,1e-7); 
    else: lam*=4
X,w,Q=lire(p); D=res(p,True); e=np.array([[a,b] for *_,a,b in D]); print("écart moyen %.1f px, médian %.1f, pire %.1f"%(np.hypot(*e.T).mean(),np.median(np.hypot(*e.T)),np.hypot(*e.T).max()))
for v in V: print(v,"cabré %.1f° ouverture %.1f° roulis %.1f°"%tuple(np.degrees(Q[v][[0,1,4]])),"épaules",(Q[v][2:]*100).round(),"pires",[(a,k,round(x),round(y)) for vv,a,k,x,y in sorted(D,key=lambda d:-np.hypot(d[3],d[4])) if vv==v][:4])
print("demi-largeur du corps %.0f"%(w*100)); [print(k,x.round().tolist()) for k,x in zip(N,X)]
json.dump({"points":{k:x.tolist() for k,x in zip(N,X)},"demi":w*100,"vues":{v:Q[v].tolist() for v in V}},open("aile3d.json","w"),indent=1)
