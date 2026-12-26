extends RefCounted
## Mort d'un ennemi en pierre tombale (décision du porteur, 26 décembre 2026) : l'ennemi s'écrase dans la poussière, sa tombe surgit, puis s'enfonce derrière sa butte.
## Une image fixe par unité, `res://assets/tombs/<id>.png`, et une butte commune ; le jeu fait tout le mouvement. Une image absente : l'ennemi garde sa mort d'avant.
## Durées et amplitudes : réglage de prototype à confirmer. Commande et format des images : design/Tombes_ennemis.md.
const ROOT := "res://assets/tombs/"
const MOUND := "butte"
const DUST_ID := "effect.tomb_dust"
const DURATION := 0.8
const SIDE := 256 # côté de l'image, en pixels
const FOOT := Vector2(128,208) # milieu du bas de la pierre
const BASE := 212.0 # la pierre dessinée descend jusqu'ici, sous la butte
const PIXEL := 63.3/256.0 # même échelle que les cases de marche
## Taille selon l'ennemi, bornée : la tombe d'une Braise reste visible, celle d'un boss ne cache pas la route.
const SCALES := Vector2(0.8,1.45)
const CRUSHED := 0.13 # l'ennemi a disparu dans la poussière
const RISE := 0.10
const SINK := 0.58
const DUST_AT := 0.045
const LAST_DUST := Vector3(0.565,0.62,1.6) # nuage de la fin : instant, taille, allure

static var _textures: Dictionary = {}

## Image déjà importée si elle existe, sinon le PNG brut du paquet ; nulle si elle manque ou n'a pas la bonne taille.
static func texture(name: String) -> Texture2D:
	if _textures.has(name): return _textures[name]
	var path: String = ROOT+name+".png"
	var found: Texture2D = null
	if ResourceLoader.exists(path): found = load(path) as Texture2D
	if found == null and FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		if image != null and not image.is_empty():
			image.generate_mipmaps()
			found = ImageTexture.create_from_image(image)
	if found != null and Vector2i(found.get_size()) != Vector2i(SIDE,SIDE): found = null
	_textures[name] = found
	return found

static func ready(id: String) -> bool:
	return texture(id) != null and texture(MOUND) != null

static func size_for(enemy_scale: float) -> float:
	return clampf(enemy_scale,SCALES.x,SCALES.y)

## Valeur à cet instant d'un mouvement décrit par des clés (instant, valeur), adouci entre deux clés.
static func along(keys: Array, age: float) -> float:
	if age <= keys[0].x: return keys[0].y
	for index in range(1,keys.size()):
		if age < keys[index].x: return lerpf(keys[index-1].y,keys[index].y,smoothstep(keys[index-1].x,keys[index].x,age))
	return keys[-1].y

## Étirement de l'ennemi pendant qu'il s'écrase : sursaut, aplati, puis aspiré vers le centre du nuage, qui cache ainsi même un ours.
static func crush(age: float) -> Vector2:
	return Vector2(along([Vector2(0,1),Vector2(0.045,0.95),Vector2(0.08,1.06),Vector2(CRUSHED,0.3)],age),along([Vector2(0,1),Vector2(0.045,1.07),Vector2(CRUSHED,0.22)],age))

## Pierre : étirement, inclinaison en degrés, et enfoncement en pixels de l'image.
static func stone(age: float) -> Dictionary:
	var height: float = along([Vector2(RISE,0.15),Vector2(0.19,1.14),Vector2(0.25,0.93),Vector2(0.31,1.02),Vector2(0.36,1.0)],age)
	# Étroite au départ : ses objets ne dépassent pas du nuage avant qu'elle se dresse.
	var width: float = (1.0+(1.0-height)*0.35)*along([Vector2(RISE,0.3),Vector2(0.19,1.0),Vector2(0.60,1.0),Vector2(0.74,0.62)],age)
	return {"visible":age >= RISE,"stretch":Vector2(width,height),"tilt":along([Vector2(RISE,-7),Vector2(0.20,5),Vector2(0.28,-3),Vector2(0.36,1.2),Vector2(0.42,0)],age),
		"sunk":along([Vector2(SINK,0),Vector2(0.74,150)],age)}

static func mound(age: float) -> Dictionary:
	return {"size":along([Vector2(RISE,0.2),Vector2(0.18,1.1),Vector2(0.24,1.0)],age),"alpha":1.0-clampf((age-0.72)/(DURATION-0.72),0.0,1.0)}

## Ombre au sol : elle passe de l'ennemi à la tombe, puis s'efface avec elle. Jamais 1 : pas d'anneau d'inspection sous un ennemi mort.
static func shadow(age: float) -> float:
	return 0.99*(1.0-smoothstep(0.62,DURATION,age))
