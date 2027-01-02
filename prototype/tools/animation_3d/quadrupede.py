"""Animaux à quatre pattes : la peinture est découpée en couches (queue, pattes, tronc, tête) et chaque patte est une peau continue, tirée par un
squelette calculé. Rien n'est redessiné : pas de jambes en volume, pas de modèle 3D dans le rendu. Mode d'emploi : guide, étape 0 bis.

    python quadrupede.py zones   ID          numérote les aplats de chaque peinture (à recopier dans unite.json)
    python quadrupede.py loupe   ID VUE x0 y0 x1 y1 zoom    gros plan quadrillé, pour relever les points
    python quadrupede.py decoupe ID          couches/, avec une planche et l'écart à la peinture au repos
    python quadrupede.py anime   ID SORTIE [VUES] [POSES]   48 images par vue dans SORTIE/VUE/
    python quadrupede.py planche ID SORTIE   48 poses par vue, à regarder une à une
    python quadrupede.py film    ID SORTIE   ×1,5 puis ralenti, sur un sol qui défile sous les sabots
    python quadrupede.py jeu     ID SORTIE   planches/ et animation.json, puis `unite.py installer ID --sortie quadrupede/SORTIE`

Réglages : design/unites_3d/ID/unite.json (« quadrupede »). Travail : C:/Projet/.tools/animation_3d/ID/quadrupede/."""
import copy, json
import os
import sys
from multiprocessing import Pool

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")  # une pose par processus : sans cela, les calculs se gênent
import cv2  # noqa: E402
import numpy as np  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

import commun as c  # noqa: E402

ENCRE = np.array([22, 7, 4], float)
N, RES, CAN, PAS, SOL = c.POSES, c.RES, 1400, 12, 1080  # toile de travail en pixels de peinture, sol à 1080
FOND = (120, 150, 140)
CASE = 256  # côté d'une image dans les planches du jeu
MOYEN = [.3, .59, .11]


def agrandi(os, g):
    """Patte grossie autour de son axe (`large`) et allongée depuis la hanche (`long`) ; rien ne change en haut, tout au-dessous du genou."""
    J = np.array(os, float)
    y0, yk = J[0, 1], J[1, 1]
    w = lambda y: doux(y, y0, yk)
    axe = lambda y: np.interp(y, J[:, 1], J[:, 0])
    Y = np.arange(-200., 1800.)
    Y2 = np.where(Y > y0, y0 + (Y - y0) * (1 + (g["long"] - 1) * w(Y)), Y)

    def va(P):
        P = np.asarray(P, float)
        y = P[..., 1]
        return np.stack([axe(y) + (P[..., 0] - axe(y)) * (1 + (g["large"] - 1) * w(y)), np.interp(y, Y, Y2)], -1)

    def image(G):
        h, l = G.shape[:2]
        G = np.pad(G, ((0, 200), (0, 0), (0, 0))).astype(np.float32)
        yy, xx = np.mgrid[:h + 200, :l].astype(np.float64)
        y = np.interp(yy, Y2, Y)
        x = axe(y) + (xx - axe(y)) / (1 + (g["large"] - 1) * w(y))
        G[..., :3] *= G[..., 3:] / 255
        G = cv2.remap(G, x.astype(np.float32), y.astype(np.float32), cv2.INTER_CUBIC)
        G = np.clip(G, 0, 255)
        G[..., :3] = np.divide(G[..., :3] * 255, G[..., 3:], out=np.full_like(G[..., :3], ENCRE[0]), where=G[..., 3:] > 1)
        return G
    return va, image


class Unite:
    def __init__(self, ide):
        global CAN, SOL
        self.ide = ide
        ide, _, degre = ide.partition(".charge_")  # « ID.charge_2 » : même fiche, même découpe, avec les réglages du degré 2 de « charge »
        self.cfg = json.loads((c.UNITES / ide / "unite.json").read_text(encoding="utf-8"))["quadrupede"]
        if degre:
            self.cfg["allure"] = c.fusion(self.cfg["allure"], self.cfg["charge"][int(degre) - 1])
        CAN, SOL = self.cfg.get("toile", (1400, 1080))  # une seule unité par lancement ; un animal long, comme le Loup, demande plus large
        self.vues, self.allure = self.cfg["vues"], self.cfg["allure"]
        self.brut = copy.deepcopy(self.vues)  # coordonnées de la peinture, avant agrandissement d'une patte
        for v in self.vues.values():
            for n, d in v.get("loin", {}).items():  # patte éloignée peinte trop bas : `glisse` [x, y] la déplace en entier
                if "glisse" in d:
                    v["os"][n], v["attache"][n] = ((np.array(q, float) + d["glisse"]).tolist() for q in (v["os"][n], v["attache"][n]))
            for n, g in v.get("grossit", {}).items():
                va, _ = agrandi(v["os"][n], g)
                for q in v.get("contour_vivant", {}).get(n, []):
                    q["ligne"] = va(q["ligne"]).tolist()
                v["os"][n] = va(v["os"][n]).tolist()
        self.releve = json.loads((c.UNITES / ide / self.allure["releve"]).read_text(encoding="utf-8")) if "releve" in self.allure else None
        self.travail, self.decoupes = c.TRAVAIL / self.ide / "quadrupede", c.TRAVAIL / ide / "quadrupede" / "couches"
        self.travail.mkdir(parents=True, exist_ok=True)
        self.decoupes.mkdir(parents=True, exist_ok=True)

    def peinture(self, v, cle="source"):
        """Peinture de la vue, regard à droite : une vue de gauche est travaillée retournée, puis remise à l'endroit dans les planches."""
        im = Image.open(c.DEPOT / self.vues[v][cle]).convert("RGBA")
        if "echelle" in self.vues[v]:  # vue peinte plus petite pour tenir dans la toile : remise au calibre des autres
            im = im.convert("RGBa").resize([round(k / self.vues[v]["echelle"]) for k in im.size], Image.LANCZOS).convert("RGBA")
        a = np.array(im)
        return a[:, ::-1].copy() if v in c.BASE else a

    def couche(self, v, nom):
        return self.decoupes / f"{v}_{nom}.npy"


def aplats(a):
    """Zones de couleur séparées par le trait : numéro de chacune et surfaces."""
    trait = (a[..., :3].astype(float) @ MOYEN < 40) & (a[..., 3] > 60)
    n, lab, st, _ = cv2.connectedComponentsWithStats(((a[..., 3] > 128) & ~trait).astype(np.uint8), connectivity=4)
    return n, lab, st


def poly(shape,pts):
    m=np.zeros(shape,np.uint8); cv2.fillPoly(m,[np.round(np.array(pts)*16).astype(np.int32)],255,cv2.LINE_AA,4); return m/255.
def lisse(pts,n=12):  # Catmull-Rom
    P=np.array(pts,float); Q=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]); t=np.linspace(0,1,n,endpoint=False)[:,None]; r=[]
    for i in range(1,len(Q)-2):
        a,b,c,d=Q[i-1:i+3]; r.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    return np.vstack(r+[P[-1:]])
def trait(shape,pts,l):
    m=np.zeros(shape,np.uint8); cv2.polylines(m,[np.round(lisse(pts)*16).astype(np.int32)],False,255,int(l),cv2.LINE_AA,4); return m/255.
def effile(shape,pts,l,bout):
    """Trait qui naît en pointe : sa largeur monte sur les `bout` premiers pixels."""
    m=np.zeros(shape,np.uint8); q=lisse(pts,24); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]
    for a in np.arange(0,d[-1],1.): cv2.circle(m,(int(np.interp(a,d,q[:,0])*16),int(np.interp(a,d,q[:,1])*16)),int(l*8*min(1,.12+a/bout)),255,-1,cv2.LINE_AA,4)
    return m/255.
ED7=lambda m:cv2.dilate(m.astype(np.uint8),np.ones((7,7),np.uint8))>0
def proche(img,connu):  # couleur du pixel connu le plus proche
    _,l=cv2.distanceTransformWithLabels((~connu).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)
    t=np.zeros(l.max()+1,int); t[l[connu]]=np.flatnonzero(connu); return img.reshape(-1,img.shape[-1])[t[l]]


