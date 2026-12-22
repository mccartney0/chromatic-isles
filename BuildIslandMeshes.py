"""Original low-poly floating island kit. Run in Blender 5.x."""
import bpy
import math
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
THEMES = {
    'Atelier': ([.90, .96, .78, .56, .24], [0, .15, .43, .73, 1], 4, .06),
    'Forest': ([.90, .97, .81, .48, .12], [0, .12, .37, .66, 1], 6, .19),
    'Coral': ([.90, .99, .86, .94, .38], [0, .17, .34, .52, 1], 5, .13),
    'Garden': ([.90, .84, .72, .45, .12], [0, .18, .45, .75, 1], 8, .18),
    'Observatory': ([.90, .92, .65, .60, .23], [0, .15, .25, .78, 1], 4, .05),
    'Emerald': ([.90, .98, .68, .75, .27], [0, .15, .53, .65, 1], 5, .21),
    'Ruby': ([.90, .94, .64, .42, .10], [0, .10, .33, .60, 1], 3, .23),
    'Citadel': ([.90, .95, .71, .71, .35], [0, .13, .26, .78, 1], 4, .035),
    'Glass': ([.90, .92, .79, .52, .08], [0, .14, .32, .61, 1], 6, .16),
    'Amber': ([.90, .98, .86, .70, .34], [0, .13, .40, .82, 1], 4, .20),
    'Nebula': ([.90, .99, .84, .66, .34], [0, .18, .40, .71, 1], 3, .21),
    'Wind': ([.90, .85, .53, .43, .14], [0, .12, .29, .72, 1], 4, .10),
    'Crown': ([.90, .96, .67, .60, .18], [0, .11, .24, .65, 1], 8, .08),
}

def perimeter(i, count=24):
    angle = i * math.tau / count
    x, y = math.cos(angle), math.sin(angle)
    return angle, x / max(abs(x), abs(y)) * .5, y / max(abs(x), abs(y)) * .5

def make_mesh(name, rings, position):
    count = len(rings[0])
    vertices = [point for ring in rings for point in ring]
    faces = [tuple(range(count))]
    for layer in range(len(rings) - 1):
        for i in range(count):
            a, b = layer * count + i, layer * count + (i + 1) % count
            faces.extend([(a, a + count, b + count), (a, b + count, b)])
    faces.append(tuple(reversed(range(len(vertices)-count, len(vertices)))))
    mesh = bpy.data.meshes.new(name); mesh.from_pydata(vertices, [], faces); mesh.update()
    obj = bpy.data.objects.new(name, mesh); collection.objects.link(obj); obj.location = position
    mesh.calc_loop_triangles()
    return obj, len(mesh.loop_triangles)

def make_ring(scale, z, harmonic, noise, layer, squared=False):
    ring = []
    for i in range(24):
        angle, x, y = perimeter(i)
        if not squared:
            blend = min(1, layer * .32)
            x = x * (1-blend) + math.cos(angle)*.5*blend
            y = y * (1-blend) + math.sin(angle)*.5*blend
        rhythm = 1 + noise * (.65*math.cos(angle*harmonic + layer*.65) + .35*math.sin(angle*2 + layer))
        depth = z + (0 if layer == 0 else noise*.15*math.sin(angle*harmonic+layer))
        ring.append((x*scale*rhythm, y*scale*rhythm, depth))
    return ring

scene = bpy.context.scene
old_selected = list(bpy.context.selected_objects)
old_active = bpy.context.view_layer.objects.active
collection = bpy.data.collections.new('Chromatic Isles - Island Kit')
scene.collection.children.link(collection)
records = {}
objects = []
for index, (name, (scales, depths, harmonic, noise)) in enumerate(THEMES.items()):
    position = ((index % 5)*2.4, (index//5)*2.4, 0)
    cap = [make_ring(1, 0, harmonic, 0, 0, True), make_ring(.995, -.22, harmonic, .018, 1, True), make_ring(.90, -1, harmonic, 0, 0, True)]
    cliff = [make_ring(scale, -depth, harmonic, 0 if layer == 0 else noise, layer) for layer, (scale, depth) in enumerate(zip(scales, depths))]
    for suffix, rings, offset in [('Cap', cap, 0), ('Cliff', cliff, -1)]:
        obj, triangles = make_mesh(name+suffix, rings, (position[0], position[1], offset))
        objects.append(obj)
        vertices = [v.co for v in obj.data.vertices]
        minimum = [min(v[i] for v in vertices) for i in range(3)]
        maximum = [max(v[i] for v in vertices) for i in range(3)]
        records[obj.name] = {'triangles': triangles, 'min': minimum, 'max': maximum}

for obj in old_selected: obj.select_set(False)
for obj in objects: obj.select_set(True)
bpy.context.view_layer.objects.active = objects[0]
bpy.ops.export_scene.gltf(filepath=str(ROOT/'IslandTerrainKit.glb'), export_format='GLB', use_selection=True, export_apply=True)
bpy.data.libraries.write(str(ROOT/'IslandTerrainKit.blend'), {collection}, fake_user=True)
(ROOT/'IslandTerrainGeometry.json').write_text(json.dumps(records, indent=2), encoding='utf-8')
print(f'{len(objects)} original meshes, {sum(r["triangles"] for r in records.values())} total triangles')
for obj in objects: obj.select_set(False)
for obj in old_selected: obj.select_set(True)
bpy.context.view_layer.objects.active = old_active
