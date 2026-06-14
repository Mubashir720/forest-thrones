extends PlayerState

func physics_update(_delta: float) -> void:
    var input_dir = Vector2.ZERO
    if Input.is_action_pressed("move_right"): input_dir.x += 1
    if Input.is_action_pressed("move_left"): input_dir.x -= 1
    if Input.is_action_pressed("move_down"): input_dir.y += 1
    if Input.is_action_pressed("move_up"): input_dir.y -= 1
    
    if input_dir == Vector2.ZERO:
        player.state_machine.transition_to("idle")
        return
        
    input_dir = input_dir.normalized()
    
    # Convert input vector to Isometric coordinates
    var iso_vel = Vector2.ZERO
    iso_vel.x = (input_dir.x - input_dir.y)
    iso_vel.y = (input_dir.x + input_dir.y) * 0.5
    iso_vel = iso_vel.normalized()
    
    player.set_face_direction(iso_vel)
    
    # Apply HP state speed modifiers
    var speed_mod = 1.0
    var hp_state = player.stats.state
    var stats_enum = player.stats.HPState
    if hp_state == stats_enum.WOUNDED:
        speed_mod = 0.8 # -20%
    elif hp_state == stats_enum.CRITICAL:
        speed_mod = 0.6 # -40%
        
    var terrain_mod = player.get_terrain_speed_mod()
    
    player.velocity = iso_vel * player.base_speed * speed_mod * terrain_mod
    player.move_and_slide()
