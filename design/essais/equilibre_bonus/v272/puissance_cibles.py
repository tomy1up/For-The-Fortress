"""Ce que 3, 6 ou 30 graines permettent de voir, et dispersion vraie des missions. Usage : python puissance_cibles.py [partiel]"""
import json, math, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
src=open("analyse_cibles.py",encoding="utf-8").read(); exec(src[:src.index("for f,mode,p,lab in")])
L=((0,"normal","premiere","Alliance, Normal"),(1,"normal","premiere","Horde, Normal"),(0,"heroique","avise","Alliance, Héroïque"),(1,"heroique","avise","Horde, Héroïque"))
for f,mode,p,lab in L:
    R={m:get(f,mode,p,m) for m in range(5,200) if m%10 in (5,8)}; R={m:v for m,v in R.items() if v}
    mean={m:st.mean(v) for m,v in R.items()}; se=st.mean(st.stdev(v)/math.sqrt(30) for v in R.values())
    # L'erreur de la moyenne est en partie commune à toutes les missions (même graine = mêmes offres) : le bruit propre à une mission se mesure sur l'écart à la moyenne de la graine.
    seed=[st.mean(v[i] for v in R.values()) for i in range(30)]
    own=st.mean(st.stdev([v[i]-seed[i] for i in range(30)])/math.sqrt(30) for v in R.values())
    spread=st.pvariance(mean.values()); true=math.sqrt(max(0,spread-own**2))
    print("%-20s dispersion observée entre missions %.1f, bruit propre à une mission %.1f, dispersion vraie estimée %.1f ; erreur type par mission avec 30 graines %.1f, 6 graines %.1f, 3 graines %.1f"%(lab,math.sqrt(spread),own,true,se,se*math.sqrt(5),se*math.sqrt(10)))
    g=st.mean(mean.values()); k=true**2/(true**2+own**2) if true else 0
    shr={m:g+k*(x-g) for m,x in mean.items()}
    print("   après correction du bruit (rétrécissement %.2f) : %d missions sur %d hors de 40-70 : au-dessus %s ; au-dessous %s"%(k,sum(not 40<=x<=70 for x in shr.values()),len(shr),{m:round(x) for m,x in shr.items() if x>70},{m:round(x) for m,x in shr.items() if x<40}))
