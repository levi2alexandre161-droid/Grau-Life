extends Node3D
const Art=preload("res://scripts/art.gd")
enum State {RIDE, WHEELIE, TRICK, FALL, RAGDOLL, PAIN, RISE, OFF, WALK, RUN, JUMP, ON}
@export var max_speed=43.0
@export var fall_angle=79.0
@export var impact_limit=9.0
@export var pump_strength=.105
@export var spring=145.0
@export var damping=16.0
const SPAWN=Vector3(2.7,.015,96)
var city=preload("res://scripts/city.gd").new()
var rider=preload("res://scripts/rider.gd").new()
var hud=preload("res://scripts/hud.gd").new()
var bike=CharacterBody3D.new()
var walker=CharacterBody3D.new()
var pivot=Node3D.new()
var camera=Camera3D.new()
var frame
var wheels
var cockpit=preload("res://scripts/cockpit.gd").new()
var first=false
var state=State.RIDE
var elapsed=0.0
const Ride=preload("res://scripts/dynamics.gd")
var ride=Ride.new()
var balance=preload("res://scripts/balance.gd").new()
var speed=0.0
var steer=0.0
var pitch=0.0
var omega=0.0
const POSES=["Sentado","Em pé","Lateral","Uma mão","Asa","Cadeira","Surfe"]
var career=preload("res://scripts/career.gd").new()
var homes=preload("res://scripts/homes.gd").new()
var load_shift=0.0
var traffic=preload("res://scripts/traffic.gd").new()
var style=0
var combo=[]
var pose_time=0.0
var best_combo=0

func count_pose(dt):
	if speed<8 or pitch<32 or pitch>70:
		pose_time=0
		return
	pose_time+=dt
	if pose_time>=.3 and not combo.has(style):
		combo.append(style)

func combo_bonus():
	return 50*combo.size()*(combo.size()-1)

var compression=Vector2.ZERO
var spring_speed=Vector2.ZERO
var timer=0.0
var points=0.0
var best_time=0.0
var best_score=0
var settings=ConfigFile.new()
var safe=SPAWN
var safe_yaw=0.0
var cam_pos=Vector3.ZERO
var bike_shape
var walker_shape
var exit_pos
var stunt_note=""
var note_time=0.0
var garage=preload("res://scripts/garage.gd").new()
var tour=preload("res://scripts/exploration.gd").new()
var throttle=0.0
var lifting=false
var lift_locked=false
var sound=true

func cancel_lift():
	if lifting: ride.power=0
	lifting=false
	throttle=0
	lift_locked=Input.is_action_pressed("lift")

var replay=preload("res://scripts/replay.gd").new()
var group=preload("res://scripts/group.gd").new()
var sparks=CPUParticles3D.new()
var motor=preload("res://scripts/motor.gd").new()
var school=preload("res://scripts/school.gd").new()
var avenue=preload("res://scripts/avenue.gd").new()
var streak=0.0
var multiplier=1.0
var distance=0.0

func balanced():
	return absf(pitch-54)<=5 and absf(omega)<24

func restart(challenge):
	career.cancel()
	homes.inside=false
	homes.room.hide()
	homes.markers.visible=not challenge
	avenue.stop()
	if rider.bodies.size(): rider.release()
	finish(false)
	school.stop()
	points=0
	note_time=0
	safe=SPAWN
	safe_yaw=0
	recover()
	if challenge: avenue.start(bike.position)
	traffic.refresh()
	hud.open("")

