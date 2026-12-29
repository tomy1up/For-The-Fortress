extends SceneTree
const View=preload("res://scripts/valley_view.gd")
const Maps=preload("res://scripts/map_definition.gd")
const Catalogue=preload("res://scripts/campaign_catalogue.gd")
var OUT=ProjectSettings.globalize_path("res://../../qaMondes/")
func _initialize():
 var all=[]
 for n in range(1,201):
  var m=Maps.for_id(Catalogue.definition(n).map_id)
  var row={"id":m.id,"title":Catalogue.definition(n).title,"n":n,"path":[],"slots":[],"trees":[]}
  for route in View.routes_for(m):
   for p in route.path_points:row.path.append([p.x,p.y])
   row.path.append(null)
  for p in m.slots:row.slots.append([p.x,p.y])
  for p in m.trees:row.trees.append([p.x,p.y])
  for prop in View.scenery_for(m):row.trees.append([prop.point.x,prop.point.y])
  all.append(row)
 var f=FileAccess.open(OUT+"maps.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(all));f.close();quit()
