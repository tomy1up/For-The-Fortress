"""Allège le modèle de Tripo et rend ses vues de contrôle, avec une grille pour relever les articulations.
blender -b --factory-startup --python b_modele.py -- UNITE SOURCE.glb"""
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun as c

unite, origine = sys.argv[sys.argv.index("--") + 1:][:2]
cfg = c.charge(unite)["modele"]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=origine)
sc = bpy.context.scene
mailles = [o for o in sc.objects if o.type == "MESH"]
for o in sc.objects:
    o.select_set(o in mailles)
bpy.context.view_layer.objects.active = mailles[0]
if len(mailles) > 1:
    bpy.ops.object.join()
corps = bpy.context.view_layer.objects.active
corps.parent = None
corps.rotation_mode = "XYZ"
corps.rotation_euler[2] += math.radians(cfg.get("rot_z", 0))  # le personnage doit regarder vers -Y (face à la caméra de face)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(sc.objects):
    if o is not corps:
        bpy.data.objects.remove(o)
avant = len(corps.data.polygons)
if avant > cfg["faces"]:
    m = corps.modifiers.new("allege", "DECIMATE")
    m.ratio = cfg["faces"] / avant
    bpy.ops.object.modifier_apply(modifier=m.name)
for im in bpy.data.images:  # la texture ne sert qu'aux vues de contrôle
    if im.size[0] > 1024:
        im.scale(1024, 1024)
bpy.ops.export_scene.gltf(filepath=str(c.source(unite, "modele.glb")), export_format="GLB", export_normals=False, export_image_format="JPEG", export_image_quality=85)
print("MODELE faces", avant, "->", len(corps.data.polygons), "taille", round(c.source(unite, "modele.glb").stat().st_size / 1e6, 1), "Mo")

# vues à plat, couleurs de la texture
for m in bpy.data.materials:
    if not m.use_nodes:
        continue
    nt = m.node_tree
    bs = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bs is None:
        continue
    em = nt.nodes.new("ShaderNodeEmission")
    col = bs.inputs["Base Color"]
    if col.links:
        nt.links.new(col.links[0].from_socket, em.inputs[0])
    else:
        em.inputs[0].default_value = col.default_value
    nt.links.new(em.outputs[0], next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL").inputs[0])
V = [v.co for v in corps.data.vertices]
mn, mx = Vector([min(v[i] for v in V) for i in range(3)]), Vector([max(v[i] for v in V) for i in range(3)])
centre, H = (mn + mx) / 2, mx.z - mn.z
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = H * 1.08  # même cadrage que le relevé des articulations (768 px pour 1,08 hauteur)
sc.render.resolution_x = sc.render.resolution_y = 768
sc.render.film_transparent = True
sc.render.engine = "BLENDER_EEVEE_NEXT"
sc.view_settings.view_transform = "Standard"
for nom, (rx, rz) in {"face": (90, 0), "profil": (90, 90), "dos": (90, 180), "iso": (60, 45)}.items():
    cam.rotation_euler = (math.radians(rx), 0, math.radians(rz))
    cam.location = centre - (cam.rotation_euler.to_matrix() @ Vector((0, 0, -1))) * 10
    sc.render.filepath = str(c.dossier(unite, "modele") / f"{nom}.png")
    bpy.ops.render.render(write_still=True)