def decoupe_dessous(u, v):
    """Découpe d'une vue livrée avec son « dessous » (la même peinture sans les pattes proches) : la patte proche est ce qui change d'une peinture à
    l'autre, le corps est le dessous. Seul le haut des pattes éloignées, caché par le corps, est prolongé."""
    c, P, D = u.brut[v], u.peinture(v).astype(float), u.peinture(v, "dessous_source").astype(float)
    sh, noyau = P.shape[:2], lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
    part = {k: u.peinture(v, k + "_source").astype(float) for k in ("loin", "pres", "queue", "cou", "cornes", "dessus") if k + "_source" in c}  # pattes, queue, cou, tête et cornes livrés seuls, entiers
    for a in (P, D, *part.values()):
        a[a[..., 3] < 6, :3] = ENCRE  # le noir du contour se prolonge dans le vide : pas de liseré clair
    flou = lambda m, s: cv2.GaussianBlur(m.astype(np.float32), (0, 0), s)
    change = np.abs(P[..., :3] * P[..., 3:] - D[..., :3] * D[..., 3:]).max(2) / 255 > 10
    change |= np.abs(P[..., 3] - D[..., 3]) > 10
    F, T = {}, D.copy()
    encre = lambda a: (a[..., :3] @ MOYEN < 24) | (a[..., 3] < 200)
    for q in c.get("sain", []):  # bord laissé par la patte proche dans le dessous : le trait est ôté, puis la teinte du voisin s'estompe sous la patte
        L = lisse(q["bord"], 24)
        g = np.gradient(L, axis=0)
        g = np.stack([-g[:, 1], g[:, 0]], 1) / np.linalg.norm(g, axis=1)[:, None] * q["cote"]  # vers la partie découverte
        x0, y0 = np.maximum(L.min(0) - 160, 0).astype(int)
        x1, y1 = np.minimum(L.max(0) + 160, [sh[1], sh[0]]).astype(int)
        G = np.stack(np.meshgrid(np.arange(x0, x1), np.arange(y0, y1)), -1).reshape(-1, 2).astype(np.float32)
        d2 = np.stack([((G - l) ** 2).sum(1) for l in L[::4]], 1)
        k = d2.argmin(1) * 4
        d, c_ = np.sqrt(d2.min(1)), ((G - L[k]) * g[k]).sum(1)
        voisin = np.zeros(sh, bool)
        voisin[y0:y1, x0:x1] = (c_ <= 0).reshape(y1 - y0, x1 - x0)
        z = trait(sh, q["bord"], q.get("l", 9)) > .5
        for w in q.get("encre", []):
            z |= poly(sh, w) > .5
        z &= cv2.distanceTransform((T[..., 3] > 128).astype(np.uint8), cv2.DIST_L2, 5) > 18  # le contour du corps reste
        plein = ~(cv2.dilate(encre(T).astype(np.uint8), noyau(5)) > 0) & voisin
        net = cv2.GaussianBlur(cv2.medianBlur(proche(T[..., :3].astype(np.float32), plein & ~z).astype(np.uint8), 9).astype(np.float32), (0, 0), q.get("doux", 1.5))
        A = flou(cv2.dilate(z.astype(np.uint8), noyau(5)), 1.5)[..., None]
        T[..., :3] = T[..., :3] * (1 - A) + net * A
        plein = ~(cv2.dilate(encre(T).astype(np.uint8), noyau(5)) > 0)
        base = cv2.GaussianBlur(proche(T[..., :3].astype(np.float32), plein), (0, 0), 7)
        lit = lambda e: np.stack([base[int(y), int(x)] for x, y in np.clip(L + g * e, 0, [sh[1] - 1, sh[0] - 1])])
        r = np.clip(lit(-q.get("pris", 16)) / np.maximum(lit(q.get("pris", 16)), 1), .4, 1.6)
        r = cv2.GaussianBlur(np.pad(r, ((40, 40), (0, 0)), mode="edge").astype(np.float32), (1, 0), 12, borderType=cv2.BORDER_REPLICATE)[40:-40] if len(r) > 1 else r
        w = np.exp(-(d / q.get("tau", 45)) ** 1.5) * (c_ > 0) * (1 - A[y0:y1, x0:x1, 0].ravel())
        m = (1 + (r[k] - 1) * w[:, None]).reshape(y1 - y0, x1 - x0, 3)
        T[y0:y1, x0:x1, :3] = np.clip(T[y0:y1, x0:x1, :3] * m, 0, 255)
    for k in ("cornes", "dessus"):  # cornes : d'un seul bloc avec la tête ; dessus : ce qui repasse devant les pattes proches, la queue par exemple
        if k in part:
            F[k] = part[k]
    for q in [c["tete"]["contour"]] if "tete" in c else []:  # de face, la joue passe devant la patte proche
        A = flou(poly(sh, q), .8)[..., None]
        src = D if "pres" in part else P  # sans aucune patte, le dessous donne la crinière seule
        T, F["tete"] = T * (1 - A) + src * A, np.dstack([src[..., :3], src[..., 3] * A[..., 0]])
    if "cou" in part:  # tortue : le cou et la tête coulissent sous la carapace, d'un seul tenant
        F["cou"] = part["cou"]
    if "carapace" in c:  # tortue : la carapace, rigide, repasse devant le haut des pattes et du cou
        F["carapace"] = np.dstack([D[..., :3], D[..., 3] * flou(poly(sh, c["carapace"]), .6)])
    for q in c.get("ombre", []):  # creux entre deux touffes : de l'encre, pas un bout de fourrure isolé
        A = flou(poly(sh, q), .8)[..., None]
        T[..., :3] = T[..., :3] * (1 - A) + ENCRE * A
    for q in c.get("garde", []):  # partie du corps que le dessous a perdue
        A = flou(poly(sh, q), 1)[..., None]
        T = T * (1 - A) + P * A
    for q in c.get("teinte", []):  # bande claire laissée au bord du dessous : elle prend la couleur de la fourrure voisine, « de »
        z = (poly(sh, q["zone"]) > .5) & (T[..., 3] > 250) & (q.get("encre", False) | ~(cv2.dilate(encre(T).astype(np.uint8), noyau(3)) > 0))
        T[z, :3] = cv2.GaussianBlur(proche(T[..., :3].astype(np.float32), (poly(sh, q["de"]) > .5) & ~z), (0, 0), 3)[z]
    for q in c.get("gomme", []):  # contour de la patte proche que le dessous a gardé : il ferait un second trait quand elle s'écarte
        if isinstance(q, dict):  # fourrure de la cuisse restée au bord : elle prend la teinte du flanc voisin (`pris`)
            A = flou(poly(sh, q["zone"]), q.get("fondu", 5))[..., None] * (T[..., 3:] > 250)
            T[..., :3] = T[..., :3] * (1 - A) + cv2.GaussianBlur(proche(T[..., :3].astype(np.float32), (poly(sh, q["pris"]) > .5) & ~encre(T)), (0, 0), 6) * A
            continue
        z = poly(sh, q) > .5
        noir = cv2.dilate(encre(T).astype(np.uint8), noyau(7)) > 0
        A = flou(cv2.dilate((noir & z).astype(np.uint8), noyau(3)), 1)[..., None]
        T[..., :3] = T[..., :3] * (1 - A) + cv2.GaussianBlur(proche(T[..., :3].astype(np.float32), ~noir & (T[..., 3] > 250)), (0, 0), 2) * A
    for nom, d in c["proches"].items():
        z = poly(sh, d["zone"]) > .5
        if "pres" in part:  # la patte proche entière, avec son haut peint sous le corps ; « haut » l'estompe dans la fourrure
            F[nom] = np.dstack([part["pres"][..., :3], part["pres"][..., 3] * np.maximum(flou(z, .8), flou(poly(sh, d["haut"]), d.get("fondu", 9)))])
            continue
        m = change & z
        for q in d.get("bord", []):  # contour de la patte laissé dans le dessous
            m |= poly(sh, q) > .5
        m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, noyau(15)) & z
        n, lab, st, _ = cv2.connectedComponentsWithStats(1 - m, connectivity=4)
        m |= np.isin(lab, [i for i in range(1, n) if st[i, 4] < 4000]).astype(np.uint8)
        n, lab, st, _ = cv2.connectedComponentsWithStats(m)
        m = lab == 1 + st[1:, 4].argmax()
        if "bavure" in d:  # la zone passe un peu au-delà du trait : ce qui reste entre le trait et son bord est de la fourrure du corps
            clair = m & (P[..., :3] @ MOYEN > d["bavure"]) & (P[..., 3] > 200)
            n, lab, st, _ = cv2.connectedComponentsWithStats(clair.astype(np.uint8), connectivity=4)
            bord = np.isin(lab, np.unique(lab[clair & (cv2.erode((z & (P[..., 3] > 200)).astype(np.uint8), noyau(5)) == 0)]))
            dehors = bord & np.isin(lab, [i for i in range(1, n) if st[i, 4] < 2500])
            net = cv2.morphologyEx((m & ~(cv2.dilate(dehors.astype(np.uint8), noyau(3)) > 0)).astype(np.uint8), cv2.MORPH_OPEN, noyau(5)) > 0
            A = np.clip(flou(net, .7) * 1.1, 0, 1) * ~dehors
        else:
            A = np.clip(flou(cv2.dilate(m.astype(np.uint8), noyau(3)), 1) * 1.2, 0, 1)
        A = np.maximum(A, flou(poly(sh, d["haut"]), d.get("fondu", 9)))
        if "net" in d:  # le fondu du haut s'arrête au contour de la patte : au-delà, il ferait un voile quand elle recule
            A = A * flou(poly(sh, d["net"]), .7)
        F[nom] = np.dstack([P[..., :3], P[..., 3] * A])
    yy, xx = np.mgrid[:sh[0], :sh[1]].astype(np.float32)
    if "queue" in part:
        F["queue"] = part["queue"]
        if "garde" in c.get("queue", {}):  # de dos, la queue passe devant la croupe : sa racine s'y fond
            F["queue"] = np.dstack([F["queue"][..., :3], F["queue"][..., 3] * flou(poly(sh, c["queue"]["garde"]), c["queue"].get("fondu", 12))])
    for nom, d in c["loin"].items():
        m = poly(sh, d["zone"])
        if "loin" in part:  # rien à prolonger : la patte entière est peinte jusque sous le corps
            F[nom] = np.dstack([part["loin"][..., :3], part["loin"][..., 3] * poly(sh, d["entiere"])])
            if "glisse" in d:
                F[nom] = np.roll(F[nom], [int(k) for k in d["glisse"]], (1, 0))
            T[..., 3] *= 1 - m
            continue
        q, k = np.array(d["coupe"], float), d.get("axe", 0)
        bord = np.interp(np.arange(sh[1]), q[:, 0], q[:, 1]).astype(np.float32) + d.get("marge", 14)
        x = xx.copy()
        for _ in range(5):  # au-dessus de la coupe, la patte continue dans son axe
            x = np.clip(xx + k * np.maximum(np.interp(x, np.arange(sh[1]), bord).astype(np.float32) - yy, 0), 0, sh[1] - 1)
        y = np.interp(x, np.arange(sh[1]), bord).astype(np.float32)
        y = np.where(yy < y, y + np.minimum(y - yy, d.get("reflet", 60)), yy).astype(np.float32)  # la fourrure se reflète, sans traînées ; reflet nul : le contour continue droit
        S = P if "fourche" in d else D  # là où les deux cuisses se touchent, le dessous a un trait et un jour que la peinture n'a pas
        G = np.dstack([S[..., :3], S[..., 3] * np.where(yy > bord[None] - 1, m, 0)])
        G[..., :3] *= G[..., 3:] / 255
        G = cv2.remap(G.astype(np.float32), x, y, cv2.INTER_LINEAR)
        G[..., :3] = np.divide(G[..., :3] * 255, G[..., 3:], out=np.full_like(G[..., :3], ENCRE[0]), where=G[..., 3:] > 1)
        G[(yy < bord[None]) & (poly(sh, d["cache"]) < .5), 3] = 0
        if "fesse" in d:  # la fesse reste au corps quand la cuisse avance : son contour passe derrière la patte, sa fourrure passe devant le haut de la patte
            q = d["fesse"]
            sain = (P[..., 3] > 250) & ~(cv2.dilate(encre(P).astype(np.uint8), noyau(7)) > 0) & (poly(sh, q["teinte"]) > .5)
            B = cv2.GaussianBlur(proche(P[..., :3].astype(np.float32), sain), (0, 0), 1)
            t = trait(sh, q["ligne"], q.get("l", 14))
            for w in q.get("touffes", []):
                t = np.maximum(t, poly(sh, w))
            F["fesse"] = np.dstack([B * (1 - t[..., None]) + ENCRE * t[..., None], 255 * np.maximum(flou(poly(sh, q["forme"]), .7), t)])
            F["fesse_devant"] = np.dstack([B, 255 * flou(poly(sh, q["devant"]), q.get("fondu", 5))])
        if "fourche" in d:
            q = d["fourche"]
            sain = (G[..., 3] > 250) & ~(cv2.dilate(encre(G).astype(np.uint8), noyau(7)) > 0) & (poly(sh, q["teinte"]) > .5)
            B = np.dstack([cv2.GaussianBlur(proche(G[..., :3], sain), (0, 0), q.get("flou", 5)), 255 * flou(poly(sh, q["forme"]), .7)])
            # l'entrecuisse continue derrière la patte proche, sans jour ni trait sous la queue
            a, b = G[..., 3:] / 255, B[..., 3:] / 255
            o = a + b * (1 - a)
            G = np.dstack([np.divide(G[..., :3] * a + B[..., :3] * b * (1 - a), o, out=G[..., :3].astype(float), where=o > .004), o * 255])
        F[nom] = G
        T[..., 3] *= 1 - m
    for q in c.get("retire", []):
        T[..., 3] *= 1 - poly(sh, q)
    if "racine" in c.get("queue", {}):  # la croupe cachée ne dépasse pas de la peinture au-dessus de la queue
        T[..., 3] *= 1 - poly(sh, c["queue"]["racine"]) * (1 - P[..., 3] / 255)
    for nom, l in c.get("contour_vivant", {}).items():  # le trait que la peau étirerait est ôté ici, puis redessiné après la déformation
        G = F[nom]
        for q in l:
            if "dehors" in q:
                G[..., 3] *= 1 - poly(sh, q["dehors"])
            sain = cv2.erode(((G[..., 3] > 250) & ~encre(G)).astype(np.uint8), noyau(q.get("marge", 3))) > 0
            if "seuil" in q:  # `net` emporte aussi les bruns sombres qui bordaient le trait
                sain &= ~((cv2.dilate((G[..., :3] @ MOYEN < q["seuil"]).astype(np.uint8), noyau(5)) > 0) & (poly(sh, q["net"]) > .5))
            m = ((trait(sh, q["ligne"][slice(*q["ote"]) if isinstance(q.get("ote"), list) else slice(q.get("depuis", 0), q.get("ote"))], 2 * q["l"] + 6) > .5) | (poly(sh, q["net"]) > .5 if "net" in q else False)) & (G[..., 3] > 8) & ~sain
            G[..., :3][m] = proche(G[..., :3], sain)[m]
    for nom, l in c.get("retouches", {}).items():  # ombre peinte ramenée à la teinte d'un point voisin ; le trait est gardé
        G = F[nom]
        for q in l:
            x, y = q["teinte_de"]
            A = (flou(poly(sh, lisse(q["forme"], 8)), 1) * np.clip((G[..., :3] @ MOYEN - 17) / 5, 0, 1))[..., None]
            G[..., :3] = G[..., :3] * (1 - A) + np.median(G[y - 4:y + 5, x - 4:x + 5, :3].reshape(-1, 3), 0) * A
    F["tronc"] = T
    for nom, g in c.get("grossit", {}).items():
        F[nom] = agrandi(c["os"][nom], g)[1](F[nom])
    for nom in c.get("pliee", {}):  # seconde peinture de la patte, coude plié : `une` la prend quand la patte se lève
        G = u.peinture(v, "pliee_source").astype(float)
        G[G[..., 3] < 6, :3] = ENCRE
        np.save(u.couche(v, nom + "_pliee"), G.round().astype(np.uint8))
    for nom, G in F.items():
        np.save(u.couche(v, nom), np.clip(G, 0, 255).round().astype(np.uint8))
    return F


