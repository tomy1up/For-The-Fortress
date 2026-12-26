"""Réencode une vidéo en H.264, lisible par le lecteur de Claude, les navigateurs et VLC. OpenCV n'écrit ici que du MPEG-4 « Part 2 », que seul VLC lit.
blender -b --factory-startup --python b_video.py -- SOURCE SORTIE.mp4"""
import sys

import bpy

source, sortie = sys.argv[sys.argv.index("--") + 1:][:2]
sc = bpy.context.scene
bande = sc.sequence_editor_create().sequences.new_movie("film", source, 1, 1, fit_method="ORIGINAL")
el = bande.elements[0]
r = sc.render
r.resolution_x, r.resolution_y, r.resolution_percentage = el.orig_width, el.orig_height, 100
r.fps, r.fps_base = round(el.orig_fps), 1
sc.frame_start, sc.frame_end = 1, bande.frame_final_duration
sc.view_settings.view_transform = "Standard"  # couleurs inchangées
r.use_file_extension = False
r.filepath = sortie
r.image_settings.file_format = "FFMPEG"
f = r.ffmpeg
f.format, f.codec, f.audio_codec = "MPEG4", "H264", "NONE"
f.constant_rate_factor, f.ffmpeg_preset, f.gopsize = "PERC_LOSSLESS", "REALTIME", 30
bpy.ops.render.render(animation=True)
print("FILM", sortie, sc.frame_end, "images", r.fps, "images/s")
