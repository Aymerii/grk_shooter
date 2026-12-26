extends Node3D

@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

var nb_total = 0  
var nb_tues = 0  
@export var niveau_suivant = "res://scenes/main_menu.tscn"

func _ready() -> void:
	$HUD_Pause/VBoxContainer/SensiLabel.text = "Sensibilité : " + str(player.MOUSE_SENS)
	$HUD_Pause/VBoxContainer/SensiSlider.value = player.MOUSE_SENS
	
	var ennemis = get_tree().get_nodes_in_group("enemy")
	nb_total = ennemis.size()
	for e in ennemis:
		e.mort.connect(ennemi_mort)

func _process(delta: float) -> void:
	$HUD_InGame/HpLabel.text = "Hp : " + str(player.hp) + "/" + str(player.max_hp)
	$HUD_InGame/Nbr_enemyLabel.text = "Enemy : " + str(nb_tues)+ " / " + str(nb_total)
	$HUD_InGame/DegatLabel.text = "Dégâts : " + str(player.damage)
	$HUD_InGame/ShieldLabel.text = "Shield : " + str(player.shield)
	
	if Input.is_action_just_pressed("exit"):
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		$HUD_Pause.visible = true

func ennemi_mort():
	nb_tues += 1
	print(nb_tues, " / ", nb_total)

func _on_fin_niveau_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var pourcent = nb_tues * 100 / nb_total
		$HUD_FinNiveau/VBoxContainer/EnnemisLabel.text = "Ennemis : " + str(nb_tues) + " / " + str(nb_total) + "  " + str(pourcent) + " %"
		$HUD_FinNiveau/VBoxContainer/ObjetsLabel.text = "Objets : -"
		$HUD_FinNiveau.visible = true

func _on_bouton_suivant_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(niveau_suivant)

func _on_bouton_reprendre_pressed() -> void:
	$HUD_Pause.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false

func _on_bouton_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_sensi_slider_value_changed(value: float) -> void:
	player.MOUSE_SENS = value
	$HUD_Pause/VBoxContainer/SensiLabel.text = "Sensibilité : " + str(value)
