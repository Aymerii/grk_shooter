extends Area3D

@export var type = "soin"
@export var quantite = 10
@export var image : Texture2D

signal ramasse

func _ready():
	$Sprite3D.texture = image

func _process(delta):
	$Sprite3D.rotate_y(2 * delta)

func _on_body_entered(body):
	if !body.is_in_group("player"):
		return
	
	if type == "soin" and body.hp >= body.max_hp:
		return	
	if type == "bouclier" and body.shield >= body.max_shield:
		return
	
	if type == "soin":
		body.hp += quantite
		if body.hp > body.max_hp:
			body.hp = body.max_hp
	if type == "bouclier":
		body.shield += quantite
		if body.shield > body.max_shield:
			body.shield = body.max_shield
	if type == "mun_gun":
		body.armes["glock"]["ammo"] += quantite
	if type == "mun_pompe":
		body.armes["shotgun"]["ammo"] += quantite
	if type == "special":
		body.get_node("Sons/BouleSound").play()
	else:
		body.get_node("Sons/RamassageSound").play()
	
	ramasse.emit()
	queue_free()
