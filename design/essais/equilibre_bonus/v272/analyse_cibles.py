"""Synthèse des cibles : moyenne par mission sur 30 graines ; erreur type = écart-type entre graines / racine(30). Une mission n'est dite « hors cible » que si son intervalle à 95 % sort de 40-70 %."""
import json, math, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
a=json.load(open("../v271/mesure_graines.json")); b=json.load(open("../v271/mesure_avise_notes_v270.json")); c=json.load(open("cibles_graines.json")) if len(sys.argv)<2 else {}
r=random.Random(5); S=range(1,31)
def get(f,mode,p,m):
    if m%10==5:
        d=a; cond="ancien" if f==0 else "nouveau"
        if f==1 and mode=="heroique": d=b
    else: d=c; cond="nouveau"
    v=[d.get("%s,%d,%s,%s,%d,%d"%(cond,f,mode,p,m,s)) for s in S]
    return None if None in v else [100*x[0] for x in v]
def wins(f,mode,p,m):
    if m%10==5:
        d=a; cond="ancien" if f==0 else "nouveau"
        if f==1 and mode=="heroique": d=b
    else: d=c; cond="nouveau"
    return [d["%s,%d,%s,%s,%d,%d"%(cond,f,mode,p,m,s)][1] for s in S]
for f,mode,p,lab in ((0,"normal","premiere","Alliance, Normal, première carte"),(1,"normal","premiere","Horde, Normal, première carte"),(0,"heroique","avise","Alliance, Héroïque, avisé"),(1,"heroique","avise","Horde, Héroïque, avisé")):
    R={m:get(f,mode,p,m) for m in range(5,200) if m%10 in (5,8)}; R={m:v for m,v in R.items() if v}
    mean={m:st.mean(v) for m,v in R.items()}; se={m:st.stdev(v)/math.sqrt(30) for m,v in R.items()}
    seed=[st.mean(v[i] for v in R.values()) for i in range(30)]; bt=sorted(st.mean(r.choices(seed,k=30)) for _ in range(10000))
    up=[m for m in R if mean[m]-1.96*se[m]>70]; lo=[m for m in R if mean[m]+1.96*se[m]<40]
    print("%s : %d missions, moyenne %.1f [%.1f ; %.1f], écart-type entre graines %.1f, erreur type par mission %.1f"%(lab,len(R),st.mean(mean.values()),bt[250],bt[9750],st.pstdev(seed),st.mean(se.values())))
    print("   moyenne dans 40-70 : %d ; au-dessus de 70 : %d ; sous 40 : %d ; hors cible de façon nette : %d au-dessus %s, %d en dessous %s"%(sum(40<=x<=70 for x in mean.values()),sum(x>70 for x in mean.values()),sum(x<40 for x in mean.values()),len(up),up,len(lo),lo))
    print("   par chapitre : "+" ".join("%d:%.0f"%(k,st.mean(mean[m] for m in mean if (m-1)//10+1==k)) for k in range(1,21) if any((m-1)//10+1==k for m in mean)))
    W={m:wins(f,mode,p,m) for m in R}; zero=sum(w==0 for v in W.values() for w in v); tot=sum(len(v) for v in W.values())
    print("   parties (mission x graine) qu'aucune des 24 compositions ne gagne : %d sur %d (%.1f %%) ; missions touchées : %s"%(zero,tot,100*zero/tot,{m:sum(w==0 for w in v) for m,v in W.items() if sum(w==0 for w in v)>=3}))
    chap={k:st.mean(mean[m] for m in mean if (m-1)//10+1==k) for k in range(1,21) if any((m-1)//10+1==k for m in mean)}
    print("   chapitres hors 40-70 (moyenne) : "+str({k:round(x) for k,x in chap.items() if not 40<=x<=70}))
    print("   graines 7-8-9 (cible MAJ-79) : %.1f ; graines 4 à 9 : %.1f"%(st.mean(seed[6:9]),st.mean(seed[3:9])))