def decoupe(u,v):
    """Couches de la vue, dans l'ordre du dessin ; le tronc est complété sous les pattes et la tête."""
    if "dessous_source" in u.vues[v]: return decoupe_dessous(u,v)
    c=u.vues[v]; brute=u.peinture(v); a=brute.astype(float); sh=a.shape[:2]; rgb,al=a[...,:3].copy(),a[...,3]/255
    n,l,st,_=cv2.connectedComponentsWithStats((a[...,3]>8).astype(np.uint8)); al[l!=1+st[1:,4].argmax()]=0  # poussières isolées de la peinture
    L=rgb@[.3,.59,.11]; ink=(L<40)&(al>.25); vis=al>.5; lab=aplats(brute)[1]
    rgb[al<.02]=ENCRE  # le noir du contour se prolonge dans le vide : pas de liseré clair
    yy,xx=np.mgrid[:sh[0],:sh[1]]
    ED=lambda m,k:cv2.dilate(m.astype(np.uint8),cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(k,k)))>0
    aplat={}
    for nom,d in c["pieces"].items():
        f=np.isin(lab,d["zones"])&~ink
        if d.get("contour"):
            f&=poly(sh,d["contour"])>.5; o=cv2.morphologyEx(f.astype(np.uint8),cv2.MORPH_OPEN,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(17,17)))>0; f&=cv2.distanceTransform((~o).astype(np.uint8),cv2.DIST_L2,5)<d.get("pointe",26); n,l,st,_=cv2.connectedComponentsWithStats(f.astype(np.uint8),connectivity=4); f=np.isin(l,[i for i in range(1,n) if st[i,4]>350])
        aplat[nom]=f
    reste=vis&~ink
    for f in aplat.values(): reste=reste&~f
    n,l,st,_=cv2.connectedComponentsWithStats(reste.astype(np.uint8),connectivity=4); aplat["tronc"]=np.isin(l,[i for i in range(1,n) if st[i,4]>350])
    dist={n:cv2.distanceTransform((~f).astype(np.uint8),cv2.DIST_L2,5) for n,f in aplat.items()}
    for nom,d in c["pieces"].items():  # une patte ne prend pas de trait hors de son contour
        if d.get("contour"): dist[nom]=np.where(ED(poly(sh,d["contour"])>.5,13),dist[nom],1e6)
    rangs=[n for n in c["ordre_trait"]]  # de l'avant vers le fond : le trait partagé va à la pièce de devant
    pleins=np.zeros(sh,bool)
    for f in aplat.values(): pleins|=f
    encre=(ink|(~pleins&(L<62)))&~pleins
    D=np.stack([dist[n] for n in rangs]); qui=D.argmin(0)
    for i in range(len(rangs)): qui=np.where((D[i]<c.get("largeur",17))&(qui>i)&encre,i,qui)
    qui[~vis&(al<=0)]=-1
    N={n:cv2.medianBlur((qui==i).astype(np.uint8),7)>0 for i,n in enumerate(rangs)}
    dehors=cv2.distanceTransform((vis).astype(np.uint8),cv2.DIST_L2,5)
    # base sans tête ni queue : la fourrure se prolonge dessous
    devant=np.zeros(sh,bool)
    for nom in c["dessus"]:
        if not c["pieces"][nom].get("derriere"): devant|=N[nom]
    F={}; db={}
    base=rgb.copy(); fourrure=vis&~devant&~ED(ink|~vis,7); plat=proche(rgb,fourrure); connu=vis&~devant&~ED(ink|~vis,3); rem=proche(cv2.medianBlur(plat.astype(np.uint8),31).astype(float),connu)
    rem=cv2.GaussianBlur(rem,(0,0),6); base[devant]=rem[devant]
    miette=ED(devant,c.get("joue",45))&encre&~devant&(dehors>18); base[miette]=plat[miette]  # bouts de trait entre les touffes des joues
    joint=ED(devant,c.get("joue",45))&~devant&(dehors>18); base[joint]=cv2.morphologyEx(np.clip(base,0,255).astype(np.uint8),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))[joint]
    joint=ED(devant,13)&ED(~devant,13)&(dehors>18); base[joint]=cv2.morphologyEx(np.clip(base,0,255).astype(np.uint8),cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))[joint]  # filet pointillé au bord de la tête
    for nom,d in c["pieces"].items():
        m=N[nom].astype(np.uint8)*255
        if d.get("patte"):  # la zone fourrure du haut passe aussi sous la tête et la queue
            p=poly(sh,d["contour"])>.5; m=((N[nom]|(p&devant)).astype(np.uint8))*255; src=base
        else: src=rgb
        A=cv2.GaussianBlur(m,(0,0),.8)/255.; A=np.minimum(A*1.25,np.where(devant&bool(d.get("patte")),1,al))
        if d.get("patte"):  # bord sans trait, en pleine fourrure : fondu dans le tronc
            bord=aplat[nom]&ED(aplat["tronc"],7)&~ED(encre,3)&(yy<d["fondu_y"]); db[nom]=cv2.distanceTransform((~bord).astype(np.uint8),cv2.DIST_L2,5); m=(dist["tronc"]<4)&~aplat[nom]&~encre&(yy>d["fondu_y"]); A[m]*=np.clip((110-src[m][:,0])/80,0,1)  # la fourrure voisine ne part pas avec le trait
            A*=np.maximum(np.clip((75-src[...,0])/35,0,1),np.clip(db[nom]/c.get("fondu",8),0,1))
        F[nom]=np.dstack([src.copy(),A*255])
    # tronc : peinture moins les pattes, complétée
    loin=np.minimum.reduce([dist[n] for n in c["ordre"] if n in dist and n not in c["dessus"] and not c["pieces"].get(n,{}).get("patte") and n!="tronc"]+[np.full(sh,1e6)])
    pattes=N["tronc"]&encre&(dehors>c.get("trait_interieur",24))&(loin>22)&ED(sum(poly(sh,d["contour"]) for d in c["pieces"].values() if d.get("patte"))>.5,61)&(yy>c["ventre"])  # restes de trait des pattes, au milieu du ventre
    patte=np.zeros(sh,bool)
    for nom,d in c["pieces"].items():
        if d.get("patte"): patte|=N[nom]&(poly(sh,d["coupe"])>.5)
        elif nom not in c["dessus"]: pattes|=N[nom]
    # sous les pattes : la fourrure voisine du tronc se prolonge
    voisin=vis&~devant&~pattes&~ED(patte,9)&~ED(encre|~vis,5)&~np.logical_or.reduce([aplat[n] for n in aplat if n!="tronc"]); suite=proche(cv2.medianBlur(plat.astype(np.uint8),31).astype(float),voisin); suite=cv2.medianBlur(suite.astype(np.uint8),41).astype(float)
    dessus=patte|(pattes&(poly(sh,lisse(c["dessous"][0]["forme"],8))>.5)); trou=dessus|(ED(dessus,9)&ED(encre,5)&(dehors>16)); base[trou]=suite[trou]
    fin=ED(patte|pattes|devant,15)&(dehors>16)&~devant; ferme=cv2.morphologyEx(np.clip(base,0,255).astype(np.uint8),cv2.MORPH_CLOSE,np.ones((7,7),np.uint8)); base[fin]=ferme[fin]  # filets sombres aux raccords
    A=al.copy(); A[pattes|devant|~(N["tronc"]|patte|sum(N[n]&~(poly(sh,d["coupe"])>.5) for n,d in c["pieces"].items() if d.get("patte")).astype(bool))]=0
    forme=poly(sh,lisse(c["dessous"][0]["forme"],8)); A=np.where(patte|pattes,forme,A); T=np.dstack([base,A*255])
    for q in c["dessous"][1:]:
        m=poly(sh,q["forme"])*patte; T[...,:3]=T[...,:3]*(1-m[...,None])+np.array(q["couleur"],float)*m[...,None]
    for q in c.get("traits",[]):
        m=trait(sh,q["ligne"],q.get("l",14))*(patte|pattes|devant|bool(q.get("partout"))); T[...,:3]=T[...,:3]*(1-m[...,None])+ENCRE*m[...,None]; T[...,3]=np.maximum(T[...,3],m*255)
    # sous la tête et la queue : fourrure prolongée, limitée à une bande
    for nom in c["dessus"]:
        d=c["pieces"][nom]
        if d.get("derriere"): continue
        dist=cv2.distanceTransform((~(vis&~devant&~pattes&~patte)).astype(np.uint8),cv2.DIST_L2,5); b=N[nom]&(dist<d.get("bande",60))&(dehors>d.get("retrait",22))
        T[b,:3]=base[b]; T[b,3]=255
    n,l,st,_=cv2.connectedComponentsWithStats((T[...,3]<200).astype(np.uint8),connectivity=4); trous=np.isin(l,[i for i in range(1,n) if st[i,4]<600])&(dehors>16); T[trous,:3]=plat[trous]; T[trous,3]=255  # petits jours dans le tronc
    b=c["bas"]; L=[lisse(q,10) if len(q)>4 else np.array(q,float) for q in b["lignes"]]  # ventre : un contour continu, la fourrure s'arrête dessus
    S=np.zeros(sh,np.uint8); cv2.fillPoly(S,[np.round(np.vstack(L+[np.array(b["haut"],float)])*16).astype(np.int32)],255,cv2.LINE_AA,4); z=poly(sh,b["zone"])>.5
    vide=z&(S>0)&(T[...,3]<250); T[vide,:3]=suite[vide]; reste=z&(S>0)&ED(T[...,0]<60,7)&~ED(devant,3); T[reste,:3]=suite[reste]
    for q in c.get("aplats",[]):  # fourrure cachée par la tête ou une patte, à la teinte de sa voisine
        x,y=q["teinte_de"]; m=poly(sh,lisse(q["forme"],8) if q.get("lisse",1) else q["forme"])*(patte|devant); T[...,:3]=T[...,:3]*(1-m[...,None])+np.median(rgb[y-4:y+5,x-4:x+5].reshape(-1,3),0)*m[...,None]
    if c.get("croupe"):  # le haut peint de la patte éloignée appartient aussi à la croupe
        sain=aplat[c["croupe"]["de"]]&~ED(encre,7); m=poly(sh,c["croupe"]["zone"])>.5; T[m,:3]=cv2.GaussianBlur(proche(rgb,sain),(0,0),.7)[m]; T[m&sain,:3]=rgb[m&sain]
    T[...,3]=np.where(z,S,T[...,3])
    m=np.zeros(sh,np.uint8)
    for q in L: cv2.polylines(m,[np.round(q*16).astype(np.int32)],False,255,int(b["l"]),cv2.LINE_AA,4)
    m=m/255.; T[...,:3]=T[...,:3]*(1-m[...,None])+ENCRE*m[...,None]; T[...,3]=np.maximum(T[...,3],m*255)
    F["tronc"]=T
    for nom,q in c.get("sous_tete",{}).items():  # haut de patte caché par la tête : la teinte unie de l'épaule
        x,y=q["teinte_de"]; m=(cv2.GaussianBlur((ED(devant,q["bord"])&(poly(sh,q["forme"])>.5)).astype(np.float32),(0,0),2))[...,None]; F[nom][...,:3]=F[nom][...,:3]*(1-m)+np.median(rgb[y-4:y+5,x-4:x+5].reshape(-1,3),0)*m
    for nom,l in c.get("retouches",{}).items():  # teintes d'une pièce, sans toucher à sa forme
        for q in l: x,y=q["teinte_de"]; m=poly(sh,lisse(q["forme"],8) if q.get("lisse",1) else q["forme"])[...,None]*(F[nom][...,:1]>60); F[nom][...,:3]=F[nom][...,:3]*(1-m)+np.median(rgb[y-4:y+5,x-4:x+5].reshape(-1,3),0)*m
    for nom,pts in c.get("efface",{}).items():  # un contour, ou une liste de contours
        for q in (pts if isinstance(pts[0][0],list) else [pts]): F[nom][...,3]*=1-poly(sh,q)
    for nom,q in ((n,q) for n,l in c.get("contour_vivant",{}).items() for q in l):  # l'encre qui se froisserait au pli est ôtée ici, puis redessinée après la déformation
        G=F[nom]; k=file(q["ligne"],3)[:-int((q["l"]+3+q["pointe"])/3+3 if "pointe" in q else q["l"]/3+3)]; m=(trait(sh,k,2*q["l"]+6)>.5)&(G[...,3]>8); sain=(G[...,3]>250)&(G[...,:3]@np.array([.3,.59,.11])>48); sain=cv2.erode(sain.astype(np.uint8),np.ones((3,3),np.uint8))>0; m&=~sain
        G[...,:3][m]=proche(G[...,:3],sain)[m]
    for nom,l in c.get("complements",{}).items():  # moignons des pattes éloignées
        G=F[nom]
        fond=np.zeros_like(G)
        for q in l:
            if "coupe" in q: G[...,3]*=1-poly(sh,q["coupe"]); continue
            if q.get("devant"): m=effile(sh,q["ligne"],q.get("l",16),q.get("bout",40))[...,None]; a0=G[...,3:]/255; a2=m+a0*(1-m); G[...,:3]=np.divide(ENCRE*m+G[...,:3]*a0*(1-m),a2,out=G[...,:3].copy(),where=a2>.004); G[...,3:]=a2*255; continue
            if "forme" in q: m=poly(sh,lisse(q["forme"],8) if q.get("lisse",1) else q["forme"]); col=np.array(q.get("couleur",ENCRE),float)
            else: m=trait(sh,q["ligne"],q.get("l",14)); col=ENCRE
            if "teinte_de" in q: x,y=q["teinte_de"]; col=np.median(F["tronc"][y-4:y+5,x-4:x+5,:3].reshape(-1,3),0)
            fond[...,:3]=fond[...,:3]*(1-m[...,None])+col*m[...,None]; fond[...,3]=np.maximum(fond[...,3],m*255)
        a1=G[...,3:]/255; af=fond[...,3:]/255*(1-a1); a2=a1+af; out=np.dstack([np.divide(G[...,:3]*a1+fond[...,:3]*af,a2,out=G[...,:3].copy(),where=a2>.004),a2*255]); F[nom]=out
    for nom,d in c.get("copies",{}).items():
        s=F[d["de"]].copy(); p=poly(sh,d["garde"]); s[...,3]*=p; k=d["ech"]; x,y=d["depuis"]; X,Y=d["vers"]; M=np.array([[k,0,X-k*x],[0,k,Y-k*y]],float)
        s[...,:3]*=s[...,3:]/255; g=cv2.warpAffine(s,M,(sh[1],sh[0]),flags=cv2.INTER_AREA); g[...,:3]=np.divide(g[...,:3],g[...,3:]/255,out=np.full_like(g[...,:3],ENCRE[0]),where=g[...,3:]>1)
        lu=g[...,:3]@[.3,.59,.11]; w=np.clip((lu-40)/30,0,1)[...,None]; g[...,:3]*=1-w*(1-np.array(d["teinte"]))
        if nom in F: a1=F[nom][...,3:]/255; g[...,:3]=F[nom][...,:3]*a1+g[...,:3]*(1-a1); g[...,3:]=(a1+g[...,3:]/255*(1-a1))*255
        F[nom]=g
    for nom,G in F.items():
        if c.get("gains"):  # pelage ramené aux teintes du sud-est ; trait, sabots et défenses gardés
            w=np.clip((G[...,0]-G[...,2]-20)/30,0,1)[...,None]; G[...,:3]*=1-w*(1-np.array(c["gains"]))
        np.save(u.couche(v,nom),np.clip(G,0,255).round().astype(np.uint8))
    return F


