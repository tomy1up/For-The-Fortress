"""v0.271 : joueur avisé héroïque de la Horde avec les notes de la v0.270 (livrées), comparé par paires de graines à la v0.270 et à la première carte."""
import json, random, statistics as st
a=json.load(open("mesure_graines.json")); b=json.load(open("mesure_avise_notes_v270.json")); r=random.Random(11); M=range(5,200,10); S=range(1,31)
P=lambda d,c,f,m,p,i=0:[100*st.mean((d["%s,%d,%s,%s,%d,%d"%(c,f,m,p,x,s)][0] if i==0 else (d["%s,%d,%s,%s,%d,%d"%(c,f,m,p,x,s)][1]==0)) for x in M) for s in S]
def ci(v):
    q=sorted(st.mean(r.choices(v,k=len(v))) for _ in range(10000)); return "%.1f [%.1f ; %.1f]"%(st.mean(v),q[250],q[9750])
D=lambda x,y:[i-j for i,j in zip(x,y)]
n=P(b,"nouveau",1,"heroique","avise"); o=P(a,"ancien",1,"heroique","avise"); f1=P(a,"nouveau",1,"heroique","premiere"); f0=P(a,"ancien",1,"heroique","premiere"); al=P(a,"ancien",0,"heroique","avise")
print("marge avisee, nouveau, notes v0.270 :",ci(n)); print("nouveau - ancien :",ci(D(n,o))); print("ecart avise - premiere, nouveau :",ci(D(n,f1)),"| ancien :",ci(D(o,f0)),"| variation :",ci(D(D(n,f1),D(o,f0))))
print("Horde - Alliance, avise, nouveau :",ci(D(n,al))); print("parties perdues par les 30, avise nouveau :",ci(P(b,"nouveau",1,"heroique","avise",1)))
# missions dans 40-70 % (moyenne des 30 graines)
for lab,d,c,p in (("ancien avise",a,"ancien","avise"),("nouveau avise",b,"nouveau","avise"),):
    v=[st.mean(d["%s,1,heroique,%s,%d,%d"%(c,p,m,s)][0] for s in S) for m in M]; print(lab,"missions dans 40-70 %% : %d/20, min %.0f, max %.0f"%(sum(.4<=x<=.7 for x in v),100*min(v),100*max(v)))
for lab,c,f in (("Horde ancien",'ancien',1),("Horde nouveau",'nouveau',1),("Alliance",'ancien',0)):
    v=[st.mean(a["%s,%d,normal,premiere,%d,%d"%(c,f,m,s)][0] for s in S) for m in M]; print("Normal",lab,"missions dans 40-70 %% : %d/20, au-dessus %d, min %.0f, max %.0f"%(sum(.4<=x<=.7 for x in v),sum(x>.7 for x in v),100*min(v),100*max(v)))
