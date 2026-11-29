"""v0.271 : synthèse de `reference_graines.json` (armée de référence de la Horde, Normal, 200 missions, 30 graines). L'observation est la graine ; différences appariées, IC 95 % par rééchantillonnage des graines."""
import json, random, statistics as st, sys
sys.stdout.reconfigure(encoding="utf-8")
d=json.load(open(sys.argv[1])); r=random.Random(3); S=range(1,31); M=range(1,201)
def ps(c,win): return [100*st.mean((1 if d["%s,%d,%d"%(c,s,m)]>0 else 0) if win else d["%s,%d,%d"%(c,s,m)] for m in M) for s in S]
def ci(v):
    b=sorted(st.mean(r.choices(v,k=len(v))) for _ in range(10000)); return "%.1f [%.1f ; %.1f]"%(st.mean(v),b[250],b[9750])
for win,lab in ((True,"missions gagnées (%)"),(False,"marge (%)")):
    print("==",lab); X={c:ps(c,win) for c in ("ancien","regles_seules","nouveau")}
    for c in X: print("  %-14s %s   graine 7 : %.1f"%(c,ci(X[c]),X[c][6]))
    for a,b in (("regles_seules","ancien"),("nouveau","regles_seules"),("nouveau","ancien")):
        v=[x-y for x,y in zip(X[a],X[b])]; print("  %s - %s : %s ; graines en hausse %d, en baisse %d, egales %d"%(a,b,ci(v),sum(x>0.01 for x in v),sum(x<-0.01 for x in v),sum(abs(x)<=0.01 for x in v)))
for c in ("ancien","regles_seules","nouveau"): print(c,"graine 7, missions perdues :",[m for m in M if d["%s,7,%d"%(c,m)]==0])