def file(pts,pas):
    """Points régulièrement espacés le long d'une ligne."""
    p=np.array(pts,float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]; t=np.linspace(0,d[-1],max(2,int(d[-1]/pas)+1)); return np.stack([np.interp(t,d,p[:,i]) for i in (0,1)],1)
def doux(x,a,b): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def lit(courbe,t): return float(np.interp(t%1*len(courbe),np.arange(len(courbe)+1),list(courbe)+[courbe[0]]))  # courbe relevée, en boucle
def bosse(s,c,l,r): return np.where(s<c,doux(s,c-l,c),1-doux(s,c,c+r))
def clothoide(A,th0,B,th1,a):
    """Points et tangentes d'une courbe de courbure régulière, de A (angle th0) à B (angle th1), aux abscisses a de 0 à 1."""
    d=B-A; r=np.hypot(*d); ph=np.arctan2(d[1],d[0]); w=lambda x:(x+np.pi)%(2*np.pi)-np.pi; p0,p1=w(th0-ph),w(th1-ph); t=np.linspace(0,1,401); c=3*(p0+p1); an=lambda c:c*t*t+(p1-p0-c)*t+p0
    I=lambda y:np.r_[0,np.cumsum((y[1:]+y[:-1])/2)]/400
    for _ in range(12): c-=I(np.sin(an(c)))[-1]/I(np.cos(an(c))*(t*t-t))[-1]
    X,Y=I(np.cos(an(c))),I(np.sin(an(c))); L=r/X[-1]; o=np.interp(a,t,an(c)); x,y=np.interp(a,t,X)*L,np.interp(a,t,Y)*L; ca,sa=np.cos(ph),np.sin(ph)
    return A+np.stack([x*ca-y*sa,x*sa+y*ca],1),np.stack([np.cos(o+ph),np.sin(o+ph)],1)
