extends CharacterBody3D

@onready var animated_sprite_2d: AnimatedSprite2D = $CanvasLayer/GunBase/AnimatedSprite2D
@onready var ray_cast_3d: RayCast3D = $Camera3D/RayCast3D
@onready var shoot_sound: AudioStreamPlayer = $Sons/ShootSound

#PARAMETRE PERSO
var hp = 50
var max_hp = 50
var max_shield = 50
var shield = 15
var a_mitraillette = false

var vitesse_marche = 5.0
var gravity = 14.0

var armes = {
	"glock" : {"damage": 25,"portee": 15.0, "ammo": 50,"max": 60, "idle": "idle","shoot": "shoot", "son": preload("res://assets/sons/tir_pistolet.wav")},
	"shotgun" : {"damage": 75,"portee": 7.0, "ammo": 10,"max": 20, "idle": "shotgun_idle","shoot": "shotgun_shoot","son": preload("res://assets/sons/tir_shotgun.wav")},
	"mitraillette" : {"damage": 15,"portee": 12.0, "ammo": 0,"max": 120 ,"idle": "mitra_idle","shoot": "mitra_shoot","son": preload("res://assets/sons/tir_pistolet.wav")},
}
var arme = armes["glock"]

#PARAMETRE CONFIG JEU
static var MOUSE_SENS = 0.1
static var etats_visibles = false

#ON/OFF
var can_shoot = true
var dead = false
var temps_rouge = 0.0

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	animated_sprite_2d.animation_finished.connect(shoot_anim_done) #je lie la func shoot anim done avec l'animation qui se finis call automatique
	$CanvasLayer/DeathScreen/Panel/Button.button_up.connect(restart)
	$CanvasLayer/DeathScreen/Panel/ButtonMenu.button_up.connect(retour_menu)
	$HUD_Pause/VBoxContainer/SensiLabel.text = "Sensibilité : %.2f" % MOUSE_SENS
	$HUD_Pause/VBoxContainer/SensiSlider.value = MOUSE_SENS
	texte_etats()
	
func _input(event):
	if dead:
		return
		
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * MOUSE_SENS
		$Camera3D.rotation_degrees.x -= event.relative.y * MOUSE_SENS
		$Camera3D.rotation_degrees.x = clamp($Camera3D.rotation_degrees.x, -45,45)

func _process(delta):	
	if dead:
		return	
		
	if Input.is_action_just_pressed("exit"):
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		$HUD_Pause.visible = true
		
	#SHOOT	
	if Input.is_action_just_pressed("shoot"):
		shoot()	
	if Input.is_action_pressed("shoot") and arme == armes["mitraillette"]:
		shoot()
		
	if Input.is_action_just_pressed("arme_1"):
		changer_arme("glock")
	if Input.is_action_just_pressed("arme_2"):
		changer_arme("shotgun")
	if Input.is_action_just_pressed("arme_3") and a_mitraillette:
		changer_arme("mitraillette")
	
	$CanvasLayer/BlocBalles/Valeur.text = str(arme["ammo"])
	$CanvasLayer/BlocPV/Valeur.text = str(hp)
	$CanvasLayer/BlocShield/Valeur.text = str(shield)
	temps_rouge -= delta
	$CanvasLayer/BordsRouges.visible = hp <= 15 or temps_rouge > 0
	
	var trop_loin = false
	if ray_cast_3d.get_collider() != null and ray_cast_3d.get_collider().is_in_group("enemy"):
		if global_position.distance_to(ray_cast_3d.get_collision_point()) > arme["portee"]:
			trop_loin = true
	$CanvasLayer/Croix.visible = trop_loin
	$CanvasLayer/Crosshair.visible = !trop_loin

		
func _physics_process(delta):
	if dead:
		return	
		
	#SPRINT 
	var vitesse = vitesse_marche
	if Input.is_action_pressed("sprint"):
		vitesse = vitesse_marche * 1.6
		
	#DIRECTION 
	var input_dir := Input.get_vector("move_left", "move_right", "move_fowards", "move_backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * vitesse
		velocity.z = direction.z * vitesse
	else:
		#ralentissement progressif 
		velocity.x = move_toward(velocity.x, 0, 0.5 )
		velocity.z = move_toward(velocity.z, 0, 0.5)
		
	#ARME QUI BOUGE
	if direction:
		$AnimationPlayer.play("marche")
	else:
		$AnimationPlayer.play("RESET")
	$AnimationPlayer.speed_scale = vitesse / vitesse_marche
	
	#JUMP
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y += 5
		
	#GRAVITY
	if not is_on_floor():
		velocity.y -= gravity * delta
		
	move_and_slide()

func restart():
	get_tree().reload_current_scene()
	
func retour_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
func shoot():
	if !can_shoot or arme["ammo"] <= 0:
		return
		
	can_shoot = false
	animated_sprite_2d.play(arme["shoot"])
	shoot_sound.play()
	
	arme["ammo"] -= 1
	
	if ray_cast_3d.get_collider() != null:
		var target = ray_cast_3d.get_collider()  #on recupere l'objet 
		if target.is_in_group("enemy") and global_position.distance_to(ray_cast_3d.get_collision_point()) <= arme["portee"]:
			target.hit(arme["damage"])   #on lui fait des degats

func shoot_anim_done():
	can_shoot = true
	
func hit(enemy): #je recupere le bon enemy et recevoir dmg qui correspond
	if dead:
		return
		
	$Sons/HitSound.play()
	temps_rouge = 0.15
	if shield >= enemy.damage:
		shield -= enemy.damage
	else:
		hp -= enemy.damage - shield
		shield = 0
		
	if hp <= 0:
		dead = true
		$AnimationPlayer.stop()
		$CanvasLayer/GunBase.hide()
		$Sons/DeathSound.play()
		$CanvasLayer/BlocPV/Valeur.text = "0"
		$CanvasLayer/DeathScreen.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func changer_arme(nom):
	if !can_shoot:
		return
	arme = armes[nom]
	animated_sprite_2d.play(arme["idle"])
	shoot_sound.stream = arme["son"]

func _on_bouton_reprendre_pressed():
	$HUD_Pause.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false

func _on_sensi_slider_value_changed(value):
	MOUSE_SENS = value
	$HUD_Pause/VBoxContainer/SensiLabel.text = "Sensibilité : %.2f" % value
	
func _on_bouton_etats_pressed():
	etats_visibles = !etats_visibles
	texte_etats()

func texte_etats():
	if etats_visibles:
		$HUD_Pause/VBoxContainer/BoutonEtats.text = "ETATS : ON"
	else:
		$HUD_Pause/VBoxContainer/BoutonEtats.text = "ETATS : OFF"