func _ready():
	settings.load("user://life.cfg")
	balance.load_profile(settings)
	best_combo=settings.get_value("stats","combo",0)
	best_score=settings.get_value("stats","score",0)
	best_time=settings.get_value("stats","time",0.0)
	add_child(city)
	add_child(career)
	career.setup(self)
	add_child(homes)
	homes.setup(self)
	add_child(avenue)
	add_child(school)
	add_child(tour)
	tour.setup(self)
	city.setup_lighting(self)
	add_child(motor)
	bike.add_child(sparks)
	sparks.emitting=false
	sparks.position=Vector3(0,.043,.38)
	sparks.amount=30
	sparks.lifetime=.23
	sparks.direction=Vector3(0,.46,1)
	sparks.spread=25
	sparks.initial_velocity_min=2
	sparks.initial_velocity_max=6
	sparks.gravity=Vector3.DOWN*12
	sparks.mesh=BoxMesh.new()
	sparks.mesh.size=Vector3(.018,.018,.115)
	sparks.mesh.material=StandardMaterial3D.new()
	sparks.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	sparks.mesh.material.albedo_color=Color("ffbd42")
	sound=settings.get_value("ui","sound",true)
	avenue.record=settings.get_value("avenue","best",0)
	add_child(bike)
	add_child(walker)
	for body in [bike,walker]:
		body.collision_layer=2
		body.collision_mask=1
	walker.collision_mask=3
	bike_shape=Art.collider(bike,Vector3(0,.81,-.73),Vector3(.62,1.54,2))
	for i in 2:
		var volume=CollisionShape3D.new()
		volume.shape=SphereShape3D.new()
		volume.shape.radius=.307
		bike.add_child(volume)
		volume.position=Vector3(0,.32,-1.46*i)
		wheel_shapes.append(volume)
	walker_shape=Art.collider(walker,Vector3(0,.86,0),Vector3(.51,1.72,.51))
	walker_shape.disabled=true
	bike.position=SPAWN
	bike.add_child(pivot)
	cockpit.load_options(settings)
	garage.load_selection(settings)
	garage.equip(self)
	rider.detailed=true
	add_child(rider)
	rider.outfit(settings)
	add_child(traffic)
	traffic.setup(self)
	add_child(camera)
	camera.near=.06
	camera.far=410
	hud.game=self
	add_child(hud)
	add_child(group)
	place_rider(0,0)
	update_camera(1)
	showroom()

func showroom():
	camera.fov=70
	camera.position=SPAWN+Vector3(2.65,1.38,.65)
	camera.look_at(SPAWN+Vector3(-.42,.93,.34))

func change(next):
	state=next
	elapsed=0

func riding():
	return state<=State.TRICK

func save_stats():
	settings.set_value("stats","score",best_score)
	settings.set_value("stats","time",best_time)
	settings.save("user://life.cfg")

func finish(landed=true):
	if timer>0:
		replay.finish(self,landed)
		if school.active:
			school.finish(landed)
		else:
			best_time=maxf(best_time,timer)
			if landed:
				tour.record(int(distance))
				if not avenue.active and group.room!="": group.best=maxf(group.best,timer)
				points+=combo_bonus()
				career.landing(distance,combo.size(),points)
				best_combo=maxi(best_combo,combo.size())
				settings.set_value("stats","combo",best_combo)
			else: points*=.5
			best_score=maxi(best_score,int(points))
			stunt_note="%d m   +%d pts"%[int(distance),int(points)]
			if landed and combo.size()>1: stunt_note="%d poses   +%d pts"%[combo.size(),int(points)]
			if not landed: stunt_note="Interrompido   +%d pts"%int(points)
			note_time=2.5
		balance.finish(self,landed)
		if not school.active: save_stats()
	combo.clear()
	pose_time=0
	timer=0
	style=0
	streak=0
	multiplier=1
	distance=0

func crash():
	if career.route>=0:
		career.cancel()
		career.message("Entrega interrompida")
	cancel_lift()
	finish(false)
	skid=-bike.basis.z*minf(speed*.61,16)
	fallen=true
	on_foot_recovery=false
	change(State.FALL)
	rider.crash(self,-bike.basis.z*minf(speed*.52,13)+Vector3.UP*2)
	speed=0
	omega=0

func recover():
	balance.result_time=0
	fallen=false
	helmet_time=0
	rider.gesture=0
	skid=Vector3.ZERO
	rider.reset_body()
	replay.recording=false
	ride=Ride.new()
	frame.position.y=0
	frame.rotation.x=0
	for wheel in wheels: wheel.position.y=.32
	load_shift=0
	cancel_lift()
	if traffic.occupied(safe):
		safe=SPAWN
		safe_yaw=0
	bike.position=safe
	bike.rotation.y=safe_yaw
	bike.velocity=Vector3.ZERO
	pivot.rotation=Vector3.ZERO
	pivot.position=Vector3.ZERO
	wheel_contact()
	compression=Vector2.ZERO
	spring_speed=Vector2.ZERO
	speed=0
	pitch=0
	omega=0
	steer=0
	combo.clear()
	pose_time=0
	timer=0
	style=0
	walker_shape.disabled=true
	change(State.RIDE)
	place_rider(0,0)
	update_camera(1)

