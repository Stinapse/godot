extends Node3D

# In assenza di modelli di mostri dedicati, riusiamo altri personaggi del
# pacchetto KayKit come "nemici", tinti di rosso per leggerli subito come
# ostili. Quando avremo modelli di mostri veri, questo script andrà
# aggiornato per caricarli al posto dei personaggi.

var pool = [
	"res://assets/characters/Barbarian.glb",
	"res://assets/characters/Knight.glb",
	"res://assets/characters/Rogue.glb",
]

var anim_player: AnimationPlayer = null
var character: Node3D = null
var current_state = ""


func spawn_random():
	if character != null:
		character.queue_free()

	var path = pool[randi() % pool.size()]
	var scene: PackedScene = load(path)
	character = scene.instantiate()
	add_child(character)
	tint_hostile(character)

	anim_player = find_anim_player(character)
	if anim_player != null:
		merge_animation_library("res://assets/animations/Rig_Medium_General.glb", "general")
		merge_animation_library("res://assets/animations/Rig_Medium_MovementBasic.glb", "movement")
		play_idle()


func find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var result = find_anim_player(child)
		if result != null:
			return result
	return null


func merge_animation_library(path: String, lib_name: String):
	if not ResourceLoader.exists(path):
		return
	var scene: PackedScene = load(path)
	var inst = scene.instantiate()
	var src_player = find_anim_player(inst)
	if src_player != null:
		for existing_name in src_player.get_animation_library_list():
			var lib = src_player.get_animation_library(existing_name)
			if anim_player.has_animation_library(lib_name):
				anim_player.remove_animation_library(lib_name)
			anim_player.add_animation_library(lib_name, lib)
	inst.queue_free()


func tint_hostile(node: Node):
	for child in node.get_children():
		if child is MeshInstance3D:
			var mesh_inst = child as MeshInstance3D
			var original = mesh_inst.get_active_material(0)
			if original != null and original is StandardMaterial3D:
				var mat = (original as StandardMaterial3D).duplicate()
				mat.albedo_color = Color(1.5, 0.55, 0.5)
				mesh_inst.set_surface_override_material(0, mat)
		tint_hostile(child)


func play_named(anim_name: String):
	if anim_player == null:
		return
	if current_state == anim_name:
		return
	if anim_player.has_animation(anim_name):
		anim_player.play(anim_name)
		current_state = anim_name


func play_idle():
	play_named("general/Idle_A")


func play_walk():
	play_named("movement/Walking_A")


func play_hit():
	play_named("general/Hit_A")


func play_death():
	play_named("general/Death_A")
