extends SceneTree
const XPFixture = preload("res://tests/xp_fixture.gd")
const Profile = preload("res://scripts/meta_profile.gd")
## Profil dont la lecture du principal, du secours ou des deux reste sans réponse, comme sur un PC très chargé.
class SlowProfile extends "res://scripts/meta_profile.gd":
	static var slow: Array = []
	func _read(file_path: String) -> Variant:
		var usual: int = Codec.patience_ms
		for suffix in slow:
			if file_path == path+suffix: Codec.patience_ms = 1
		var value: Variant = super(file_path)
		Codec.patience_ms = usual
		return value
var checks: int = 0
var failures: int = 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value: failures += 1;push_error(message)
## Sans réponse de Windows, ni reprise de l'ancien secours, ni écriture (perte de progression reproduite le 25 décembre 2026).
func _check_slow_windows(path: String, bytes: PackedByteArray, backup: PackedByteArray) -> void:
	for slow in [[""],["",".bak"]]:
		SlowProfile.slow = slow;Profile.Codec.cache.clear()
		var waiting = SlowProfile.new(path)
		check(waiting.blocked and waiting.error.contains("relancez") and not waiting.error.contains("modifié"),"Lecture sans réponse %s : session bloquée, message de relance" % [slow])
		check(waiting.begin_run(0) == -1 and FileAccess.get_file_as_bytes(path) == bytes and FileAccess.get_file_as_bytes(path+".bak") == backup,"Lecture sans réponse %s : aucun fichier remplacé" % [slow])
	check(not FileAccess.file_exists(path+".refuse.bak"),"Lecture sans réponse : fichier jamais classé comme refusé")
	SlowProfile.slow = []
	Profile.Codec.cache.clear();var later = Profile.new(path)
	check(not later.blocked and later.data.banks[0].resource == 60,"Relance : progression entière retrouvée")
	# Principal illisible au moment d'enregistrer : le secours et le principal restent tels quels.
	Profile.Codec.cache.clear();SlowProfile.slow = []
	var busy = SlowProfile.new(path);Profile.Codec.cache.clear();SlowProfile.slow = [""]
	check(busy.begin_run(0) == -1 and busy.error.contains("réessayer") and not busy.blocked,"Principal occupé : enregistrement annulé, à réessayer")
	check(FileAccess.get_file_as_bytes(path) == bytes and FileAccess.get_file_as_bytes(path+".bak") == backup,"Principal occupé : aucun fichier remplacé")
	SlowProfile.slow = [];Profile.Codec.patience_ms = 1
	check(later.begin_run(0) == -1 and later.error.contains("réessayer") and FileAccess.get_file_as_bytes(path) == bytes,"Écriture sans réponse : annulée sans toucher au fichier")
	Profile.Codec.patience_ms = 15000
	Profile.Codec.cache.clear()
	var altered: PackedByteArray = bytes.duplicate();altered[altered.size()-8] = altered[altered.size()-8] ^ 1
	check(Profile.Codec.decode(altered) == null and not Profile.Codec.unanswered,"Octet modifié : refus net de Windows, distinct d'une absence de réponse")

