"""Gros plan de l'épaule : peinture puis poses, et épaisseur du trait peint comparée au trait calculé."""
import sys,numpy as np,cv2; import vol; from vol import *; from corps import toile,vers
vol.ECH=1.; v=sys.argv[1]; xs=[float(x) for x in sys.argv[2].split(",")]; b=vers(v,[(560,180),(1130,620)] if v[0]=="n" else [(520,120),(1060,520)]).ravel().astype(int)
def trait(a):   # épaisseur médiane du trait de silhouette, lue sur la transformée de distance
    d=((a[:,:,:3].max(2)<62)&(a[:,:,3]>128)).astype(np.uint8); e=cv2.distanceTransform(d,cv2.DIST_L2,5); o=cv2.distanceTransform((a[:,:,3]>128).astype(np.uint8),cv2.DIST_L2,5); m=(e>=cv2.dilate(e,np.ones((3,3))))&(e>2)&(o<14); return round(float(np.median(2*e[m])),1)
p=toile(v); L=[p]+[image(v,x) for x in xs]; print(v,"trait peinture",trait(p),"poses",[trait(i) for i in L[1:]]); S=[]
for i in L: i=Image.fromarray(i); B=Image.new("RGBA",TOILE,(168,190,160,255)); B.alpha_composite(i); S.append(B.crop(tuple(b)).resize((620,round(620*(b[3]-b[1])/(b[2]-b[0]))),Image.LANCZOS))
G=Image.new("RGB",(3*626,(len(S)+2)//3*(S[0].height+6)),"white"); [G.paste(s,((k%3)*626,(k//3)*(S[0].height+6))) for k,s in enumerate(S)]; G.save("e_%s.png"%v)
