extends Node2D
## Plateau en relief d'un biome (demande du porteur, 27 décembre 2026 ; design/Decors_biomes.md), assemblé par le jeu à partir des dessins de Codex et de la
## liste de cases de la carte. Reprend la recette de design/essais/decors_biomes/gue/build.cjs : mêmes volumes, mêmes teintes, dalles centrées sur les entiers.
## Le plateau est peint une seule fois, au double de sa taille, quand la carte change ; ensuite le jeu n'affiche que cette image.
const DecorArt = preload("res://scripts/decor_art.gd")
const SCREEN := Rect2(0,0,1280,800)
const DETAIL := 2.0
const BAKED := Rect2(310,100,940,582) # partie de l'écran que le plateau peut couvrir
const MIST := Vector2(926,1330) # au double de la taille du jeu, comme les volumes
const DEPTH := 325.0 # hauteur des parois, en pixels du jeu ; la brume les efface avant

const SHADER := """shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D top_art : repeat_enable, filter_linear_mipmap;
uniform sampler2D wall_art : repeat_enable, filter_linear_mipmap;
uniform vec3 top_gain; uniform vec3 top_offset; uniform vec3 top_stone;
uniform vec3 wall_gain; uniform vec3 wall_offset;
uniform vec4 niche; // milieu et demi-axes de l'ombre derrière la sculpture
uniform vec2 mist; // hauteurs où la brume commence et finit
uniform vec2 niche_span; // paroi de la sculpture, de gauche à droite
varying vec4 kind; varying vec2 place;
void vertex() { kind = COLOR; place = VERTEX; }
void fragment() {
	float shade = kind.r;
	if (kind.g < 0.4) {
		vec2 away = abs(UV-floor(UV+0.5));
		float edge = 0.5-max(away.x,away.y);
		float light = (kind.g > 0.1 ? 0.69 : 1.0)*(0.93+0.115*shade+(edge < 0.023 ? -0.15 : edge < 0.055 ? 0.055 : 0.0));
		COLOR = vec4((texture(top_art,UV*85.0/900.0).rgb*top_gain+top_offset+(shade < 0.15 ? top_stone : vec3(0.0)))*light,1.0);
	} else {
		float depth = UV.y;
		float light = (kind.g > 0.6 ? 1.02 : 0.74)*(0.92+0.08*shade);
		if (kind.g > 0.9) light = 0.64+0.15*smoothstep(niche_span.y-37.0,niche_span.y,place.x)+0.15*(1.0-smoothstep(niche_span.x,niche_span.x+28.0,place.x));
		light *= (1.0-0.46*smoothstep(0.0,460.0,depth))*(depth < 6.0 ? 0.54 : 1.0);
		if (kind.g > 0.9) {
			vec2 off = (place-niche.xy)/niche.zw;
			light *= (1.0-0.42*smoothstep(0.0,1.0,(1.0-dot(off,off))*2.0))*(depth > 32.0 && depth < 40.0 ? 0.49 : depth >= 40.0 && depth <= 44.0 ? 1.38 : 1.0);
		}
		float veil = (1.0-smoothstep(mist.x,mist.y,place.y))*(1.0-smoothstep(270.0,625.0,depth));
		COLOR = vec4((texture(wall_art,UV/660.0).rgb*light*wall_gain+wall_offset)*veil,veil);
	}
}"""

var detail: float = DETAIL # pixels peints par pixel du jeu : moins dans une miniature, qui réduit le plateau
var mist_end: float = MIST.y # une miniature finit plus haut, au bas de son cadre
var with_backdrop: bool = true
var shown: Dictionary = {} # terrain affiché (`DecorArt.terrain`), vide sans plateau peint
var _painted: Array = [] # carte, finesse et brume du plateau peint
var _shader: Shader
var _studio: SubViewport
var _easel: Node2D
var _sheet: Node2D
var _layers: Array[Node2D] = []

func _init() -> void:
	visible = false
	show_behind_parent = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

## Prépare le plateau de la carte ; faux quand son biome n'a pas de terrain peint. Ne refait rien tant que la carte ne change pas.
func display(map_id: String, decoration: String, played_faction: int) -> bool:
	var terrain: Dictionary = DecorArt.terrain(map_id,decoration,played_faction)
	var wanted: Array = [str(terrain.get("key","")),detail,mist_end]
	if wanted != _painted:
		_painted = wanted
		shown = terrain
		visible = not terrain.is_empty()
		if visible: _paint(terrain)
		queue_redraw()
	return not terrain.is_empty()

func _draw() -> void:
	if with_backdrop and not shown.is_empty(): draw_texture_rect(shown.backdrop,SCREEN,false)

func _paint(terrain: Dictionary) -> void:
	if _studio == null: _open_studio()
	_studio.size = Vector2i((BAKED.size*detail).ceil())
	_easel.position = -BAKED.position*detail
	_easel.scale = Vector2.ONE*detail/DETAIL # les volumes sont au double de la taille du jeu
	_sheet.queue_redraw()
	var material := ShaderMaterial.new()
	material.shader = _shader
	material.set_shader_parameter("top_art",terrain.top)
	material.set_shader_parameter("wall_art",terrain.wall)
	for name in ["top_gain","top_offset","top_stone","wall_gain","wall_offset"]: material.set_shader_parameter(name,terrain[name])
	var meshes: Dictionary = meshes_for(terrain.cells,terrain.get("niche_cells",[]))
	material.set_shader_parameter("niche",terrain.get("niche",Vector4(0,0,1,1)))
	material.set_shader_parameter("mist",Vector2(MIST.x,mist_end))
	material.set_shader_parameter("niche_span",meshes.niche_span)
	for layer in _layers: layer.queue_free()
	_layers.clear()
	_add_layer(material,func(layer: Node2D) -> void: layer.draw_mesh(meshes.base,null))
	if terrain.has("sculpture"):
		var premultiplied := ShaderMaterial.new()
		premultiplied.shader = Shader.new()
		premultiplied.shader.code = "shader_type canvas_item;\nrender_mode unshaded, blend_premul_alpha;\nvoid fragment() { vec4 paint = texture(TEXTURE,UV,-0.8); COLOR = vec4(paint.rgb*paint.a,paint.a); }"
		_add_layer(premultiplied,func(layer: Node2D) -> void: layer.draw_texture(terrain.sculpture,terrain.sculpture_at))
	_add_layer(material,func(layer: Node2D) -> void: layer.draw_mesh(meshes.ground,null))
	_studio.render_target_update_mode = SubViewport.UPDATE_ONCE

