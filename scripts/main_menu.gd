extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_button_survival_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/survival.tscn")

func _on_button_campaign_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/campaign.tscn")

func _on_button_exit_pressed() -> void:
	get_tree().quit()