class Patte:
    def __init__(s,u,v,nom):
        V,s.C=u.vues,u.allure; C=s.C; c=V[v]["camera"]; s.nom=nom; s.F=np.array(c["F"]); s.Zs=c["Z"]; s.J=np.array(V[v]["os"][nom],float); s.av=nom.startswith("avant")
        s.r=np.array([s.plan(p) for p in s.J]); s.L=[np.linalg.norm(s.r[i+1]-s.r[i]) for i in range(4)]
        s.pente=(np.array([1,.5]) if s.F[1]>0 else np.array([1,-.5]))*s.F[0]  # avancée du sabot le long du chemin
        s.rel=u.releve; s.geste=V[v].get("geste",{}).get(nom,{}); s.k=C.get("pente",1)
        d=V[v].get("demarche_de"); s.source=None
        if d: s.source=(Patte(u,d["vue"],nom),d["vue"],np.array(d["origine"],float),np.array(d["ici"],float),np.array(d.get("cotes_source",d["cotes"])[d.get("squelette",{}).get(nom,nom)],float),np.array(d["cotes"][nom],float)); s.u=u
        k=d and d.get("squelette",{}).get(nom)
        if k: o=Patte(u,d["vue"],k); s.source[0].J,s.source[0].decal=o.J,o.decal  # patte éloignée, cachée de face : squelette de la patte proche, courbes de la sienne
        if d: s.repos=s.tourne(s.source[0].J); s.pentes=d.get("pentes",{}).get(nom.split(".")[0],[.5]*5)
        s.phase=C["phase"][nom] if "phase" in C else 0; s.decal=V[v].get("decal",{}).get(nom,0); s.part=V[v].get("foulee",{}).get(nom,1)  # foulée plus courte à la même vitesse au sol
    def plan(s,p): X=(p[0]-s.J[4,0])/s.F[0]; return np.array([X,-((p[1]-s.J[4,1])-X*s.F[1])/s.Zs])
    def ecran(s,q,glisse=0): return s.J[4]+np.array([q[0]*s.F[0],q[0]*s.F[1]-q[1]*s.Zs])+glisse
    def tourne(s,P):
        """Articulations d'une vue de face posées en 3D (avancée, côté, hauteur), puis vues de dos par la même caméra. `cotes` : écart de chaque articulation à l'axe du corps, positif vers nous."""
        src,_,o,ici,e,e2=s.source; fx,fy=np.abs(src.F); f=P[:,0]-o[0]+.795*e; h=o[1]+f*fy/fx+.15*e-P[:,1]; return np.stack([ici[0]+f+.795*e2,ici[1]-f*fy/fx+.15*e2-h],1)
    def reporte(s,t):
        """Même démarche que la vue de face, articulation par articulation : seule la pente change de sens. `pentes`, de la hanche au pied : celle du chemin (0,5) au pied, celle de la peinture plus haut."""
        src,vue=s.source[:2]; Q,_,app=src.pose(t,_corps(s.u,vue,t)); s.tendu=src.tendu; d=Q-src.J; pe=.5*np.sign(src.F[1])*np.sign(src.F[0]); d[:,1]-=pe*(1+np.array(s.pentes)/.5)*d[:,0]; return s.repos+d,0.,app
    def suit(s,t,corps):
        """Démarche relevée : la patte se plie de profil, puis reprend la pente du chemin ; le pied suit la courbe, à plat."""
        c=s.rel["pattes"][s.nom]; g={**s.C["avant" if s.av else "arriere"],**s.geste}; x0=s.J[0][0]; pente=.5*np.sign(s.F[1]); m=np.sign(s.F[0])  # x : vers l'avant, dans les quatre vues
        profil=lambda P:np.stack([m*(np.atleast_2d(P)[:,0]-x0),-np.atleast_2d(P)[:,1]+pente*m*(np.atleast_2d(P)[:,0]-x0)],1); ecran=lambda P:np.stack([x0+m*P[:,0],-(P[:,1]-pente*P[:,0])],1)
        J=profil(s.J); x=lit(c["x"],t)*s.part*.8944; z=lit(c["z"],t)*g.get("leve",1); a=np.radians(lit(c["canon"],t)*g["canon"]+g.get("canon_base",0)); rot=lambda q,b:np.array([q[0]*np.cos(b)-q[1]*np.sin(b),q[0]*np.sin(b)+q[1]*np.cos(b)])
        T=J[4]+[x+s.decal,z]; H=T+J[3]-J[4]; K=H+rot(J[2]-J[3],a); S0=profil(corps(s.J[0]))[0]+[g["epaule"]*x,0]
        l1,l2=np.linalg.norm(J[1]-J[0]),np.linalg.norm(J[2]-J[1]); v=K-S0; D=np.hypot(*v); Dm=min(D,(l1+l2)*.995); k=np.clip((l1*l1+Dm*Dm-l2*l2)/(2*l1*Dm),-1,1); b0=np.arctan2(v[1],v[0]); e=g["pli"]
        E=S0+l1*np.array([np.cos(b0+e*np.arccos(k)),np.sin(b0+e*np.arccos(k))]); s.tendu=D/(l1+l2)
        Q=ecran(np.array([S0,E,K,H,T])); Q[1,1]+=(1-g.get("genou",1))*-pente*max(E[0]-S0[0],0)  # de dos, le genou qui avance s'éloigne de nous : il monte moins que le pied
        return Q,0.,z<=0
    def pose(s,t,corps):
        if s.source: return s.reporte(t)
        if s.rel: return s.suit(t,corps)
        C=s.C; g={**C["avant" if s.av else "arriere"],**s.geste}; A,d=C["demi_pas"]*s.part,C["appui"]*s.part; f=(t+s.phase)%1
        if f<d: u=f/d; x=A*(1-2*u); z=0.; w=0.; leve=doux(u,.78,1)
        else:
            w=(f-d)/(1-d); m=-2*A/d*(1-d)*C.get("elan",1); h=w; x=(2*h**3-3*h**2+1)*-A+(h**3-2*h**2+h)*m+(-2*h**3+3*h**2)*A+(h**3-h**2)*m
            z=g["leve"]*np.sin(np.pi*w**g["tot"])**1.25; leve=1-doux(w,.45,.95); u=1
        x+=g["decal"]+s.decal
        st=x/A
        # canon : penché avec la patte à l'appui, replié pendant le retour
        a=np.radians(-g["canon"]*st*(1 if f<d else 1-.6*np.sin(np.pi*w))-(g["pli"]*bosse(w,g["pic"],g["pic"],1-g["pic"]) if f>=d else 0))
        sab=np.radians(-(g["pointe"]*leve+(g["pli_sabot"]*bosse(w,g["pic"]+.05,g["pic"]+.05,.95-g["pic"]) if f>=d else 0)))
        rot=lambda q,b:np.array([q[0]*np.cos(b)-q[1]*np.sin(b),q[0]*np.sin(b)+q[1]*np.cos(b)])
        T=np.array([x,z]); r=s.r
        # pointe du sabot au sol quand le talon se lève
        nez=np.array([g.get("nez",42.),0.]); P=T+nez; H=P+rot(r[3]-r[4]-nez,sab); T2=P+rot(-nez,sab)
        if f>=d: H=T+rot(r[3]-r[4],sab); T2=T; k=1-doux(w,0,.25); H=H+(P-(T+rot(nez,sab)))*k; T2=T2+(P-(T+rot(nez,sab)))*k
        K=H+rot(r[2]-r[3],a)
        S0=s.plan(corps(s.J[0])); S0=S0+np.array([g["epaule"]*x,0])
        l1,l2=s.L[0],s.L[1]; v=K-S0; D=np.hypot(*v); q=1-g.get("raccourci",0)*max(0,1-D/(.98*(l1+l2))); l1,l2=l1*q,l2*q; Dm=min(D,(l1+l2)*.995)  # raccourci : part du pli rendue par la perspective, os plus courts, au lieu du coude
        c=np.clip((l1*l1+Dm*Dm-l2*l2)/(2*l1*Dm),-1,1); b0=np.arctan2(v[1],v[0]); e=np.sign(np.cross(r[1]-r[0],r[2]-r[0]))  # même sens de pli qu'au repos
        E=S0+l1*np.array([np.cos(b0-e*np.arccos(c)),np.sin(b0-e*np.arccos(c))])
        s.tendu=D/(l1+l2)
        Q=[S0,E,K,H,T2]; out=[]
        for i,q in enumerate(Q):
            p=s.ecran(q); prof=g.get("prof",[0,.35,.8,1,1])[i]; p=p+(s.pente-s.F*1)*q[0]*s.k*prof-(s.pente-s.F)*s.r[i][0]*s.k*prof; out.append(p)
        return np.array(out),sab,(f<d)
def corps(u,v,t):
    """mouvement du tronc : renvoie une fonction point -> point"""
    c=u.allure["tronc"]; J=u.vues[v]["os"]; p_="L" if v in globals()["c"].BASE else "R"; a,b=np.array(J["arriere."+p_][0],float),np.array(J["avant."+p_][0],float); hanche,garrot=a,b; o=2*np.pi*2*t
    if u.releve: ya,yb=(-c["rebond"]*lit(u.releve["corps"][n]["haut"],t) for n in ("hanche","epaule"))
    else: ya=-c["rebond"]*np.cos(o-2*np.pi*c["phase_arriere"]); yb=-c["rebond"]*np.cos(o-2*np.pi*c["phase_avant"])
    an=(yb-ya)/(b[0]-a[0]); m=(a+b)/2; ym=(ya+yb)/2; ca,sa=np.cos(np.arctan(an)),np.sin(np.arctan(an)); R=np.array([[ca,-sa],[sa,ca]])
    def place(p,racine=None):  # `racine` : pièce rigide (cornes), emportée d'un bloc par ce qui porte ce point
        p=np.asarray(p,float); X=(p-m)@R.T+m+np.array([0,ym+u.vues[v].get("hauteur_corps",c["bas"])])
        if "onde" in c:  # le dos ondule : le corps passe d'un côté sur la patte qui porte, du bassin vers les épaules
            d=u.allure["appui"]/2; f=u.allure["phase"]; ta=d-f["arriere."+p_]; tb=ta+((d-f["avant."+p_]-ta+.5)%1-.5); s=np.clip(((p-hanche)@(garrot-hanche))/((garrot-hanche)@(garrot-hanche)),-.4,1.5); g=np.array(J["avant."+p_][4],float)-np.array(J["avant."+("R" if p_=="L" else "L")][4],float)
            X=X+(c["onde"]*np.cos(2*np.pi*(t-ta-s*(tb-ta))))[...,None]*g/np.linalg.norm(g)
        for q in u.vues[v].get("souple",[]):  # tête, épaules et hanches bougent sans couture : tout ce qui est au même endroit reçoit le même mouvement
            s_=p if racine is None else np.broadcast_to(np.array(racine,float),p.shape)
            if "axe" in q:  # cou : rien au premier point, toute la tête à partir du second
                e1,e2=np.array(q["axe"],float); w=doux((s_-e1)@(e2-e1)/((e2-e1)@(e2-e1)),0,1)[...,None]
            else: w=(1-doux(np.linalg.norm((s_-q["centre"])/np.array(q.get("forme",[1,1])),axis=-1),*q["rayon"]))[...,None]
            g=u.allure["souple"][q["geste"]]; k=lit(u.releve["corps"][g["courbe"]]["tour"],t)*np.sign(u.vues[v]["camera"]["F"][0]) if "courbe" in g else np.cos(2*np.pi*(g["cycles"]*t+g["phase"]+q.get("phase",0))); b=np.radians(g.get("tour",0)*k+g.get("baisse",0))
            d=np.array(q.get("pivot",q["centre"]),float); e=p-d; X=X+w*(np.stack([e[...,0]*np.cos(b)-e[...,1]*np.sin(b),e[...,0]*np.sin(b)+e[...,1]*np.cos(b)],-1)-e+np.array(q.get("va",g.get("va",[0,0])),float)*k+np.array(g.get("avance",[0,0]),float))
        return X
    return place