func clear_at(p,shape):
	var query=PhysicsShapeQueryParameters3D.new()
	query.shape=shape.shape
	query.transform=Transform3D(bike.basis,p+bike.basis*shape.position)
	query.collision_mask=1
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func dismount():
	if speed>.4 or ride.reverse>.4 or ride.rl>1 or pitch>0: return
	for s in [-1,1]:
		var pos=bike.position+bike.basis*Vector3(s*1.04,.04,-.44)
		if clear_at(pos,walker_shape):
			rider.step_side=-s
			exit_pos=pos
			walker.position=pos
			walker.rotation=bike.rotation
			walker.velocity=Vector3.ZERO
			speed=0
			change(State.OFF)
			return

func _physics_process(dt):
	if hud.page!="":
		return
	elapsed+=dt
	note_time-=dt
	balance.result_time=maxf(0,balance.result_time-dt)
	city.workshop.tick(self,dt)
	if homes.inside:
		if Input.is_action_just_pressed("cam"): first=!first
		if Input.is_action_just_pressed("mount") or Input.is_action_just_pressed("reset"):
			homes.leave()
			return
		walk(dt)
		update_camera(dt)
		return
	if school.active:
		if Input.is_action_just_pressed("reset"):
			school.start(school.lesson)
			return
		if school.delay>=0:
			school.tick(dt)
			if hud.page!="": return
	else:
		career.tick(dt)
		traffic.tick(dt)
		tour.tick(dt)
	if not Input.is_action_pressed("lift"): lift_locked=false
	if avenue.active and state==State.PAIN and elapsed>.7:
		avenue.complete(self,false)
		return
	if Input.is_action_just_pressed("cam"): first=!first
	if Input.is_action_just_pressed("reset") and (state==State.PAIN or riding() or state in [State.WALK,State.RUN]):
		if avenue.active:
			restart(true)
			return
		finish(false)
		if state==State.PAIN:
			if elapsed>.62: change(State.RISE)
		else: recover()
	match state:
		State.RIDE,State.WHEELIE,State.TRICK:
			drive(dt)
			if school.active and school.delay<0:
				if riding(): school.tick(dt)
				else:
					school.verdict="Queda"
					school.delay=.85
			if avenue.active and riding(): avenue.tick(self)
		State.OFF,State.ON:
			var entering=state==State.ON
			var t=smoothstep(.24 if entering else 0,.84,elapsed)
			if entering and fallen:
				pivot.rotation.z=1.32*(1-smoothstep(0,.24,elapsed))
				pivot.position=Vector3.UP*.32-pivot.basis.y*.32
				if elapsed>=.24:
					fallen=false
					pitch=0
					ride=Ride.new()
					rider.reset_body()
					ride.suspension(self,dt)
					wheel_contact()
			place_rider(dt,t if state==State.OFF else 1-t)
			if entering and elapsed<.24:
				var progress=smoothstep(0,.24,elapsed)
				rider.position=entry_start.lerp(exit_pos,progress)
				rider.rotation=Vector3(0,lerp_angle(entry_yaw,bike.rotation.y,progress),0)
			if elapsed>=.84:
				walker_shape.disabled=state==State.ON
				change(State.WALK if state==State.OFF else State.RIDE)
		State.WALK,State.RUN,State.JUMP:
			walk(dt)
		State.FALL,State.RAGDOLL:
			slide_bike(dt)
			var settled=rider.simulate()<.36
			if state==State.FALL and elapsed>.32: change(State.RAGDOLL)
			elif state==State.RAGDOLL and ((settled and elapsed>.45 and skid.is_zero_approx()) or elapsed>4):
				var p=rider.bodies[0].global_position
				p.y=.02
				if not clear_at(p,walker_shape): p=safe
				var old=rider.global_transform
				rider.position=p
				for i in 10: rider.set_bone_global_pose(i,rider.global_transform.affine_inverse()*old*rider.get_bone_global_pose(i))
				rider.release()
				change(State.PAIN)
		State.PAIN,State.RISE:
			var pain=1.0 if state==State.PAIN else 1-smoothstep(0,.85,elapsed)
			rider.pose(dt,true,0,false,1,0,0,0,pain)
			if not school.active and not avenue.active and state==State.PAIN and elapsed>.62 and (Input.is_action_just_pressed("mount") or elapsed>7):
				on_foot_recovery=true
				change(State.RISE)
			if state==State.RISE and elapsed>.9:
				if on_foot_recovery: stand_up()
				else: recover()
	sparks.emitting=riding() and pitch>=72 and speed>7
	if sparks.emitting: points+=dt*195
	motor.update_motor(self,dt)
	update_camera(dt)

