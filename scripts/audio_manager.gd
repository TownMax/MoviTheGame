extends Node

@onready var sfx := {
	"jump": $Jump,
	"coin": $Coin,
	"hurt": $Hurt,
	"powerup": $PowerUp,
	"tap": $Tap,
	"stomp": $Stomp,
	"slash": $Slash,
}

func play_sfx(sound_name: String) -> void:
	var player: AudioStreamPlayer = sfx[sound_name]
	player.pitch_scale = randf_range(0.9, 1.1)
	player.play()
