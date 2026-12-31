"""Illustration de principe. Les distances sont exagérées, sans référence produit."""
import argparse
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

parser = argparse.ArgumentParser()
parser.add_argument("--out", type=Path, required=True)
parser.add_argument("--gap", type=float, required=True)
parser.add_argument("--preview", action="store_true")
args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
if not args.out.is_dir() or not 0.35 <= args.gap <= 1.15:
    parser.error("invalid directory or spacing")

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 5
scene.cycles.seed = 402
scene.cycles.max_bounces = 2
scene.cycles.use_denoising = True
scene.render.threads_mode = 'FIXED'
scene.render.threads = 3
scene.render.fps = 30
scene.frame_start, scene.frame_end = 1, 90
scene.render.resolution_x, scene.render.resolution_y = 900, 640
scene.render.resolution_percentage = 50 if args.preview else 100
scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = str(args.out / "shot-")
scene.world = bpy.data.worlds.new("Studio")
scene.world.color = (.026, .057, .109)
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.unit_settings.system = "NONE"


def material(name, color, metal=0.0, roughness=.32):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    shader = m.node_tree.nodes.get('Principled BSDF')
    shader.inputs['Base Color'].default_value = (*color, 1)
    shader.inputs['Metallic'].default_value = metal
    shader.inputs['Roughness'].default_value = roughness
    return m


steel = material("Piste", (.48, .58, .71), .77)
alloy = material("Moyeu", (.115, .19, .28), .72)
orange = material("Garniture", (1, .17, .012), .08, .45)
plate = material("Support", (.045, .09, .17), .55)
edge = material("Repère", (1, .45, .06), .22)


def finish(obj, name, mat, bevel):
    obj.name = name
    obj.data.materials.append(mat)
    mod = obj.modifiers.new("Chanfrein", 'BEVEL')
    mod.width, mod.segments = bevel, 4
    obj.modifiers.new("Normales", 'WEIGHTED_NORMAL')
    return obj


def ring(name, inner, outer, thickness, mat):
    verts, faces = [], []
    for i in range(160):
        t = math.tau * i / 160
        for x, r in [(-1, inner), (-1, outer), (1, outer), (1, inner)]:
            verts.append((x * thickness / 2, r * math.cos(t), r * math.sin(t)))
        for j in range(4):
            a, b = i * 4 + j, i * 4 + (j + 1) % 4
            faces.append((a, (a + 4) % 640, (b + 4) % 640, b))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    obj = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(obj)
    finish(obj, name, mat, .014)


ring("Disque", .77, 1.70, .24, steel)
ring("Bol", .32, .77, .42, alloy)
ring("Axe", .245, .32, .46, steel)
for i in range(5):
    a = i * math.tau / 5
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=.077, depth=.45,
        location=(0, .55*math.cos(a), .55*math.sin(a)), rotation=(0, math.pi / 2, 0))
    finish(bpy.context.object, "Fixation", plate, .012)

for side in (-1, 1):
    pad = bpy.data.objects.new("Plaquette", None)
    scene.collection.objects.link(pad)
    for name, x, size, mat, bevel in [
            ("Garniture", .1075, (.215, 1.43, .53), orange, .035),
            ("Dos", .28, (.13, 1.60, .61), plate, .05),
            ("Liseré", .3525, (.015, .95, .05), edge, .006)]:
        bpy.ops.mesh.primitive_cube_add(size=1)
        obj = bpy.context.object
        obj.dimensions = size
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        obj.parent = pad
        obj.location = (side * x, 0, 1.21)
        finish(obj, name, mat, bevel)
    for frame in range(1, 91):
        t = min(1, max(0, (frame - 10) / 65))
        gap = args.gap * (1 - t*t*(3-2*t))
        pad.location.x = side * (.12 + gap)
        assert abs(pad.location.x) >= .12 - 1e-6
        pad.keyframe_insert('location', frame=frame)


def aim(obj, target=(0, 0, 0)):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z', 'Y').to_euler()


bpy.ops.object.camera_add(location=(5, -11, 3.4))
camera = bpy.context.object
aim(camera, (0, 0, .12))
camera.data.type = "ORTHO"
camera.data.ortho_scale = 5.45
scene.camera = camera
for location, size, power, color in [
        ((5, -4, 6), 5, 850, (1, .91, .82)),
        ((-4, -2, 3), 4, 630, (.5, .74, 1)),
        ((1, 4, 5), 3, 1050, (.71, .89, 1)),
        ((3, 2, -3), 5, 360, (.43, .61, 1))]:
    bpy.ops.object.light_add(type='AREA', location=location)
    lamp = bpy.context.object
    lamp.data.energy, lamp.data.size, lamp.data.color = power, size, color
    aim(lamp)
scene.frame_set(1)
if args.preview:
    for f in (1, 75):
        scene.frame_set(f)
        scene.render.filepath = str(args.out / ("preview-%d.png" % f))
        bpy.ops.render.render(write_still=True)
else:
    bpy.ops.wm.save_as_mainfile(filepath=str(args.out / 'contact.blend'))
    bpy.ops.render.render(animation=True)
