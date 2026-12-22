from compose import *
P = {p: piece("ne", p) for p in ("tete", "buste", "jupe", "bras.R", "avant.R", "main.R", "arme", "bras.L", "avant.L", "main.L")}
H, L = P["tete"].shape[:2]
Y, X = np.mgrid[:H, :L]
B = P["buste"].copy()
ceinture = Y > np.interp(X, [165, 200, 240, 285], [255, 266, 269, 262])
haut = (B[..., 3] > 0) & ~ceinture
B[..., :3] = np.where(haut[..., None], tissu(B, haut), B[..., :3])
col, dans, noir = bande([(276, 128), (250, 170), (215, 222), (180, 276)], 11.5, texture_sangle(None), H, L)
f = ~ceinture[..., None]
B[..., :3] = np.where(f, B[..., :3] * (1 - noir[..., None]) + ENC * noir[..., None], B[..., :3])
B[..., :3] = np.where(f, B[..., :3] * (1 - dans[..., None]) + col * dans[..., None], B[..., :3])
r = np.hypot(X - 245, Y - 179)  # rivet repris de la peinture
riv = c.lire(c.source(U, "peinture_ne.png")).astype(np.float32); riv = bouge(riv, 245 - 191, 179 - 175)
k = np.clip(8.5 - r, 0, 1)[..., None]; B[..., :3] = B[..., :3] * (1 - k) + riv[..., :3] * k
# bras droit, lointain : son épaule là où Codex a peint l'épaule lointaine du dos (138, 174), entière et visible
dx, dy = -213, -13
R_ = lambda p: bouge(P[p], dx, dy, True)
B = trait_courbe(B, X, Y, [165, 200, 240, 285], [255, 266, 269, 262], sauf=(X < 166) | (X > 284))
ax, ay = -238, -2
G_ = lambda p: bouge(P[p], ax, ay, True)
# épaule proche : le deltoïde de l'autre bras, entier dans la peinture, posé sur le bras pendant
G = G_("bras.L"); E = P["bras.R"].copy()
E[..., 3] *= np.clip((206 + .12 * (X - 262) - Y) / 5 + .5, 0, 1) * (X < 338)
k = E[..., 3:] / 255; k = np.dstack([k] * 3)
G[..., 3] = np.where((Y < 190) & (E[..., 3] < 128), 0, G[..., 3])
G = np.dstack([G[..., :3] * (1 - k) + E[..., :3] * k, np.maximum(G[..., 3], E[..., 3])])
# creux entre l'épaule et le bras
m = c.morpho(G[..., 3] > 127, "close", 31); G[..., :3] = np.where((G[..., 3] > 127)[..., None], G[..., :3], c.prolonge(G[..., :3], G[..., 3] > 200)); G[..., 3] = np.maximum(G[..., 3], c.flou(m, 1.) * 255)
couches = [("bras.L", arrondi(bouge(P["bras.R"], dx - 2, dy, True), 10, 9)), ("arme", R_("arme")), ("main.L", R_("main.R")), ("avant.L", R_("avant.R")), ("jupe", P["jupe"]), ("buste", B), ("tete", P["tete"]),
           ("main.R", G_("main.L")), ("bras.R", G), ("avant.R", G_("avant.L"))]
out, ide = ecrit("nw", couches, {"contour": 6.4, "interieur": 5.2}, (H, L))
for q in ("jupe", "tete"): out = intacte(out, ide, "ne", q, H, L)
im, carte = range_("nw", out, ide, "ne", L)
manche = bouge(np.dstack([(c.carte_vers_pieces(c.lire(c.source(U, "pieces_ne.png")))[1] * 255.)] * 4), dx, dy, True)[..., 3] > 127
carte[manche & (ide == c.NOMS.index("arme") + 1)] = (*c.PIECES["manche"], 255)
c.ecrire(c.dossier(U, "compose") / "peinture_nw.png", im[:, ::-1]); c.ecrire(c.dossier(U, "compose") / "pieces_nw.png", carte[:, ::-1])
voir("nw", "peinture_ne.png", np.clip(im, 0, 255).astype(np.uint8), (30, 0, 2 * L, 512))
