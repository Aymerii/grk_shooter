extends Node3D

@onready var player : CharacterBody3D = get_tree().get_first_node_in_group("player")

@export var niveau_suivant = "res://scenes/main_menu.tscn"

#var remis à zero à chaque lvl
var nb_total = 0  
var nb_tues = 0  
var objets_total = 0
var objets_pris = 0

#var pour score final
static var total_tues = 0
static var total_ennemis = 0
static var total_pris = 0
static var total_objets = 0

func _ready() -> void:
	#raz quand on relance une partie lvl 1
	if name == "Campaign":
		total_tues = 0
		total_ennemis = 0
		total_pris = 0
		total_objets = 0
	
	$HUD_Pause/VBoxContainer/SensiLabel.text = "Sensibilité : " + str(player.MOUSE_SENS)
	$HUD_Pause/VBoxContainer/SensiSlider.value = player.MOUSE_SENS
	
	var ennemis = get_tree().get_nodes_in_group("enemy")
	nb_total = ennemis.size()
	for e in ennemis:
		e.mort.connect(ennemi_mort)
		
	for o in get_tree().get_nodes_in_group("objet"):
		if o.type == "special":
			objets_total += 1
			o.ramasse.connect(objet_ramasse)

func _process(delta: float) -> void:
	$HUD_InGame/HpLabel.text = "Hp : " + str(player.hp) + "/" + str(player.max_hp)
	$HUD_InGame/Nbr_enemyLabel.text = "Enemy : " + str(nb_tues)+ " / " + str(nb_total)
	$HUD_InGame/DegatLabel.text = "Dégâts : " + str(player.arme["damage"])
	$HUD_InGame/ShieldLabel.text = "Shield : " + str(player.shield)
	
	if Input.is_action_just_pressed("exit"):
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		$HUD_Pause.visible = true

func ennemi_mort():
	nb_tues += 1
	print(nb_tues, " / ", nb_total)
	
func objet_ramasse():
	objets_pris += 1

func _on_fin_niveau_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var pourcent = nb_tues * 100 / nb_total
		$HUD_FinNiveau/VBoxContainer/EnnemisLabel.text = "Ennemis : " + str(nb_tues) + " / " + str(nb_total) + "  " + str(pourcent) + " %"
		$HUD_FinNiveau/VBoxContainer/ObjetsLabel.text = "Objets : " + str(objets_pris) + " / " + str(objets_total)
		total_tues += nb_tues
		total_ennemis += nb_total
		total_pris += objets_pris
		total_objets += objets_total
		if niveau_suivant == "res://scenes/main_menu.tscn":
			$HUD_FinNiveau/VBoxContainer/TitreLabel.text = "CAMPAGNE TERMINÉE"
			$HUD_FinNiveau/VBoxContainer/ObjetsLabel.text += "\n\nTOTAL\nEnnemis : " + str(total_tues) + " / " + str(total_ennemis) + "\nObjets : " + str(total_pris) + " / " + str(total_objets)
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