func _initialize() -> void:
	var path: String = "user://test_integrity_%d.json" % Time.get_ticks_usec()
	var p = Profile.new(path);var id: int = p.begin_run(0)
	check(id > 0 and p.credit(id,0,10,true) and XPFixture.unlock(p,0,1) and p.allocate(0,0),"Profil protégé créé et progression enregistrée")
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var good_backup: PackedByteArray = FileAccess.get_file_as_bytes(path+".bak")
	check(bytes.slice(0,Profile.Codec.MAGIC.length()) == Profile.Codec.MAGIC.to_utf8_buffer(),"Format de sauvegarde protégé explicite")
	check(not bytes.hex_encode().contains(JSON.stringify(p.data).to_utf8_buffer().hex_encode()),"Progression absente en clair du fichier")
	Profile.Codec.cache.clear();var reopened = Profile.new(path)
	check(not reopened.blocked and reopened.data.banks[0].resource == 60 and reopened.data.banks[0].ranks[0] == 1,"Déchiffrement Windows et reprise du profil après suppression du cache")
	_check_slow_windows(path,bytes,good_backup)
	bytes[bytes.size()-8] = bytes[bytes.size()-8] ^ 1
	var file := FileAccess.open(path,FileAccess.WRITE);file.store_buffer(bytes);file.close()
	SlowProfile.slow = [".bak"];Profile.Codec.cache.clear();var unsure = SlowProfile.new(path);SlowProfile.slow = []
	check(unsure.blocked and unsure.error.contains("relancez") and FileAccess.get_file_as_bytes(path) == bytes and not FileAccess.file_exists(path+".refuse.bak"),"Principal abîmé et secours sans réponse : relance demandée, aucun fichier touché")
	Profile.Codec.cache.clear();var recovered = Profile.new(path)
	check(not recovered.blocked and recovered.error.contains("secours") and recovered.data.banks[0].resource == 60,"Octet modifié : principal rejeté, secours valide utilisé")
	check(FileAccess.get_file_as_bytes(path+".refuse.bak") == bytes,"Principal refusé gardé à part avant tout remplacement")
	file = FileAccess.open(path+".bak",FileAccess.WRITE);file.store_buffer(bytes);file.close()
	Profile.Codec.cache.clear();var both_bad = Profile.new(path)
	check(both_bad.blocked and FileAccess.get_file_as_bytes(path) == bytes,"Deux fichiers binaires altérés : refus sans écrasement ni décodage texte")
	file = FileAccess.open(path+".bak",FileAccess.WRITE);file.store_buffer(good_backup);file.close()
	var forged: Dictionary = Profile.fresh();forged.banks[0].resource = 999999
	file = FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(forged));file.close()
	Profile.Codec.cache.clear();recovered = Profile.new(path)
	check(not recovered.blocked and recovered.data.banks[0].resource != 999999,"Faux JSON lisible ignoré en présence d'un secours protégé")
	file = FileAccess.open(path+".bak",FileAccess.WRITE);file.store_string(JSON.stringify(forged));file.close()
	var before: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var blocked = Profile.new(path)
	check(blocked.blocked and blocked.error.contains("non protégé"),"Aucune conversion automatique d'un fichier éditable forgé")
	check(blocked.begin_run(0) == -1 and FileAccess.get_file_as_bytes(path) == before,"Refus fermé : aucune progression neuve n'écrase le fichier suspect")
	# Conversion de confiance distincte du jeu : entrée préservée et jamais importée automatiquement.
	var legacy_path: String = ProjectSettings.globalize_path(path+"_legacy")
	var output_path: String = legacy_path+".protected"
	var legacy: Dictionary = Profile.fresh();legacy.banks[0].resource = 123
	file = FileAccess.open(legacy_path,FileAccess.WRITE);file.store_string(JSON.stringify(legacy));file.close()
	var original: PackedByteArray = FileAccess.get_file_as_bytes(legacy_path)
	var logs: Array = []
	var args: PackedStringArray = ["--headless","--path",ProjectSettings.globalize_path("res://"),"--script","res://tools/protect_legacy_profile.gd","--","--input="+legacy_path,"--output="+output_path]
	var code: int = OS.execute(OS.get_executable_path(),args,logs,true,false)
	check(code == 0 and "\n".join(logs).contains("CONVERSION_OK_ORIGINAL_PRESERVED"),"Outil de conversion contrôlée exécuté dans un autre processus")
	check(FileAccess.get_file_as_bytes(legacy_path) == original,"Conversion sans modification du fichier d'origine")
	var converted = Profile.new(output_path)
	check(not converted.blocked and converted.data.banks[0].resource == 123,"Ancienne progression retrouvée dans la version protégée")
	var converted_bytes: PackedByteArray = FileAccess.get_file_as_bytes(output_path)
	code = OS.execute(OS.get_executable_path(),args,logs,true,false)
	check(code == 2 and FileAccess.get_file_as_bytes(output_path) == converted_bytes,"Outil incapable d'écraser une conversion existante")
	DirAccess.remove_absolute(legacy_path);DirAccess.remove_absolute(output_path)
	for suffix in ["",".bak",".tmp",".refuse.bak"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(path+suffix)
	print("PROFILE_INTEGRITY_TESTS checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
