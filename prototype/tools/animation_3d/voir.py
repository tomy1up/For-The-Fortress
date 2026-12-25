"""Planche d'essai : python voir.py UNITE SORTIE IMAGES VUES FICHIER"""
import sys
import numpy as np
from PIL import Image
import commun as c
from geste import depart
u,s,n,vs,o=sys.argv[1:6]
n=n.split(",");vs=vs.split(",");T=330
W=Image.new("RGB",(T*len(n),T*len(vs)),c.FOND)
for r,v in enumerate(vs):
    for k,i in enumerate(n):
        im=Image.open(c.dossier(u,s,v)/f"image_{int(i):02d}.png").convert("RGBA")
        if v in c.BASE: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        im=im.resize((T,T),Image.LANCZOS);W.paste(im,(k*T,r*T),im)
W.save(o)
