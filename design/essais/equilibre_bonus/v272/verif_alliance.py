"""Contrôle : les mesures Alliance des missions 5, 15… viennent de la v0.270 (`ancien`). 60 études rejouées avec le jeu actuel doivent donner exactement le même résultat."""
import concurrent.futures as cf, json, pathlib, random, sys
s=(pathlib.Path(__file__).parents[1]/"v271/mesure_graines.py").read_text(encoding="utf-8"); out=sys.argv[1]
sys.argv=[sys.argv[0],out,".","12","30"]; s=s.replace("main()\n","pass\n") if 'if __name__ == "__main__":\n    main()' in s else s
exec(compile(s,__file__,"exec"))
a=json.load(open("../v271/mesure_graines.json")); r=random.Random(272)
keys=[k for k in a if k.startswith("ancien,0,normal,premiere") or k.startswith("ancien,0,heroique,avise")]; pick=r.sample(keys,60)
def one(k):
    _,f,mode,p,m,sd=k.split(","); return k,run(("nouveau",int(f),mode,p,int(m),int(sd)))[1]
with cf.ThreadPoolExecutor(12) as pool: res=list(pool.map(one,pick))
bad=[(k,v,a[k]) for k,v in res if v!=a[k]]
print("identiques",len(res)-len(bad),"sur",len(res),bad[:3])
