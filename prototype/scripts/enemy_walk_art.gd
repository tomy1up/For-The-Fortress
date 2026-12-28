extends RefCounted
## Distance et direction à l'écran d'un ennemi sur son chemin. Affichage seulement : aucune règle de combat.

static func path_motion(distance: float,points: Array[Vector2],axis: Vector2=Vector2(27,13.5)) -> Dictionary:
	var remaining: float=maxf(0.0,distance);var projected:=0.0;var direction:=Vector2.RIGHT
	for index in range(points.size()-1):
		var delta: Vector2=points[index+1]-points[index]
		var length: float=delta.length()
		if length<=0: continue
		var screen:=Vector2((delta.x-delta.y)*axis.x,(delta.x+delta.y)*axis.y)
		direction=screen.normalized()
		if remaining<length-0.000000001:
			projected+=screen.length()*remaining/length
			return {"travel":projected,"direction":direction}
		projected+=screen.length();remaining-=length
	return {"travel":projected,"direction":direction}
