extends "../faciles_horde/marges.gd"
## Unités de boutique de la Fureur : marge (PV de forteresse restants, en %, 0 si défaite) d'une armée, avec un facteur sur les dégâts propres de l'unité (impact, rebonds, brûlure, spécialisations).
## Même partie que `marges.gd`. Se lance sur la copie d'essai de `copie.py`, qui lit `Model.essai`. JOBS="mission:tirage:facteur,…" et CONFIGS="arbre:ordre;…" (lettres de `UNITS`).
## Sortie : « G mission tirage configuration facteur marge » ; facteur en millièmes, -1 quand l'ordre d'achat est refusé faute d'or.
const UNITS: Dictionary = {"t":8,"w":16,"j":17,"l":18,"p":20,"c":26,"d":27,"M":28,"s":29,"T":34,"A":35,"P":41,"B":43,"V":45,"g":9,"k":19,"b":21,"m":33}
func _initialize() -> void:
	OS.set_environment("POLICY","")
	var hard: bool = OS.get_environment("HARD") == "1"
	if hard: OS.set_environment("POLICY","refwise")
	for job in OS.get_environment("JOBS").split(",",false):
		var j: PackedStringArray = job.split(":")
		for config in OS.get_environment("CONFIGS").split(";",false):
			var p: PackedStringArray = config.split(":");var types: Array = []
			for c in p[1]: types.append(UNITS[c] if UNITS.has(c) else 3+int(c))
			Model.essai = {}
			for type in types:
				if type > 5: Model.essai[type] = float(j[2])/1000.0
			print("G %s %s %s %s %.1f" % [j[0],j[1],config,j[2],margin(int(j[0]),int(p[0]),types,Model.MetaTalents.Expanded.RULES_CURRENT,int(j[1]),"100",hard)])
	quit()
