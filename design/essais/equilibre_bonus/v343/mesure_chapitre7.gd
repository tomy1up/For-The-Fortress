extends "res://tools/faction_study.gd"
## Mesure du chapitre 7 (v0.343) : mêmes parties que `faction_study.gd`, mais les tirages demandés sont joués dans un seul lancement de Godot.
## CONDITION=premiere (Normal, première carte : cible MAJ-79), avisee (Normal, joueur avisé), six (Normal, première carte, six défenseurs), heroique (Héroïque, joueur avisé : cible MAJ-117).
## Sortie : « M condition mission faction tirage arbre composition résultat PV PV_max ». `R` au lieu de `M` : armée de référence des tests.
const SETTINGS := {"premiere":["","",""],"avisee":["refwise","",""],"six":["","1",""],"heroique":["refwise","","1"]}

func _initialize() -> void:
	var condition: String = OS.get_environment("CONDITION")
	var setting: Array = SETTINGS[condition]
	OS.set_environment("POLICY",setting[0]);OS.set_environment("SIX",setting[1]);OS.set_environment("HEROIC",setting[2])
	var mission: int = int(OS.get_environment("MISSION"));var faction: int = int(OS.get_environment("FACTION"))
	var base: int = 0 if faction == 0 else 3
	for seed_value in range(int(OS.get_environment("SEED_FROM")),int(OS.get_environment("SEED_TO"))+1):
		OS.set_environment("SEED",str(seed_value))
		var tree_ref: int = Talents.coordinates(Reference.first_talent(faction,mission)).x
		var o: Dictionary = play(mission,faction,tree_ref,Reference.types(faction,mission))
		print("R %s %d %d %d %d ref %s %d %d" % [condition,mission,faction,seed_value,tree_ref,o.result,o.hp,o.max])
		for tree in range(3):
			for a in range(3):
				for b in range(a,3):
					for c in range(b,3):
						o = play(mission,faction,tree,[base+a,base+b,base+c])
						print("M %s %d %d %d %d %d%d%d %s %d %d" % [condition,mission,faction,seed_value,tree,a,b,c,o.result,o.hp,o.max])
	quit()
