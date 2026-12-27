"""Blender text editor: export the editable scenery, leaving the Godot survey behind."""
from pathlib import Path
import bpy

source = Path(bpy.data.filepath)
target = source.parent.parent / 'world' / 'night.glb'
if not (target.parent.parent / 'project.godot').is_file():
    raise RuntimeError('Save the Blender scene under art_source in the Godot project.')
if bpy.context.mode != 'OBJECT':
    bpy.ops.object.mode_set(mode='OBJECT')
previous = list(bpy.context.selected_objects)
bpy.ops.object.select_all(action='DESELECT')
try:
    for group in bpy.context.scene.collection.children:
        if group.name.startswith(('01 ', '02 ', '03 ', '05 ', '06 ', '07 ', '08 ', '09 ')):
            for obj in group.all_objects:
                if obj.type == 'MESH' and obj.visible_get():
                    obj.select_set(True)
    if not bpy.context.selected_objects:
        raise RuntimeError('No visible scenery selected.')
    bpy.ops.export_scene.gltf(filepath=str(target), use_selection=True,
                              export_format='GLB', export_animations=False,
                              export_lights=False, export_cameras=False)
finally:
    bpy.ops.object.select_all(action='DESELECT')
    for obj in previous:
        obj.select_set(True)
