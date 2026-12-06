extends Node2D

@onready var sprite = $AnimatedSprite2D

func _ready() -> void:
	sprite.animation_finished.connect(queue_free)
	sprite.play("queda")
