extends PlayerState

func enter(_params: Dictionary = {}) -> void:
    player.velocity = Vector2.ZERO

func physics_update(_delta: float) -> void:
    var input_dir = Vector2.ZERO
    if Input.is_action_pressed("move_right"): input_dir.x += 1
    if Input.is_action_pressed("move_left"): input_dir.x -= 1
    if Input.is_action_pressed("move_down"): input_dir.y += 1
    if Input.is_action_pressed("move_up"): input_dir.y -= 1
    
    if input_dir != Vector2.ZERO:
        input_dir = input_dir.normalized()
        var iso_vel = Vector2.ZERO
        iso_vel.x = (input_dir.x - input_dir.y)
        iso_vel.y = (input_dir.x + input_dir.y) * 0.5
        iso_vel = iso_vel.normalized()
        player.set_face_direction(iso_vel)
        
        # GDD Section 9: Crawl speed 20 px/s
        player.velocity = iso_vel * 20.0
        player.move_and_slide()
    else:
        player.velocity = Vector2.ZERO