func drive(dt):
	if school.active and school.delay>=0:
		speed=move_toward(speed,0,dt*14)
		bike.position-=bike.basis.z*speed*dt
		ride.suspension(self,dt)
		place_rider(dt,0)
		replay.capture(self)
		return
	if Input.is_action_just_pressed("mount") and not avenue.active and not school.active:
		dismount()
		if not riding(): return
	var brake=Input.get_action_strength("brake")
	if brake>0: cancel_lift()
	var held=not lift_locked and Input.is_action_pressed("lift")
	var gas=Input.get_action_strength("gas")
	if lifting and not held:
		ride.power=minf(ride.power,gas)
		omega=minf(omega,0)
	lifting=held
	throttle=0 if brake>0 else maxf(float(held),gas)
	ride.advance(self,dt,throttle,brake)
	var actual_velocity=ride.steer_bike(self,dt,Input.get_axis("left","right"))
	var motion=actual_velocity*dt
	var hit=bike.move_and_collide(motion)
	if hit:
		var impact=traffic.impact(hit,actual_velocity)
		if impact>impact_limit:
			crash()
			return
		bike.move_and_collide(hit.get_remainder().slide(hit.get_normal()))
		speed=maxf(0,speed-impact)
		if speed<.2 and throttle:
			bike.move_and_collide(hit.get_normal()*.05)
	if speed>2 and pitch==0 and absf(steer)<.15 and not hit and clear_at(bike.position-bike.basis.z*3,bike_shape):
		safe=bike.position
		safe_yaw=bike.rotation.y
	if pitch==0 and timer==0: balance.active=balance.mode(self)
	ride.wheelie(self,dt,held and speed>3,clampf(Input.get_axis("front","back")+hud.trim,-1,1),brake)
	if pitch>=fall_angle or (pitch>67 and absf(steer)>.94 and speed>25):
		crash()
		return
	if pitch==0 and timer>0: finish()
	if pitch>4 or (pitch>0 and timer>0):
		if timer==0:
			points=0
			note_time=0
		balance.result_time=0
		balance.sample(self,dt)
		timer+=dt
		distance+=dt*speed
		streak=maxf(0,streak+dt*(1 if balanced() else -1.6))
		multiplier=1+minf(streak*.4,1.5)+style*.25
		points+=dt*multiplier*(40+maxf(0,100-absf(pitch-54)*4-absf(omega)*.3))
		if Input.is_action_just_pressed("trick") and speed>8 and pitch>32 and pitch<70 and absf(omega)<36:
			if Input.is_action_pressed("bounce"):
				choose_pose(6 if style==5 else 5)
			else:
				choose_pose((style+1)%5 if style<5 else 0)
			pose_time=0
		if speed<7 or pitch<26 or pitch>74 or (style==6 and speed<9): style=0
		count_pose(dt)
	state=State.TRICK if style else (State.WHEELIE if pitch>0 else State.RIDE)
	pivot.basis=Basis(Vector3.BACK,ride.roll-rider.side*.12)*Basis(Vector3.RIGHT,deg_to_rad(pitch))
	pivot.position=Vector3.UP*.32-pivot.basis.y*.32
	ride.stoppie(self,dt,brake)
	ride.suspension(self,dt)
	wheel_contact()
	place_rider(dt,0)
	replay.capture(self)

func bump(p):
	if absf(p.x)>5.5: return 0.0
	return .16*cos(minf(PI/2,absf(absf(p.z)-33)*1.08))

