extends SceneTree
## Pins, rochers et buissons que le jeu pourrait poser sur chaque carte propre, vides du plateau mis à part : `brancher_missions_uniques.py` garde du sol dessous.
## Sortie : « DECOR carte [[u, v], …] ».
const View = preload("res://scripts/valley_view.gd")
func _initialize() -> void:
	for id in View.Model.Maps.Unique.BOARDS:
		print("DECOR %s %s" % [id,JSON.stringify(View.scenery_for(View.Model.Maps.for_id(id),true).map(func(item: Dictionary) -> Array: return [item.point.x,item.point.y]))])
	quit()
