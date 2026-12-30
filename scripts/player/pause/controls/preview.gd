extends AnimatedSprite2D

const MenuTween = preload("res://scripts/player/pause/animations/menu_tween.gd")
const Idle = preload("res://scripts/player/pause/animations/idle.gd")
const StarBurst = preload("res://scripts/player/pause/effects/star_burst.gd")
const REACTIONS := {
	&"spin": {"motion": preload("res://scripts/player/pause/animations/spin.gd"), "sound": preload("res://assets/audio/sfx/pause_menu/spin.wav")},
	&"double_hop": {"motion": preload("res://scripts/player/pause/animations/double_hop.gd"), "sound": preload("res://assets/audio/sfx/pause_menu/double_hop.wav")},
	&"sidestep": {"motion": preload("res://scripts/player/pause/animations/sidestep.gd"), "sound": preload("res://assets/audio/sfx/pause_menu/sidestep.wav")},
	&"wiggle": {"motion": preload("res://scripts/player/pause/animations/wiggle.gd"), "sound": preload("res://assets/audio/sfx/pause_menu/wiggle.wav")},
}

var preview_tween: Tween
var last_reaction: StringName
@onready var rest := position
@onready var burst := StarBurst.new(get_parent())
@onready var reaction_sound: AudioStreamPlayer = $"../../ReactionSound"


func _ready() -> void:
	$"../TapPlayer".pressed.connect(_react)


func _react() -> void:
	if not is_visible_in_tree() or $"../Confirm".visible:
		return
	burst.play(rest)
	preview_tween.kill()
	_reset_preview()
	var choices := REACTIONS.keys()
	choices.erase(last_reaction)
	last_reaction = choices.pick_random()
	reaction_sound.stream = REACTIONS[last_reaction].sound
	reaction_sound.play()
	preview_tween = MenuTween.create(self)
	REACTIONS[last_reaction].motion.play(self, preview_tween)
	preview_tween.tween_callback(play_idle)


func _reset_preview() -> void:
	position = rest
	rotation = 0.0
	animation = &"idle_south"
	frame = 0


func play_idle() -> void:
	_reset_preview()
	preview_tween = Idle.play(self)


func stop_preview() -> void:
	reaction_sound.stop()
	burst.stop()
	preview_tween.kill()