func place_rider(dt,t):
	rider.follow(self,dt)
	rider.global_transform=frame.global_transform
	if t>0:
		rider.position=rider.position.lerp(exit_pos,t)
		rider.position.y+=sin(t*PI)*.085
		rider.rotate_y(-signf((exit_pos-bike.position).dot(bike.basis.x))*sin(PI*t)*.34)
	rider.pose(dt,false,0,false,t,style,pitch,compression.y*.35,0)

func walk(dt):
	helmet_step(dt)
	var dir=0.0 if helmet_time>0 else Input.get_axis("brake","gas")
	walker.rotation.y-=Input.get_axis("left","right")*dt*3
	var run=Input.is_action_pressed("sprint")
	var v=-walker.basis.z*dir*(6 if run else 3)
	walker.velocity.x=v.x
	walker.velocity.z=v.z
	walker.velocity.y-=19*dt
	if helmet_time==0 and walker.is_on_floor() and Input.is_action_just_pressed("jump"): walker.velocity.y=6
	walker.move_and_slide()
	state=State.JUMP if not walker.is_on_floor() else (State.RUN if run and dir else State.WALK)
	rider.global_transform=walker.global_transform
	rider.pose(dt,true,v.length(),state==State.JUMP,1,0,0,0,0)
	if Input.is_action_just_pressed("mount"): board()

func focus():
	if rider.bodies.size(): return rider.bodies[0].global_position
	if not riding(): return rider.position
	return bike.position

var cam_turn=0.0
var cam_dip=0.0
func update_camera(dt):
	var response=1-exp(-dt*6)
	cam_turn=lerpf(cam_turn,clampf(ride.yaw_rate,-1,1) if riding() else 0.0,response)
	cam_dip=lerpf(cam_dip,ride.body_height.y*.35-ride.impact*.055 if riding() else 0.0,response)

	var mounting=state in [State.ON,State.OFF]
	var onboard=first and riding()
	var lens=cockpit.width+speed*.14 if onboard else 65+speed*.34
	camera.fov=lerpf(camera.fov,lens,1-exp(-dt*10))
	if riding(): cockpit.tick(self)
	var basis=bike.basis if riding() else rider.basis
	var target=focus()+Vector3.UP*(1.17+pitch*.007 if riding() else .85)
	var desired=target+basis.z*(3.85+speed*.022)+Vector3.UP*1.08+basis.x*pitch*.032
	if riding():
		target+=basis.x*(-cam_turn*(.34+.016*speed))+Vector3.UP*cam_dip
		desired+=Vector3.UP*ride.impact*.12
	var fp=first and (riding() or state in [State.WALK,State.RUN,State.JUMP] or mounting)
	rider.limbs[1].visible=not fp
	for sleeve in rider.kit.sleeves: sleeve.visible=onboard and rider.surf<.1
	for index in [0,2,4,5,6,8,9]: rider.limbs[index].visible=not onboard
	if hud.look_id==-2 and (state!=State.WALK or walker.velocity.length_squared()>.1):
		cockpit.aim=Vector2.ZERO
	orbit=orbit.lerp(cockpit.aim,1-exp(-dt*10))
	if not fp:
		desired=target+(desired-target).rotated(basis.x,orbit.y*.75).rotated(Vector3.UP,orbit.x)
	if onboard:
		for leg in [4,5,8,9]: rider.limbs[leg].visible=orbit.y<-.18
		desired=cockpit.position_eye(self,dt)
		target=desired+cockpit.sight(self)*6
		cam_pos=desired
	elif fp:
		desired=rider.global_transform*rider.get_bone_global_pose(1).origin-basis.z*.2
		target=desired+(basis*Basis(Vector3.UP,orbit.x)*Basis(Vector3.RIGHT,orbit.y-.1)*Vector3.FORWARD)*6
		if mounting:
			var weight=smoothstep(.25,.84,elapsed) if state==State.ON else 1-smoothstep(0,.65,elapsed)
			desired=desired.lerp(cockpit.position_eye(self,dt),weight)
			target=target.lerp(desired+cockpit.sight(self)*6,weight)
			for index in [0,2,6]: rider.limbs[index].visible=weight<.3
		cam_pos=desired
	else:
		cam_pos=cam_pos.lerp(desired,1-exp(-dt*11))
		if riding(): cam_pos-=basis.z*speed*dt*.68
	if first and state==State.FALL:
		# Brief pitch impulse, then give the chase camera a stable target.
		target.y+=sin(PI*clampf(elapsed/.32,0,1))*1.35
	var ray=PhysicsRayQueryParameters3D.create(target,cam_pos,1)
	if fp: ray.from=focus()+Vector3.UP*1.25
	var hit=get_world_3d().direct_space_state.intersect_ray(ray)
	camera.position=hit.position+hit.normal*.18 if hit else cam_pos
	if camera.position.distance_to(target)>.02: camera.look_at(target)
	if riding(): camera.rotate_object_local(Vector3.BACK,ride.roll*(cockpit.roll_gain if fp else .065))

