class_name Courier
extends CharacterBody2D
var facing=1
var late=0.0
var early=0.0
var game
var locked=false

func _init():
	var body=CollisionShape2D.new()
	body.shape=RectangleShape2D.new()
	body.shape.size=Vector2(40,84)
	body.position.y=-42
	add_child(body)

func warp(p):
	position=p
	safe=p
	dash=0
	air=false
	immune=0.7
	cooldown=0
	refill=B.RECHARGE
	charges=3
	swing=-1
	velocity=Vector2.ZERO
	late=0
	early=0
	reset_physics_interpolation()

var swing=-1.0
var combo=0
var combo_wait=0.0
var buffer=0.0
var struck=[]
var immune=0.0
var charges=3
var refill=0.0
var cooldown=0.0
var dash=0.0
var air=false
var cast_time=0.0
var pain=0.0
var stride=0.0
var safe:Vector2
var squash=0.0

func hurt(heavy,dir):
	if dash>0 or immune>0 or game.mode!="play": return
	GameState.hp-=2 if heavy and GameState.d>0 else 1
	immune=B.IMMUNE[GameState.d]
	pain=0.22
	game.fx(position-Vector2(0,40),"hurt",6)
	if is_on_floor():
		var step_back=Vector2(64*dir,0)
		if not test_move(global_transform,step_back) and test_move(global_transform.translated(step_back),Vector2.DOWN*8):
			position+=step_back
	if GameState.hp<=0: game.die()

func reaches(p):
	if swing<0: return false
	var data=B.SWINGS[combo]
	var dx=(p.x-position.x)*facing
	return swing>=data[0] and swing<data[0]+data[1] and dx>=-28 and dx<data[4]+(18 if combo==2 and GameState.edge else 0) and abs(p.y-position.y+48)<60

func combat(dt):
	immune-=dt
	pain-=dt
	squash-=dt
	cast_time-=dt
	cooldown-=dt
	dash-=dt
	if is_on_floor(): air=false
	if GameState.dash and Input.is_action_just_pressed("dash") and cooldown<=0 and not air:
		air=true
		dash=B.DASH_TIME
		cooldown=B.COOLDOWN
		game.fx(position,"dash")
	if charges<3:
		refill-=dt
		if refill<=0:
			charges+=1
			refill=B.RECHARGE
	if GameState.magic and charges and Input.is_action_just_pressed("magic"):
		charges-=1
		cast_time=0.18
		game.shots.cast()
	buffer=0.15 if Input.is_action_just_pressed("sword") else buffer-dt
	combo_wait-=dt
	var auto=false
	if GameState.options.auto:
		for e in game.foes:
			if e.state!="defeated" and (e.position.x-position.x)*facing>0 and position.distance_to(e.position)<124: auto=true
	if swing<0 and (buffer>0 or Input.is_action_pressed("sword") or auto):
		combo=(combo+1)%3 if combo_wait>0 else 0
		swing=0
		buffer=0
		struck.clear()
		AudioManager.play_sfx("sword_swing")
	if swing>=0:
		swing+=dt
		var data=B.SWINGS[combo]
		for e in game.foes:
			var target=e.position-Vector2(clampf(e.position.x-position.x,-e.radius,e.radius),38)
			if e.state!="defeated" and not e in struck and reaches(target):
				struck.append(e)
				if e.damage(3 if combo==2 and GameState.edge else data[3]):
					refill-=0.4
					game.fx(target,"sword_hit",5 if combo==2 else 2)
		if swing>=data[0] and swing<data[0]+dt: game.strike_object(position+Vector2(facing*64,-45),false)
		if swing>=data[0]+data[1]+data[2]:
			swing=-1
			combo_wait=0.36

func step(dt):
	if locked: return
	var axis=Input.get_axis("left","right")
	if axis: facing=sign(axis)
	combat(dt)
	if dash>0:
		velocity=Vector2(facing*B.DASH,0)
		move_and_slide()
		queue_redraw()
		return
	var floor_now=is_on_floor()
	late=B.LATE if floor_now else late-dt
	early=B.EARLY if Input.is_action_just_pressed("jump") else early-dt
	velocity.x=move_toward(velocity.x,axis*B.SPEED,dt*(3400 if not axis else 2800 if floor_now else 2200))
	if early>0 and late>0:
		velocity.y=-B.JUMP
		AudioManager.play_sfx("jump")
		early=0
		late=0
	else:
		var held=Input.is_action_pressed("jump")
		if not held and velocity.y<0: velocity.y*=0.55
		velocity.y=minf(950,velocity.y+dt*B.GRAVITY*(0.5 if held and abs(velocity.y)<70 else 1.35 if velocity.y>0 else 1.0))
	if velocity.y<0 and test_move(global_transform,Vector2(0,velocity.y*dt)):
		for dx in [-10,10]:
			if not test_move(global_transform,Vector2(dx,0)) and not test_move(global_transform.translated(Vector2(dx,0)),Vector2(0,velocity.y*dt)):
				position.x+=dx
				break
	move_and_slide()
	if is_on_floor():
		if not floor_now:
			squash=0.11
			game.fx(position,"land")
		if axis:
			stride+=dt
			if stride>=0.28:
				AudioManager.play_sfx("footstep")
				stride=0
		if test_move(global_transform.translated(Vector2(facing*23,0)),Vector2.DOWN*5): safe=position
	queue_redraw()

func _draw():
	if game.test: return
	var a=Paper.new(self)
	var mode="idle"
	if abs(velocity.x)>10: mode="run"
	if not is_on_floor(): mode="jump" if velocity.y<0 else "fall"
	elif squash>0: mode="land"
	if dash>0:
		mode="dash"
		a.aura(-facing*48,-42,115,Paper.TEAL)
	if cast_time>0: mode="bolt"
	if pain>0: mode="hurt"
	if game.mode=="death": mode="death"
	modulate=Color(2,2,2,0.65) if immune>0 and fmod(immune,0.16)<0.08 else Color.WHITE
	var progress=0.0
	if swing>0: progress=clampf(swing/(B.SWINGS[combo][0]+B.SWINGS[combo][1]),0,1)
	a.courier(game.clock,Vector2.ZERO,1,facing,mode,progress,combo)
	if GameState.ember:
		a.aura(-facing*49,-85,67,Paper.GOLD)
		a.flame(-facing*49,-85,13)
	a.flush()
