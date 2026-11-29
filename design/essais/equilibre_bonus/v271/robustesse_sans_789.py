import json, random, statistics as st
d=json.load(open("C:/Projet/For the Fortress!/design/essais/equilibre_bonus/v271/mesure_graines.json"))
allseeds=sorted({int(k.split(",")[5]) for k in d}); M=range(5,200,10); r=random.Random(1)
def ps(c,f,m,p,seeds): return [100*st.mean(d["%s,%d,%s,%s,%d,%d"%(c,f,m,p,x,s)][0] for x in M) for s in seeds]
def ci(v):
    b=sorted(st.mean(r.choices(v,k=len(v))) for _ in range(10000)); return "%.1f [%.1f ; %.1f]"%(st.mean(v),b[250],b[9750])
for lab,seeds in (("toutes",allseeds),("sans 7-8-9 (reglage des cartes)",[s for s in allseeds if s not in (7,8,9)])):
    sub=lambda a,b:[x-y for x,y in zip(a,b)]
    H=lambda c,p,m="heroique": ps(c,1,m,p,seeds)
    A=lambda p,m="heroique": ps("ancien",0,m,p,seeds)
    print(lab,len(seeds))
    print(" normal premiere nouveau-ancien",ci(sub(H("nouveau","premiere","normal"),H("ancien","premiere","normal"))))
    print(" heroique premiere nouveau-ancien",ci(sub(H("nouveau","premiere"),H("ancien","premiere"))))
    print(" heroique avise nouveau-ancien",ci(sub(H("nouveau","avise"),H("ancien","avise"))))
    g0=sub(H("ancien","avise"),H("ancien","premiere")); g1=sub(H("nouveau","avise"),H("nouveau","premiere")); ga=sub(A("avise"),A("premiere"))
    print(" ecart avise-premiere Horde : nouveau-ancien",ci(sub(g1,g0)))
    print(" ecart avise-premiere Horde - Alliance, ancien",ci(sub(g0,ga)))
    print(" Horde-Alliance premiere normal, nouveau",ci(sub(H("nouveau","premiere","normal"),A("premiere","normal"))))