var helmet_time=0.0
var orbit=Vector2.ZERO
var skid=Vector3.ZERO
var fallen=false
var on_foot_recovery=false
var wheel_shapes=[]
var entry_start=Vector3.ZERO
var entry_yaw=0.0

func helmet_step(dt):
	if Input.is_action_just_pressed("helmet_toggle") and state==State.WALK and helmet_time==0:
		helmet_time=1.2
	if helmet_time<=0: return
	var before=helmet_time
	helmet_time=maxf(0,helmet_time-dt)
	rider.gesture=smoothstep(0,.46,minf(helmet_time,1.2-helmet_time))
	if before>.6 and helmet_time<=.6:
		settings.set_value("pilot","worn",not rider.worn)
		rider.outfit(settings)
		save_stats()

func near_bike():
	return not homes.inside and state in [State.WALK,State.RUN] and helmet_time<=0 and walker.position.distance_to(bike.position-bike.basis.z*.65)<1.9

func board():
	if not near_bike() or speed>.4: return
	var side=1 if (walker.position-bike.position).dot(bike.basis.x)>0 else -1
	var spot=bike.position+bike.basis*Vector3(.85*side,.04,-.44)
	if not clear_at(spot,walker_shape) or walker.test_move(walker.transform,spot-walker.position): return
	entry_start=walker.position
	entry_yaw=walker.rotation.y
	exit_pos=spot
	rider.step_side=-side
	walker_shape.disabled=true
	change(State.ON)

func wheel_contact():
	# The two wheel volumes follow the actual hubs, including stoppies.
	for i in 2:
		wheel_shapes[i].position=pivot.transform*wheels[i].position
	var a=wheel_shapes[0].position
	var b=wheel_shapes[1].position
	bike_shape.position=(a+b)*.5+Vector3.UP*.49
	bike_shape.shape.size=Vector3(.62,1.54,maxf(.55,absf(a.z-b.z)+.28))

func slide_bike(dt):
	if skid.length_squared()>.001:
		var hit=bike.move_and_collide(skid*dt)
		if hit: skid=skid.slide(hit.get_normal())*.55
		skid=skid.move_toward(Vector3.ZERO,dt*12)
	pivot.rotation.z=move_toward(pivot.rotation.z,1.32,dt*4)
	pivot.rotation.x=move_toward(pivot.rotation.x,0,dt*3)
	pivot.position=Vector3.UP*.32-pivot.basis.y*.32
	wheel_contact()

func stand_up():
	var p=rider.position
	for i in 17:
		var candidate=p if i==0 else p+Vector3.RIGHT.rotated(Vector3.UP,i*PI/4)*(1 if i<=8 else 2)
		if not clear_at(candidate,walker_shape): continue
		if candidate.distance_to(bike.position-bike.basis.z*.65)<1.25: continue
		walker.position=candidate
		walker.rotation=Vector3(0,rider.rotation.y,0)
		walker.velocity=Vector3.ZERO
		walker_shape.disabled=false
		rider.global_transform=walker.global_transform
		change(State.WALK)
		return
	recover()

func choose_pose(id):
	if not riding() or id<0 or id>=POSES.size(): return false
	if id!=0 and (pitch<32 or pitch>70 or absf(omega)>36 or speed<[0,8,8,8,8,9,10][id]): return false
	style=id
	pose_time=0
	return true