func _open_studio() -> void:
	_shader = Shader.new()
	_shader.code = SHADER
	_studio = SubViewport.new()
	_studio.transparent_bg = true
	_studio.disable_3d = true
	_easel = Node2D.new()
	_easel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS # la sculpture reste nette dans une miniature
	_studio.add_child(_easel)
	add_child(_studio)
	_sheet = Node2D.new()
	_sheet.material = CanvasItemMaterial.new()
	_sheet.material.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	_sheet.draw.connect(func() -> void: _sheet.draw_texture_rect(_studio.get_texture(),BAKED,false))
	add_child(_sheet)

func _add_layer(material: Material, drawing: Callable) -> void:
	var layer := Node2D.new()
	layer.material = material
	layer.draw.connect(func() -> void: drawing.call(layer))
	_easel.add_child(layer)
	_layers.append(layer)

static func _corner(u: float, v: float, drop: float = 0.0) -> Vector2:
	return Vector2(1316.0+54.0*(u-v),348.0+27.0*(u+v)+drop)

## Teinte stable d'une dalle, la même que dans le générateur de Codex.
static func tile_shade(tile: Vector2i) -> float:
	return fposmod(fmod(sin(23.283*tile.x+73.212*tile.y)*16517.13,1.0),1.0)

## Volumes du plateau, au double de la taille du jeu, du fond vers l'avant : {"base": parois et blocs plus bas, "ground": sol, "niche_span"}.
## `cells` : case -> décalage vers le bas du dessus. La case (i, j) couvre [i, i+1[ x [j, j+1[ ; elle porte un quart de quatre dalles.
static func meshes_for(cells: Dictionary, niche_cells: Array) -> Dictionary:
	var order: Array = cells.keys()
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x+a.y < b.x+b.y if a.x+a.y != b.x+b.y else a.x < b.x)
	var base: Array = [PackedVector2Array(),PackedVector2Array(),PackedColorArray()]
	var ground: Array = [PackedVector2Array(),PackedVector2Array(),PackedColorArray()]
	var span := Vector2(INF,-INF)
	for cell: Vector2i in order:
		var drop: float = cells[cell]
		for quarter in [Vector2(0,0),Vector2(0.5,0),Vector2(0,0.5),Vector2(0.5,0.5)]:
			var from: Vector2 = Vector2(cell)+quarter
			var to: Vector2 = from+Vector2(0.5,0.5)
			var paint := Color(tile_shade(Vector2i((from+Vector2(0.25,0.25)).round())),0.0 if drop == 0.0 else 0.2,0.0)
			var plan: Array = [from,Vector2(to.x,from.y),to,Vector2(from.x,to.y)]
			_quad(ground if drop == 0.0 else base,plan.map(func(p: Vector2) -> Vector2: return _corner(p.x,p.y,drop)),plan,paint)
		for right in [true,false]:
			var beside: Vector2i = cell+(Vector2i(1,0) if right else Vector2i(0,1))
			if cells.has(beside) and float(cells[beside]) <= drop: continue
			var niche: bool = not right and cell in niche_cells
			for half in [0.0,0.5]:
				var a: Vector2 = Vector2(cell)+(Vector2(1.0,half) if right else Vector2(half,1.0))
				var b: Vector2 = a+(Vector2(0,0.5) if right else Vector2(0.5,0))
				var tile := Vector2i(((a+b)*0.5-(Vector2(0.01,0) if right else Vector2(0,0.01))).round())
				var top_a: Vector2 = _corner(a.x,a.y,drop)
				var top_b: Vector2 = _corner(b.x,b.y,drop)
				var slide: float = 0.0 if niche else 73.0*(cell.x if right else cell.y)
				if niche: span = Vector2(minf(span.x,top_a.x),maxf(span.y,top_b.x))
				var fall := Vector2(0,DEPTH*DETAIL)
				_quad(base,[top_a,top_b,top_b+fall,top_a+fall],[Vector2(top_a.x+slide,0),Vector2(top_b.x+slide,0),Vector2(top_b.x+slide,fall.y),Vector2(top_a.x+slide,fall.y)],
					Color(tile_shade(tile),1.0 if niche else 0.75 if right else 0.5,0.0))
	return {"base":_mesh(base),"ground":_mesh(ground),"niche_span":span if span.x < span.y else Vector2.ZERO}

static func _quad(target: Array, points: Array, uvs: Array, paint: Color) -> void:
	for index in [0,1,2,0,2,3]:
		target[0].append(points[index])
		target[1].append(uvs[index])
		target[2].append(paint)

static func _mesh(source: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if source[0].is_empty(): return mesh
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = source[0]
	arrays[Mesh.ARRAY_TEX_UV] = source[1]
	arrays[Mesh.ARRAY_COLOR] = source[2]
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh
