extends Node3D

@onready var wave_label: Label = $HUD_NextWave/WaveLabel
@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

#RECUPERATION NOEUDS
const tscn_enemy = preload("res://scenes/enemy.tscn")
const tscn_hindring = preload("res://scenes/hindring.tscn")
const tscn_outleader = preload("res://scenes/outleader.tscn")

#PARAMETRE JEU
var nbr_enemyMax = 3
var nbr_enemy = 3
var vague_num = 0
var argent = 0
var salles = []
var chrono

func _ready() -> void:
	salles.append($Environment/SpawnPoints/Place)
	vague_suivante() #vague 1
	player.get_node("HUD_Pause/VBoxContainer/BoutonEtats").hide()
	
func _process(delta: float) -> void:
	$HUD_InGame/BlocEnnemis/Valeur.text = str(nbr_enemy)
	$HUD_InGame/BlocArgent/Valeur.text = str(argent)
	$HUD_InGame/ActionLabel.visible = false
	player.get_node("CanvasLayer/DeathScreen/Panel/Label").text = "Mort à la vague " + str(vague_num)
	
	if chrono != null:
		wave_label.text = "Vague " + str(vague_num)+ "\n" + str(int(chrono.time_left) +1)
		
	for p in get_tree().get_nodes_in_group("porte"):
		if p.get_node("Zone").overlaps_body(player):
			$HUD_InGame/ActionLabel.visible = true
			$HUD_InGame/ActionLabel.text = "E : ouvrir (" + str(p.prix)+ ")"
			if Input.is_action_just_pressed("interagir") and argent >= p.prix:
				argent -= p.prix
				ouvrir_porte(p)
				
	for a in get_tree().get_nodes_in_group("achat"):
		if a.overlaps_body(player):
			$HUD_InGame/ActionLabel.visible = true
			$HUD_InGame/ActionLabel.text = "E : " + a.type + " (" + str(a.prix)+ ")"
			if Input.is_action_just_pressed("interagir") and argent >= a.prix:
				acheter(a)
	
func vague_enemy(x):
	for i in range(x):
		var instance_enemy = choisir_ennemi().instantiate()
		$Environment.add_child(instance_enemy)
		instance_enemy.global_position = salles[i % salles.size()].get_children().pick_random().global_position
		instance_enemy.global_position += Vector3(randf_range(-1.4, 1.4),0,randf_range(-1.4, 1.4))
		instance_enemy.mort.connect(enemy_dead)
		
func enemy_dead():
	nbr_enemy -= 1
	argent += 75
	
	if nbr_enemy <= 0:
		await get_tree().create_timer(2.0).timeout
		get_tree().call_group("enemy", "queue_free")
		if nbr_enemyMax < 30:
			nbr_enemyMax += 2
		nbr_enemy = nbr_enemyMax
		vague_suivante()

func vague_suivante():
	vague_num += 1
	wave_label.visible = true 
	get_tree().call_group("cercle", "show")
	chrono = get_tree().create_timer(10.0, false)
	await chrono.timeout
	wave_label.visible = false
	get_tree().call_group("cercle", "hide")
	vague_enemy(nbr_enemyMax)
	
func ouvrir_porte(p):
	$PorteSound.play()
	for s in [p.salle1, p.salle2]:
		if s not in salles:
			salles.append(s)
	p.queue_free()
	await get_tree().process_frame
	$Environment/Navigation.bake_navigation_mesh(false)

func acheter(a):
	if a.type == "vie" and player.hp >= player.max_hp:
		return
	if a.type == "shield" and player.shield >= player.max_shield:
		return
		
	argent -= a.prix
	$AchatSound.stream = a.son
	$AchatSound.play()
	
	if a.type == "munitions":
		player.armes["shotgun"]["ammo"] += 10
		player.armes["glock"]["ammo"] += 30
		if player.a_mitraillette:
			player.armes["mitraillette"]["ammo"] += 60
		
	if a.type == "shield":
		player.shield += 15
		if player.shield > player.max_shield:
			player.shield = player.max_shield
			
	if a.type == "vie":
		player.hp += 25
		if player.hp > player.max_hp:
			player.hp = player.max_hp
			
	if a.type == "mitraillette":
		player.a_mitraillette = true
		player.armes["mitraillette"]["ammo"] += 100
		player.changer_arme("mitraillette")
		a.queue_free()
		
func choisir_ennemi():
	if vague_num <= 2:
		return tscn_enemy
	if vague_num % 5 == 3:
		return tscn_hindring
	if randi_range(1, 5) == 1:
		return tscn_outleader
	return [tscn_enemy, tscn_hindring].pick_random()