_corps=corps  # dans Patte, « corps » est le mouvement déjà calculé
def maille(al,pas=PAS):
    m=cv2.dilate((al>0).astype(np.uint8),np.ones((5,5)))>0; h,w=al.shape; gh,gw=h//pas+2,w//pas+2
    cel=np.zeros((gh,gw),bool); y,x=np.nonzero(m); cel[y//pas,x//pas]=True
    ids=-np.ones((gh+1,gw+1),int); cy,cx=np.nonzero(cel)
    for dy in (0,1):
        for dx in (0,1): ids[cy+dy,cx+dx]=0
    vy,vx=np.nonzero(ids==0); ids[vy,vx]=np.arange(len(vy)); P=np.stack([vx*pas,vy*pas],1).astype(float)
    a,b,c,d=ids[cy,cx],ids[cy,cx+1],ids[cy+1,cx],ids[cy+1,cx+1]; T=np.vstack([np.stack([a,b,c],1),np.stack([b,d,c],1)]); return P,T
def seg(P,a,b):
    d=b-a; t=((P-a)@d)/(d@d); q=a+np.clip(t,0,1)[:,None]*d; return t,np.linalg.norm(P-q,axis=1)
class Peau:
    """Déformation la plus rigide possible (Sorkine, Alexa 2007)"""
    def __init__(s,al,attache,J,larg,retient=None,sens=None,bras=None):
        s.sens=sens
        s.P,s.T=maille(al); n=len(s.P); P=s.P
        e=np.vstack([s.T[:,[0,1]],s.T[:,[1,2]],s.T[:,[2,0]]]); e=np.unique(np.sort(e,1),axis=0); s.E=np.vstack([e,e[:,::-1]])
        g=np.zeros((2000,2000),np.uint8); cv2.fillPoly(g,[np.array(attache,np.int32)],1); s.fixe=g[P[:,1].astype(int).clip(0,1999),P[:,0].astype(int).clip(0,1999)]>0
        s.h=[]; pris=s.fixe.copy()
        t3,d3=seg(P,J[3],J[4]); sab=(((P-J[3])@(J[4]-J[3]))/np.dot(J[4]-J[3],J[4]-J[3])>.3)&~pris&(d3<larg[2]); s.h.append((3,np.flatnonzero(sab))); pris|=sab
        for i,(lo,hi,l) in ((2,(.45,.75,larg[1])),(1,(.35,.62,larg[0])))+(((0,bras),) if bras else ()):  # `bras` : la patte pliée est peinte avec son bras, qui suit lui aussi le squelette
            t,d=seg(P,J[i],J[i+1]); k=(t>lo)&(t<hi)&(d<l)&~pris; s.h.append((i,np.flatnonzero(k))); pris|=k
        L=np.zeros((n,n)); np.add.at(L,(s.E[:,0],s.E[:,0]),1.); np.add.at(L,(s.E[:,0],s.E[:,1]),-1.)
        s.w=np.zeros(n); s.w[s.fixe]=50
        for _,k in s.h: s.w[k]=50
        s.inv=np.linalg.inv(L+np.diag(s.w)+1e-9*np.eye(n)); s.J=J; s.retenu=None; s.corde=None; s.courbe=None
        if retient and "corde" in retient:  # arrière de cuisse tendu, de la base de la queue au jarret, quand la patte avance
            q=np.array(retient["corde"],float); A,H=q[0],q[-1]; d=np.min([seg(P,q[i],q[i+1])[1] for i in range(len(q)-1)],0); k=np.flatnonzero((d<retient["rayon"])&~pris); v=(H-A)/np.linalg.norm(H-A); e=P[k]-A
            w2=s.w.copy(); w2[k]=30; s.inv2=np.linalg.inv(L+np.diag(w2)+1e-9*np.eye(n)); s.w2=w2; s.corde=(k,A,H,v,e@v/np.linalg.norm(H-A),e@np.array([-v[1],v[0]]),retient["galbe"])
        elif retient and "courbe" in retient:  # de face : le bord quitte la croupe dans son prolongement et s'incurve jusqu'au jarret
            q=file(retient["courbe"],4); d=np.linalg.norm(P[:,None]-q[None],axis=2); i=d.argmin(1); k=np.flatnonzero((d.min(1)<retient["rayon"])&~pris); i=i[k]; tq=np.gradient(q,axis=0); tq/=np.linalg.norm(tq,axis=1)[:,None]; e=P[k]-q[i]
            w2=s.w.copy(); w2[k]=30; s.inv2=np.linalg.inv(L+np.diag(w2)+1e-9*np.eye(n)); s.w2=w2; s.courbe=(k,q,i/(len(q)-1),(e*tq[i]).sum(1),e[:,0]*-tq[i][:,1]+e[:,1]*tq[i][:,0],retient)
        elif retient:  # bord qui reste au corps quand la patte part dans un sens (croupe, poitrail)
            q=np.array(retient["ligne"],float); d=np.full(n,1e9); w=np.zeros(n)
            for i in range(len(q)-1):
                t,e=seg(P,q[i],q[i+1]); m=e<d; d[m]=e[m]; w[m]=((i+np.clip(t,0,1))/(len(q)-1))[m]
            k=np.flatnonzero((d<retient["rayon"])&~pris); s.retenu=(k,retient["suit"]*w[k]**2); w2=s.w.copy(); w2[k]=30; s.inv2=np.linalg.inv(L+np.diag(w2)+1e-9*np.eye(n)); s.w2=w2
    def pose(s,Q,sab,tronc):
        X=s.resout(Q,sab,tronc,s.w,s.inv)
        if s.corde:
            k,A,H,v,a,b,galbe=s.corde; A2=tronc(A[None])[0]; H2=s.points(X,[H])[0]; L2=np.linalg.norm(H2-A2); v2=(H2-A2)/L2; f=float(doux((v2-v)@s.sens,0,.35))
            if f<=0: return X
            c=A2+np.outer(a*L2,v2)+np.outer(b*(1-(1-galbe)*f),[-v2[1],v2[0]]); g=(f*(1-doux(a,.7,1)))[:,None]; return s.resout(Q,sab,tronc,s.w2,s.inv2,(k,X[k]*(1-g)+c*g))
        if s.courbe:
            k,q,a,el,la,g=s.courbe; A2,B2=tronc(q[[0,5]]); H2=s.points(X,q[-1:])[0]; v=(q[-1]-q[0])/np.linalg.norm(q[-1]-q[0]); D=np.linalg.norm(H2-A2); f=float(doux(((H2-A2)/D-v)@s.sens,0,g.get("course",.5)))
            if f<=0: return X
            C,T=clothoide(A2,np.arctan2(*(B2-A2)[::-1]),H2,np.arctan2(*(H2-A2)[::-1])-np.radians(g["fin"]),a)
            C=C+T*el[:,None]+np.stack([-T[:,1],T[:,0]],1)*la[:,None]; z=(f*(1-doux(a,.75,1)))[:,None]; return s.resout(Q,sab,tronc,s.w2,s.inv2,(k,X[k]*(1-z)+C*z))
        if s.retenu is None: return X
        k,suit=s.retenu; corps=tronc(s.P[k]); d=X[k]-corps; f=np.maximum(d@s.sens,0)
        return s.resout(Q,sab,tronc,s.w2,s.inv2,(k,corps+d-np.outer(f*(1-suit),s.sens)))
    def points(s,X,pts):
        """Où vont des points de la peinture, d'après la peau déformée."""
        r=[]
        for q in np.array(pts,float):
            a,b,d=(s.P[s.T[:,i]] for i in range(3)); D=(b[:,0]-a[:,0])*(d[:,1]-a[:,1])-(b[:,1]-a[:,1])*(d[:,0]-a[:,0]); u=((q[0]-a[:,0])*(d[:,1]-a[:,1])-(q[1]-a[:,1])*(d[:,0]-a[:,0]))/D; v=((b[:,0]-a[:,0])*(q[1]-a[:,1])-(b[:,1]-a[:,1])*(q[0]-a[:,0]))/D
            i=np.argmax(np.minimum(np.minimum(u,v),1-u-v)); A,B,C_=X[s.T[i]]; r.append(A+u[i]*(B-A)+v[i]*(C_-A))
        return np.array(r)
    def resout(s,Q,sab,tronc,poids,inv,retenu=None,it=14):
        P=s.P; cib=P.copy(); cib[s.fixe]=tronc(P[s.fixe])
        for i,k in s.h:
            a,b,a2,b2=s.J[i],s.J[i+1],Q[i],Q[i+1]; u=(b-a)/np.linalg.norm(b-a); v=(b2-a2)/np.linalg.norm(b2-a2); p=np.array([-u[1],u[0]]); q=np.array([-v[1],v[0]]); e=np.linalg.norm(b2-a2)/np.linalg.norm(b-a)
            if i==3 and abs(sab)<1e-6: cib[k]=P[k]+(b2-b); continue
            d=P[k]-b; cib[k]=b2+np.outer(d@u*e,v)+np.outer(d@p,q)
        if retenu: cib[retenu[0]]=retenu[1]
        E=s.E; e0=P[E[:,0]]-P[E[:,1]]; X=None; R=np.tile(np.eye(2),(len(P),1,1))
        for _ in range(it):
            r=.5*(np.einsum('nij,nj->ni',R[E[:,0]],e0)+np.einsum('nij,nj->ni',R[E[:,1]],e0)); B=poids[:,None]*cib; np.add.at(B,E[:,0],r); X=inv@B
            S=np.zeros((len(P),2,2)); np.add.at(S,E[:,0],np.einsum('ni,nj->nij',X[E[:,0]]-X[E[:,1]],e0)); an=np.arctan2(S[:,1,0]-S[:,0,1],S[:,0,0]+S[:,1,1]); R=np.stack([np.stack([np.cos(an),-np.sin(an)],-1),np.stack([np.sin(an),np.cos(an)],-1)],-2)
        return X
def tisse(im,P,T,X,dec):
    """image déformée : im prémultipliée, X sommets d'arrivée"""
    Y=X+dec; ids=np.zeros((CAN,CAN),np.int32); q=np.round(Y[T]*16).astype(np.int32)
    u,w=Y[T[:,1]]-Y[T[:,0]],Y[T[:,2]]-Y[T[:,0]]; aire=u[:,0]*w[:,1]-u[:,1]*w[:,0]  # les triangles retournés au pli passent dessous, le bas du membre passe dessus
    for i in np.lexsort((P[T].sum(1)[:,1],aire>0)): cv2.fillConvexPoly(ids,q[i],int(i)+1,cv2.LINE_8,4)
    y,x=np.nonzero(ids); t=ids[y,x]-1; A,B,D=Y[T[:,0]],Y[T[:,1]],Y[T[:,2]]; a,b,d=P[T[:,0]],P[T[:,1]],P[T[:,2]]
    M=np.stack([B-A,D-A],-1); I=np.linalg.inv(M+1e-9*np.eye(2)); W=np.stack([b-a,d-a],-1)@I; p=np.stack([x,y],1); s=np.einsum('nij,nj->ni',W[t],p-A[t])+a[t]
    mx=np.full((CAN,CAN),-9,np.float32); my=mx.copy(); mx[y,x]=s[:,0]; my[y,x]=s[:,1]
    return cv2.remap(im,mx,my,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)


_M,_U={},{}
def monde(u,v):
    if v in _M: return _M[v]
    c,C=u.vues[v],u.allure; F={}
    for n in c["ordre"]:
        a=np.load(u.couche(v,n)).astype(np.float32)/255
        if n in c.get("sans_trait",{}):  # haut de patte sans son trait, montré seulement devant le corps
            z=poly(a.shape[:2],c["sans_trait"][n])>.5; m=((a[...,:3].sum(2)<1.2)|(a[...,3]<.98))&z; m=(cv2.dilate(m.astype(np.uint8),np.ones((5,5),np.uint8))>0)&z; k=proche(a,(a[...,3]>.98)&(cv2.dilate(m.astype(np.uint8),np.ones((15,15),np.uint8))==0)); w=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.2)[...,None]; q=a.copy(); q[...,:3]=a[...,:3]*(1-w)+cv2.GaussianBlur(k[...,:3],(0,0),2)*w; q[...,:3]*=q[...,3:]; F[n+"_nu"]=q
        a[...,:3]*=a[...,3:]; F[n]=a
    sens=lambda n:np.array(c["camera"]["F"])/np.linalg.norm(c["camera"]["F"])*(1 if n.startswith("arriere") else -1)
    pe={n:Peau(F[n][...,3],c["attache"][n],np.array(c["os"][n],float),C["largeurs"],c.get("retient",{}).get(n),sens(n)) for n in c["os"]}
    for n,d in c.get("pliee",{}).items():
        a=np.load(u.couche(v,n+"_pliee")).astype(np.float32)/255; a[...,:3]*=a[...,3:]; F[n+"_pliee"]=(a,Peau(a[...,3],[[0,0],[1,0],[1,1]],np.array(d["os"],float),C["largeurs"],bras=d["bras"]))
    _M[v]=(F,pe,{n:Patte(u,v,n) for n in c["os"]},{n:maille(F[n][...,3],40) for n in c["ordre"] if n not in c["os"]}); return _M[v]
