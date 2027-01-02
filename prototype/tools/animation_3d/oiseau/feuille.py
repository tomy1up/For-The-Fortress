import sys; from PIL import Image
d=sys.argv[1]; pas=int(sys.argv[2]) if len(sys.argv)>2 else 2
for v in ("se","sw","ne","nw"):
    p=Image.open("%s/walk_%s.png"%(d,v)); K=range(0,48,pas); G=Image.new("RGB",(6*312,((len(K)+5)//6)*252),"white")
    for n,k in enumerate(K): c=p.crop((k*256,26,k*256+256,230)); B=Image.new("RGBA",c.size,(168,190,160,255)); B.alpha_composite(c); G.paste(B.resize((308,246),Image.LANCZOS),((n%6)*312,(n//6)*252))
    G.save("%s/f_%s.png"%(d,v))
