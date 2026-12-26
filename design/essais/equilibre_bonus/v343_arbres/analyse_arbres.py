"""Force des trois arbres de la Horde, d'après `campagne.txt` et `cause.txt`. Force = PV ennemis les plus élevés battus (en % des PV actuels de la mission), meilleure des trois armées de l'arbre à chaque tirage.
Moyennes géométriques ; intervalles à 95 % par rééchantillonnage des tirages (unité d'observation). Usage : python analyse_arbres.py [campagne|controle|cause]"""
import collections, math, pathlib, random, statistics as st, sys
H = pathlib.Path(__file__).resolve().parent; step = sys.argv[1] if len(sys.argv) > 1 else "campagne"; r = random.Random(5)
N = ("Fureur", "Maléfices", "Démolition"); d = collections.defaultdict(dict)
for l in (H / f"{step}.txt").read_text().splitlines():
    _, m, f, s, c, k = l.split(); d[int(m), int(s)][c] = math.log(float(k))
n = max(len(v) for v in d.values()); full = {k for k, v in d.items() if len(v) == n}; M = sorted({m for m, _ in full}); S = sorted(s for s in {s for _, s in full} if all((m, s) in full for m in M))
E = lambda x: 100 * (math.exp(x) - 1); F = lambda x: math.exp(x)
def ci(v, g=E):
    q = sorted(st.mean(r.choices(v, k=len(v))) for _ in range(4000)); return "%+4.0f %% [%+4.0f ; %+4.0f]" % (g(st.mean(v)), g(q[100]), g(q[3899]))
print(step, "—", len(M), "missions,", len(S), "tirages,", n, "configurations")
if step != "cause":
    b = {(t, m, s): max(x for c, x in d[m, s].items() if c[0] == str(t)) for t in range(3) for m in M for s in S}
    w = lambda t, ms: 100 * st.mean(b[t, m, s] > math.log(100) for m in ms for s in S)
    print("mission   force F / M / D       tirages gagnés F / M / D    Maléfices face à Fureur       Maléfices face à Démolition")
    def row(lab, ms):
        f = [F(st.mean(b[t, m, s] for m in ms for s in S)) for t in range(3)]; dif = lambda t: ci([st.mean(b[1, m, s] - b[t, m, s] for m in ms) for s in S])
        print(f"{lab:9s} {f[0]:4.0f} /{f[1]:4.0f} /{f[2]:4.0f}      {w(0,ms):4.0f} /{w(1,ms):4.0f} /{w(2,ms):4.0f} %       {dif(0)}      {dif(2)}")
    for m in M: row(str(m), [m])
    for lab, lo, hi in (("ch. 1-3", 1, 30), ("ch. 4-7", 31, 70), ("ch. 8-10", 71, 100), ("ch. 11-15", 101, 150), ("ch. 16-20", 151, 200), ("campagne", 1, 200)): row(lab, [m for m in M if lo <= m <= hi])
    for t in range(3):
        cs = sorted({c for c in d[M[0], S[0]] if c[0] == str(t)}); print(N[t], {c: round(F(st.mean(d[m, s][c] for m in M for s in S)), 1) for c in cs}, "meilleur seul au moins une fois sur", {c: "%.0f %%" % (100 * st.mean(d[m, s][c] == b[t, m, s] for m in M for s in S)) for c in cs})
else:
    ref = collections.defaultdict(dict)
    for l in (H / "campagne.txt").read_text().splitlines():
        _, m, f, s, c, k = l.split(); ref[int(m), int(s)][c] = math.log(float(k))
    arms = {t: next(c for c in d[M[0], S[0]] if c[0] == str(t))[:-1] for t in range(3)}
    get = lambda t, mode, m, s: ref[m, s][arms[t] + "0"] if mode == 0 else d[m, s][arms[t] + str(mode)]
    for mode, lab in ((3, "ni talents ni bonus"), (1, "bonus seuls"), (2, "talents seuls"), (0, "jeu réel")):
        print(f"{lab:20s}", " ".join("%s %3.0f" % (N[t], F(st.mean(get(t, mode, m, s) for m in M for s in S))) for t in range(3)), "  Maléfices/Fureur", ci([st.mean(get(1, mode, m, s) - get(0, mode, m, s) for m in M) for s in S]), " Maléfices/Démolition", ci([st.mean(get(1, mode, m, s) - get(2, mode, m, s) for m in M) for s in S]))
    for t in range(3): print(N[t], arms[t], "gain des talents (avec bonus)", ci([st.mean(get(t, 0, m, s) - get(t, 1, m, s) for m in M) for s in S]), " gain des bonus (avec talents)", ci([st.mean(get(t, 0, m, s) - get(t, 2, m, s) for m in M) for s in S]))
