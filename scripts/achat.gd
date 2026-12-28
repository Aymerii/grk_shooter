extends Area3D

@export var type = "munitions"
@export var prix = 100
@export var image : Texture2D
@export var son : AudioStream

func _ready():
	$Sprite3D.texture = image