def part_pliee(d,f):
    """Part de la patte peinte coude plié à la pose f : `poses` donne la première et la dernière, `fondu` la durée de chaque bascule, en poses."""
    a,b=d["poses"]; x,l,e=(f-a)%N,(b-a)%N,d["fondu"]; return float(doux(x,0,e)*(1-doux(x,l-e,l))) if x<l else 0.
def vers_pliee(p,X,p2,X2,reperes,w):
    """Passage de forme entre les deux peintures de la patte : leurs contours sont tirés vers la même position, aux `reperes` (mêmes points sur l'une et sur l'autre). Un simple fondu laisserait un double trait."""
    A,B=p.points(X,reperes[0]),p2.points(X2,reperes[1]); M=A*(1-w)+B*w
    def tire(X,L): k=1/(((X[:,None]-L[None])**2).sum(2)+9)**1.5; return X+(k@(M-L))/k.sum(1)[:,None]
    return tire(X,A),tire(X2,B)
def fond_pelage(a,b,w,corps):
    """Un seul contour à la fois, celui de la peinture dominante : seul le pelage passe d'une couleur à l'autre. Hors de ce contour, l'autre peinture ne paraît que devant le corps."""
    if w>=1: return b
    if w>=.5: a,b,w=b,a,1-w
    encre=lambda i:cv2.dilate(((i[...,:3].sum(2)<.45*i[...,3])|(i[...,3]<.98)).astype(np.uint8),np.ones((5,5),np.uint8)).astype(np.float32)
    m=(w*cv2.GaussianBlur((1-encre(a))*(1-encre(b)),(0,0),1.2))[...,None]
    return (a*(1-m)+b*m+b*(1-a[...,3:])*min(1,2*w)*corps).astype(np.float32)
def une(a):
    ide,sortie,v,f=a; u=_U.setdefault(ide,None) or Unite(ide); _U[ide]=u; F,pe,pa,ma=monde(u,v); c,C=u.vues[v],u.allure; t=(f-1)/N; tr=corps(u,v,t); dec=np.array([CAN/2,SOL])-np.array(c["camera"]["centre"]); out=np.zeros((CAN,CAN,4),np.float32); inf={}
    def tourne(P,piv,an,dy=0): ca,sa=np.cos(an),np.sin(an); return tr(np.array(piv,float)[None])+(P-piv)@np.array([[ca,sa],[-sa,ca]])+np.array([0,dy])
    pose={}; dans=None  # intérieur du tronc, hors des cuisses
    for n in pe: Q,sab,app=pa[n].pose(t,tr); pose[n]=(Q,sab,app,pe[n].pose(Q,sab,tr))
    for n in c["ordre"]:
        if n in pe:
            Q,sab,app,X=pose[n]; plie=part_pliee(c["pliee"][n],f) if n in c.get("pliee",{}) else 0.
            if plie: seconde,peau=F[n+"_pliee"]; X,Y=vers_pliee(pe[n],X,peau,peau.pose(Q,sab,tr),c["pliee"][n]["reperes"],plie)
            im=tisse(F[n],pe[n].P,pe[n].T,X,dec); nu=n+"_nu" in F
            if C.get("comble"):  # pli de l'articulation : la peau repliée laisse des dents de scie, l'encre les ferme
                k=C["comble"]; al=im[...,3]; w=np.zeros((CAN,CAN),np.uint8)
                for q in Q[1:4]: cv2.circle(w,tuple(int(x) for x in np.round(np.asarray(q)+dec)),75,1,-1)
                m=(cv2.morphologyEx(al,cv2.MORPH_CLOSE,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(k,k)))-al)*w; m=m[...,None]; im=im+np.dstack([m*ENCRE[i]/255 for i in range(3)]+[m]).astype(np.float32)
            if c.get("jours"):  # jour minuscule enfermé entre deux touffes repliées : de l'encre, pas du décor ; après le comblement, qui peut en refermer un
                k,l,st,_=cv2.connectedComponentsWithStats((im[...,3]<.6).astype(np.uint8),connectivity=4); m=ED7(np.isin(l,[i for i in range(1,k) if st[i,4]<c["jours"]])); m=m[...,None]*(1-im[...,3:]); im=im+np.dstack([m*ENCRE[i]/255 for i in range(3)]+[m]).astype(np.float32)
            if nu: m=(cv2.GaussianBlur(dans,(0,0),4)*(im[...,3]>0))[...,None].astype(np.float32); im=im*(1-m)+tisse(F[n+"_nu"],pe[n].P,pe[n].T,X,dec)*m
            elif "sans_trait" in c and n.startswith("arriere"): dans=dans*(1-im[...,3]) if dans is not None else None
            vif=c.get("contour_vivant",{}).get(n,[])
            if vif:  # points vides laissés par la peau repliée
                al=im[...,3]; m=(cv2.morphologyEx(al,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))>.98)&(al<.98); im[m]=proche(im,al>.98)[m]
            for q in vif:
                L=pe[n].points(X,file(q["ligne"],3)); z=np.exp(-.5*(np.arange(-12,13)/(q["lisse"]/3))**2); z/=z.sum(); L=np.stack([np.convolve(np.pad(L[:,i],12,mode="reflect",reflect_type="odd"),z,"valid") for i in (0,1)],1)
                if "ajuste" in q: z=np.linspace(0,1,len(L)); p=np.r_[9,np.ones(len(L)-2),9]; L=np.stack([np.polyval(np.polyfit(z,L[:,i],q["ajuste"],w=p),z) for i in (0,1)],1)  # courbe simple, de ce degré : la peau qui se plisse n'y fait pas d'encoche
                if "efface" in q:  # la peau tirée hors du contour redessiné disparaît : (longueur du trait concernée, largeur, côté)
                    k=max(2,int(len(L)*q["efface"][0])); g=np.gradient(L[:k],axis=0); g/=np.linalg.norm(g,axis=1)[:,None]; g=np.stack([-g[:,1],g[:,0]],1)*q["efface"][2]; w=np.zeros((CAN,CAN),np.uint8); cv2.fillPoly(w,[np.round((np.vstack([L[:k],(L[:k]+g*q["efface"][1])[::-1]])+dec)*16).astype(np.int32)],255,cv2.LINE_AA,4); im=im*(1-w[...,None]/255.).astype(np.float32)
                m=(effile((CAN,CAN),L[::-1]+dec,q["l"],q["pointe"]) if "pointe" in q else trait((CAN,CAN),L+dec,q["l"]))[...,None].astype(np.float32); im=im*(1-m)+np.dstack([m*q.get("encre",ENCRE)[i]/255 for i in range(3)]+[m])
            if plie: im=fond_pelage(im,tisse(seconde,peau.P,peau.T,Y,dec),plie,out[...,3:])
            inf[n]=(Q.tolist(),bool(app),float(pa[n].tendu))
        else:
            P,T=ma[n]; o=2*np.pi*t
            if n=="cou": g=C["cou"]; k=np.cos(2*np.pi*(g["cycles"]*t-g["phase"])); X=tourne(P,np.array(c["cou"]["pivot"],float),np.radians(g["hoche"]*k),g["leve"]*k)+np.array(c["camera"]["F"])*g["avance"]*np.sin(2*np.pi*(g["cycles"]*t-g["phase"]))
            elif n=="cornes": X=tr(P,c["cornes"]["racine"])
            elif n=="tronc" or ("dessous_source" in c and not (n=="queue" and "queue" in c)): X=tr(P)  # avec un dessous, la tête bouge par « souple » ; la queue, seulement si elle a son pivot
            elif n=="tete": g=C["tete"]; X=tourne(P,c["tete"]["pivot"],np.radians(g["hoche"]*np.sin(2*o-2*np.pi*g["retard"])),g["bas"]*np.cos(2*o-2*np.pi*g["retard"]))
            else: g=C["queue"]; piv=np.array(c["queue"]["pivot"],float); r=np.linalg.norm(P-piv,axis=1)/150; an=np.radians(g["balance"]*np.sin(o-1.1*r)+g["saut"]*np.sin(2*o-1.3*r-g.get("retard",1)))*(np.sign(c["camera"]["F"][0]) if u.releve else 1); d=P-piv; X=tr(piv[None])+np.stack([d[:,0]*np.cos(an)-d[:,1]*np.sin(an),d[:,0]*np.sin(an)+d[:,1]*np.cos(an)],1)
            im=tisse(F[n],P,T,X,dec)
            if n=="tronc":
                if "sans_trait" in c: dans=cv2.erode(im[...,3],cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(17,17)))
                for m,q in c.get("derriere_contour",{}).items():  # rien du tronc ne dépasse derrière la cuisse proche
                    g=np.zeros((CAN,CAN),np.uint8); L=np.vstack([pe[m].points(pose[m][3],q["contour"]),tr(np.array(q["dehors"],float))]); cv2.fillPoly(g,[np.round((L+dec)*16).astype(np.int32)],255,cv2.LINE_AA,4); im=im*(1-g[...,None]/255.).astype(np.float32)
        out=im+out*(1-im[...,3:])
    n,l,st,_=cv2.connectedComponentsWithStats((out[...,3]>.35).astype(np.uint8)); out[ED7(np.isin(l,[i for i in range(1,n) if st[i,4]<400]))]=0  # poussières détachées
    o=cv2.resize(out,(RES,RES),interpolation=cv2.INTER_AREA); al=o[...,3:]; o[...,:3]=np.divide(o[...,:3],al,out=np.zeros_like(o[...,:3]),where=al>1e-4)
    d=u.travail/sortie/v; d.mkdir(parents=True,exist_ok=True); Image.fromarray(np.clip(o*255,0,255).round().astype(np.uint8)).save(d/f"image_{f:02d}.png"); return f,inf


# --- planches de contrôle et commandes
def colle(fond, im, x, y):
    fond.paste(im, (x, y), im)


def montre_zones(u):
    for v in u.vues:
        a = u.peinture(v)
        n, lab, st = aplats(a)
        col = np.random.default_rng(4).integers(70, 255, (n, 3)).astype(np.uint8)
        col[0] = 0
        im = col[lab]
        im[a[..., 3] <= 128] = FOND
        o = Image.fromarray(im)
        d = ImageDraw.Draw(o)
        for i in range(1, n):
            if st[i, 4] > 250:
                y, x = divmod(int(cv2.distanceTransform((lab == i).astype(np.uint8), cv2.DIST_L2, 3).argmax()), lab.shape[1])
                d.text((x - 6, y - 6), str(i), fill=(0, 0, 0), stroke_width=2, stroke_fill=(255, 255, 255))
        o.save(u.travail / f"zones_{v}.png")


