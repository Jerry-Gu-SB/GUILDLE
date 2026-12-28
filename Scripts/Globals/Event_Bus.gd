extends Node

@warning_ignore_start("unused_signal")
## Params: Enums.BUTTON_TYPE, perfect: bool
signal sonic_boom(button: Enums.BUTTON_TYPE, perfect: bool)

## Params: Enums.BUTTON_TYPE, perfect: bool
signal flash_kick(button: Enums.BUTTON_TYPE, perfect: bool)

## Params: Enums.BUTTON_P_OR_K, Enums.BUTTON_TYPE
signal bubble_hit(global_pos: Vector2, button_p_or_k: Enums.BUTTON_P_OR_K, button_strength: Enums.BUTTON_TYPE, perfect: bool)

signal game_over()
