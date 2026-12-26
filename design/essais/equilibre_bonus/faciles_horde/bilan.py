"""Bilan des seize missions : avant (v0.344) et après, Normal et Héroïque. `python bilan.py`. Meilleure armée [intervalle à 95 %], chaman / Fureur / Démolition, partie témoin."""
import collections, pathlib, statistics as st
H = pathlib.Path(__file__).resolve().parent
KEEP = {8: "100r4x2", 9: "100r4x2", 10: "100r4x2", 16: "c106r2x14r4x3", 19: "c102r2x14@3.4.5.6.7", 30: "100r4x2", 36: "100r4x1", 37: "c118r4x2", 62: "100r2x8", 72: "100r2x8", 85: "100r4x2", 91: "c100r2x10r4x2", 92: "100r2x16", 151: "100r2x7", 155: "100r2x8", 192: "100r2x5"}
def read(*names):
    d = collections.defaultdict(lambda: collections.defaultdict(dict))
    for p in names:
        for l in p.read_text().splitlines():
            m, s, c, k, v = l.split()
            if c != "ref" and c[-1] == "3": d[int(m), k][int(s)][c] = float(v)
    return d
wit = {(int(l.split()[0]), l.split()[3]): float(l.split()[4]) for n in ("temoin.txt", "controle.txt") for l in (H / n).read_text().splitlines()}
old = H.parent / "v344"
def line(e):
    e = {s: x for s, x in e.items() if len(x) == 9}
    B = [max(x.values()) for x in e.values()]; h = 1.96 * st.stdev(B) / len(B) ** .5; T = [st.mean(max(v for c, v in x.items() if c[0] == t) for x in e.values()) for t in "102"]
    return st.mean(B), h, T, len(B)
if __name__ == "__main__":
  for name, before, after in (("Normal", read(old / "normal.txt"), read(H / "final.txt")), ("Héroïque", read(old / "heroique.txt"), read(H / "catalogue_h.txt"))):
      print(f"\n{name}\nmission : avant -> après [intervalle] (tirages avant/après)  chaman/Fureur/Démolition avant -> après"); tot = []
      for m, k in KEEP.items():
          # la 62 et la 37, 92 héroïques avaient été relevées en v0.344
          kb = {"Normal": {62: "c118"}, "Héroïque": {37: "c119h147", 92: "c103h126"}}[name].get(m, "100")
          a = line(before[m, kb]); b = line(after[m, k if name == "Normal" else "100"]); tot.append((a, b))
          t = lambda x: "/".join(f"{v:.0f}" for v in x)
          w = f"  témoin {wit[m, '100']:.0f} -> {wit[m, k]:.0f} PV" if name == "Normal" else ""
          print(f"{m:4d} : {a[0]:3.0f} -> {b[0]:3.0f} [{b[0]-b[1]:.0f} ; {b[0]+b[1]:.0f}] ({a[3]}/{b[3]})  {t(a[2])} -> {t(b[2])}{w}")
      mean = lambda i, f: st.mean(f(x[i]) for x in tot)
      print("moyenne : %.0f -> %.0f ; arbres %s -> %s" % (mean(0, lambda x: x[0]), mean(1, lambda x: x[0]), "/".join("%.0f" % mean(0, lambda x: x[2][j]) for j in range(3)), "/".join("%.0f" % mean(1, lambda x: x[2][j]) for j in range(3))))