def loupe(u, v, x0, y0, x1, y1, k):
    im = Image.fromarray(u.peinture(v))
    b = Image.new("RGBA", im.size, FOND + (255,))
    b.alpha_composite(im)
    b = b.convert("RGB").crop((x0, y0, x1, y1)).resize((int((x1 - x0) * k), int((y1 - y0) * k)), Image.LANCZOS)
    d = ImageDraw.Draw(b)
    for x in range(-(-x0 // 50) * 50, x1, 50):
        d.line(((x - x0) * k, 0, (x - x0) * k, b.height), fill=(255, 255, 255))
        d.text(((x - x0) * k + 2, 1), str(x), fill=(255, 255, 0), stroke_width=1, stroke_fill=(0, 0, 0))
    for y in range(-(-y0 // 50) * 50, y1, 50):
        d.line((0, (y - y0) * k, b.width, (y - y0) * k), fill=(255, 255, 255))
        d.text((1, (y - y0) * k + 1), str(y), fill=(255, 255, 0), stroke_width=1, stroke_fill=(0, 0, 0))
    b.save(u.travail / f"loupe_{v}.png")


def decoupe_vue(a):
    ide, v = a
    u = Unite(ide)
    F, ordre, brute = decoupe(u, v), u.vues[v]["ordre"], Image.fromarray(u.peinture(v))
    F = {n: Image.fromarray(np.clip(F[n], 0, 255).round().astype(np.uint8)) for n in ordre}
    pleine = Image.new("RGBA", brute.size, FOND + (255,))
    o = Image.new("RGB", (4 * 480, 2 * 320), FOND)
    for i, n in enumerate(ordre):
        t = F[n].resize((480, 320), Image.LANCZOS)
        colle(o, t, i % 4 * 480, i // 4 * 320)
        ImageDraw.Draw(o).text((i % 4 * 480 + 5, i // 4 * 320 + 5), n, fill=(255, 255, 0))
        pleine.alpha_composite(F[n])
    o.paste(pleine.convert("RGB").resize((480, 320), Image.LANCZOS), (3 * 480, 320))
    o.save(u.travail / f"couches_{v}.png")
    temoin = Image.new("RGBA", brute.size, FOND + (255,))
    temoin.alpha_composite(brute)
    e = np.abs(np.array(pleine).astype(int) - np.array(temoin)).max(-1)
    return v, int((e > 24).sum())


def planche(a):
    """Les 48 poses, à l'endroit : 1 à 24 puis 25 à 48, et le dessin d'origine en tête de chaque planche."""
    ide, sortie, v, debut = a
    u = Unite(ide)
    k = 320
    o = Image.new("RGB", (6 * k, 4 * k), FOND)
    d = ImageDraw.Draw(o)
    for i in range(24):
        im = Image.open(u.travail / sortie / v / f"image_{debut + i:02d}.png").convert("RGBa").resize((k, k), Image.LANCZOS).convert("RGBA")
        colle(o, im.transpose(Image.FLIP_LEFT_RIGHT) if v in c.BASE else im, i % 6 * k, i // 6 * k)
        d.text((i % 6 * k + 4, i // 6 * k + 3), str(debut + i), fill=(255, 255, 0))
    o.save(u.travail / sortie / f"poses_{v}_{debut:02d}.png")


def foulee(u, v):
    """Avancée horizontale à l'écran pendant un cycle, en pixels de peinture."""
    if u.releve:
        return u.releve["pas"] * .8944
    return 2 * u.allure["demi_pas"] * u.vues[v]["camera"]["F"][0] / u.allure["appui"]


def disposition(u):
    """Place des vues dans le film : les dos en haut, les faces en bas, chacune du côté où elle regarde."""
    if len(u.vues) == 4:
        return {"nw": (0, 0), "ne": (0, 1), "sw": (1, 0), "se": (1, 1)}
    return {v: (0, j) for j, v in enumerate(u.vues)}


def image_film(a):
    ide, sortie, f, cyc, T = a
    u = Unite(ide)
    K = T / CAN
    pts = np.random.default_rng(1).uniform(-400, 400, (60, 2))
    place = disposition(u)
    F = np.zeros((T * (1 + max(i for i, _ in place.values())), T * (1 + max(j for _, j in place.values())), 3), np.uint8)
    F[:] = (140, 150, 120)
    for v, (i, j) in place.items():
        z = np.ascontiguousarray(F[T * i:T * i + T, T * j:T * j + T])
        s, sens = (1 if u.vues[v]["camera"]["F"][1] > 0 else -1), (-1 if v in c.BASE else 1)
        for px, py in pts:
            x = (px - cyc * foulee(u, v) * K + 400) % 800 - 400
            cv2.ellipse(z, (int(sens * x + T / 2), int(SOL * K + py * .5 + x * .5 * s)), (8, 4), 0, 0, 360, (112, 123, 95), -1, cv2.LINE_AA)
        im = Image.open(u.travail / sortie / v / f"image_{f:02d}.png").convert("RGBa").resize((T, T), Image.LANCZOS)
        A = np.array(im.transpose(Image.FLIP_LEFT_RIGHT) if sens < 0 else im).astype(np.float32)
        F[T * i:T * i + T, T * j:T * j + T] = np.clip(z * (1 - A[..., 3:] / 255) + A[..., 2::-1], 0, 255)
    return F


def film(u, sortie, T=600):
    par_px = u.cfg["hauteur_jeu"] / u.cfg["hauteur_peinture"]  # pixels du jeu par pixel de peinture
    rythme = 1.5 * u.cfg["vitesse"] * c_pente() / (np.mean([foulee(u, v) for v in u.vues]) * par_px)
    print("cycles par seconde à ×1,5 :", round(rythme, 2))
    t, L = 0, []
    for n, k in ((150, 1), (180, .3)):
        for _ in range(n):
            L.append((u.ide, sortie, int(round(t * N)) % N + 1, t, T))
            t += rythme / 60 * k
    w = cv2.VideoWriter(str(u.travail / sortie / "trot.webm"), cv2.VideoWriter_fourcc(*"VP80"), 60, image_film(L[0]).shape[1::-1])
    with Pool(10) as p:
        for F in p.imap(image_film, L, chunksize=6):
            w.write(F)
    w.release()


def planche_jeu(a):
    """Une direction : 48 cases à l'endroit (moins avec `une_sur`). Les phases suivent le nom des pattes : la même patte se pose à la même image dans les quatre vues."""
    ide, sortie, v = a
    u = Unite(ide)
    k = u.cfg["allure"].get("une_sur", 1)
    A = Image.new("RGBA", (CASE * (N // k), CASE))
    for i in range(N // k):
        im = Image.open(u.travail / sortie / v / f"image_{i * k + 1:02d}.png").convert("RGBa").resize((CASE, CASE), Image.LANCZOS).convert("RGBA")
        A.paste(im.transpose(Image.FLIP_LEFT_RIGHT) if v in c.BASE else im, (CASE * i, 0))
    A.save(c.dossier(ide, u.travail / sortie, "planches") / f"walk_{v}.png", optimize=True)
    return (np.asarray(A)[..., 3] > 16).reshape(CASE, N // k, CASE).any(1)


def jeu(u, sortie):
    """Planches et animation.json, au format de design/Format_animations.md, pour `unite.py installer ID --sortie quadrupede/SORTIE`."""
    with Pool(4) as p:
        ys, xs = np.nonzero(np.any(p.map(planche_jeu, [(u.ide, sortie, v) for v in c.VUES]), axis=0))
    affiche = round(u.cfg["hauteur_jeu"] / u.cfg["echelle_jeu"] * CAN / u.cfg["hauteur_peinture"], 2)  # le jeu réduit ensuite l'unité et sa foulée
    pas = round(float(np.mean([foulee(u, v) for v in c.VUES])) / c_pente() * affiche / CAN, 3)
    ecarts = [round(foulee(u, v) / c_pente() * affiche / CAN / pas, 3) for v in c.VUES]
    n = N // u.cfg["allure"].get("une_sur", 1)  # posture de passage, vue quelques images seulement : une pose sur deux suffit
    x0, y0, l, h, g = 0, 0, CASE, CASE, u.travail / sortie / "planches"
    if u.cfg.get("case_serree"):  # unité à plusieurs jeux de planches : sans le vide autour du corps, la mémoire vidéo est divisée par deux
        m = 6  # vide gardé : les niveaux réduits ne mêlent pas deux poses voisines
        x0, y0 = max(0, int(xs.min()) - m), max(0, int(ys.min()) - m)
        l, h = min(CASE, int(xs.max()) + 1 + m) - x0, min(CASE, int(ys.max()) + 1 + m) - y0
        for v in c.VUES:
            A = np.asarray(Image.open(g / f"walk_{v}.png")).reshape(CASE, n, CASE, 4)[y0:y0 + h, :, x0:x0 + l]
            Image.fromarray(A.reshape(h, n * l, 4)).save(g / f"walk_{v}.png", optimize=True)
        affiche = round(affiche * h / CASE, 3)
    marche = lambda v: {"file": f"walk_{v}.png", "frames": n, "frame_size": [l, h], "mode": "distance", "stride": pas}
    (g / "animation.json").write_text(json.dumps({
        "version": 1, "id": u.ide, "display_height": affiche, "foot": [CASE / 2 - x0, round(SOL * CASE / CAN - y0, 1)], "facing": "right", "directions": "four",
        "body": [int(xs.min()) - x0, int(ys.min()) - y0, int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)],  # corps dans toutes les poses : zone de survol
        "animations": {"walk": marche("se"), **{f"walk_{v}": marche(v) for v in c.VUES}}}, indent=2), encoding="utf-8", newline="\n")
    print("PLANCHES display_height", affiche, "foulée", pas, "case", (l, h), "écart de foulée entre vues", ecarts)


def c_pente():
    return np.cos(np.arctan(.5))  # part horizontale d'un pas le long d'un chemin isométrique


if __name__ == "__main__":
    cmd, u, reste = sys.argv[1], Unite(sys.argv[2]), sys.argv[3:]
    cv2.setNumThreads(1)
    if cmd == "zones":
        montre_zones(u)
    elif cmd == "loupe":
        loupe(u, reste[0], *map(int, reste[1:5]), float(reste[5]))
    elif cmd == "decoupe":
        with Pool(len(u.vues)) as p:
            for v, n in p.map(decoupe_vue, [(u.ide, v) for v in u.vues]):
                print(v, "pixels différents de la peinture au repos :", n)
    elif cmd == "anime":
        vues = reste[1].split(",") if len(reste) > 1 else list(u.vues)
        poses = [int(x) for x in reste[2].split(",")] if len(reste) > 2 else range(1, N + 1)
        tendu = {}
        n = min(14, len(vues) * len(poses))
        with Pool(n) as p:  # poses voisines ensemble : un processus ne prépare guère plus d'une vue
            for _, inf in p.map(une, [(u.ide, reste[0], v, f) for v in vues for f in poses], chunksize=max(1, len(vues) * len(poses) // n)):
                for n, (_, _, d) in inf.items():
                    tendu[n] = max(tendu.get(n, 0), round(d, 3))
        print("extension maximale des pattes (1 = tendue) :", tendu)
    elif cmd == "planche":
        with Pool(4) as p:
            p.map(planche, [(u.ide, reste[0], v, d) for v in u.vues for d in (1, 25)])
    elif cmd == "film":
        film(u, reste[0])
    elif cmd == "jeu":
        jeu(u, reste[0])
