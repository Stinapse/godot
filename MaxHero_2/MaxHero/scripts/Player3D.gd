extends Node3D

# Carica il modello 3D del ranger (KayKit), unisce le librerie di animazione
# esterne (che nel pacchetto sono file .glb separati, senza mesh) e aggancia
# l'arco alla mano destra usando l'osso "hand.r" del rig.

var anim_player: AnimationPlayer = null
var character: Node3D = null
var is_moving = false
var current_state = ""


func _ready():
	character = load_character("res://assets/characters/Ranger.glb")
	add_child(character)
	anim_player = find_anim_player(character)

	if anim_player != null:
		merge_animation_library("res://assets/animations/Rig_Medium_General.glb", "general")
		merge_animation_library("res://assets/animations/Rig_Medium_MovementBasic.glb", "movement")

	attach_weapon("res://assets/weapons/bow_A_withString.fbx", "hand.r")

	play_idle()


func load_character(path: String) -> Node3D:
	var scene: PackedScene = load(path)
	return scene.instantiate()


func find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var result = find_anim_player(child)
		if result != null:
			return result
	return null


func find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var result = find_skeleton(child)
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


func attach_weapon(path: String, bone_name: String):
	if not ResourceLoader.exists(path):
		return
	var skeleton = find_skeleton(character)
	if skeleton == null:
		return
	var bone_idx = skeleton.find_bone(bone_name)
	if bone_idx < 0:
		return

	var attachment = BoneAttachment3D.new()
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)

	var weapon_scene: PackedScene = load(path)
	var weapon = weapon_scene.instantiate()
	weapon.scale = Vector3(1, 1, 1)
	attachment.add_child(weapon)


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
	play_named("movement/Running_A")


func play_attack():
	if anim_player == null:
		return
	if anim_player.has_animation("general/Throw"):
		anim_player.play("general/Throw")
		current_state = "general/Throw"


func set_moving(moving: bool):
	if moving == is_moving:
		return
	is_moving = moving
	if moving:
		play_walk()
	else:
		play_idle()
