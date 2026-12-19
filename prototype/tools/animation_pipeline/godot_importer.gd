@tool
extends EditorScript

const ROOT := "res://assets/units"
const CLIPS := ["idle_se", "idle_ne", "walk_se", "walk_ne", "attack_se", "attack_ne", "death_se", "death_ne"]


func _run() -> void:
	for unit in DirAccess.get_directories_at(ROOT):
		if not import_unit(unit):
			push_error("Import interrompu pour " + unit)


static func import_unit(unit: String) -> bool:
	var folder := ROOT.path_join(unit)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for file in DirAccess.get_files_at(folder):
		if not file.ends_with("_metadata.json"):
			continue
		var clip := file.trim_suffix("_metadata.json")
		var data = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join(file)))
		if not data is Dictionary or not CLIPS.has(clip) or data.get("animation") != clip:
			return false
		var count := int(data.get("frame_count", 0))
		var fps := float(data.get("fps", 0))
		var w := int(data.get("frame_width", 0))
		var h := int(data.get("frame_height", 0))
		if count < 1 or fps <= 0 or w < 1 or h < 1 or not data.get("loop") is bool:
			return false
		if not data.get("anchor") is Array or data.anchor.size() != 2:
			return false
		if int(data.anchor[0]) * 2 != w or int(data.anchor[1]) != h:
			return false
		if data.loop and (clip.begins_with("attack") or clip.begins_with("death")):
			push_error(clip + " exige --loop false")
			return false
		frames.add_animation(clip)
		frames.set_animation_speed(clip, fps)
		frames.set_animation_loop(clip, data.loop)
		for index in count:
			var path := folder.path_join("%s_%02d.png" % [clip, index])
			if not ResourceLoader.exists(path):
				push_error("Image manquante ou non importée " + path)
				return false
			var texture := load(path) as Texture2D
			if texture == null or texture.get_size() != Vector2(w, h):
				return false
			frames.add_frame(clip, texture)
	if frames.get_animation_names().is_empty():
		return true
	var dest := folder.path_join(unit + "_frames.tres")
	if ResourceLoader.exists(dest):
		var existing := load(dest) as SpriteFrames
		if existing == null:
			return false
		for clip in existing.get_animation_names():
			if clip != "default" and not frames.has_animation(clip):
				push_error("Métadonnées manquantes pour " + clip)
				return false
		existing.clear_all()
		existing.remove_animation("default")
		for clip in frames.get_animation_names():
			existing.add_animation(clip)
			existing.set_animation_speed(clip, frames.get_animation_speed(clip))
			existing.set_animation_loop(clip, frames.get_animation_loop(clip))
			for i in frames.get_frame_count(clip):
				existing.add_frame(clip, frames.get_frame_texture(clip, i))
		frames = existing
	print("SpriteFrames ", unit, " ", frames.get_animation_names())
	return ResourceSaver.save(frames, dest) == OK
