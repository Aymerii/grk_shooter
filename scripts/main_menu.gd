extends Control

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_button_survival_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/survival.tscn")

func _on_button_campaign_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/campaign.tscn")

func _on_button_exit_pressed() -> void:
	get_tree().quit()
	
func _on_button_credits_pressed() -> void:
	$Credits.show()

func _on_button_retour_pressed() -> void:
	$Credits.hide()
