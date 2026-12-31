extends RefCounted

# SI units except pitch and pitch velocity, exposed in degrees on the HUD.
const BASE=1.46
const G=9.81
const RADIUS=.32
var roll=0.0
var roll_rate=0.0
var yaw_rate=0.0
var fork_angle=0.0
var power=0.0
var pressure=0.0
var front_speed=0.0
var front_spin=0.0
var body_height=Vector2.ZERO
var impact=0.0
var brake_started_still=false
var reverse=0.0
var slip=0.0
var last_pump=0.0
var kick=0.0

func advance(g,dt,gas,brake):
	var ratio=g.speed/g.max_speed
	power=move_toward(power,gas,dt*(7 if gas>power else 12))
	if brake>0:
		if pressure==0: brake_started_still=g.speed<.1 and g.pitch==0
		power=0
	else: brake_started_still=false
	pressure=move_toward(pressure,brake,dt*(10 if brake else 15))
	var torque=transmission(g,dt,ratio)
	var drive=g.garage.ACCEL[g.garage.model]*(1.15 if g.career.has(0) else 1)
	if g.career.boost>0 and not g.avenue.active and not g.school.active: drive*=1.09
	var brakes=17.0*(1.22 if g.career.has(1) else 1)
	var traction=1-.16*absf(roll)-.08*sin(deg_to_rad(g.pitch))
	var drag=.82+3.35*ratio*ratio+.65*(1-power)*minf(1,g.speed/4)
	var mass=g.garage.MASS[g.garage.model]
	var torque_curve=1.0+[.018,-.022,.04,.065][g.garage.model]*sin(PI*rpm/LIMIT[g.garage.model])
	var force=torque*power*(drive-6.6*ratio)*traction*torque_curve
	drag*=265.0/mass
	var decel=brakes*pressure*(1-.26*sin(deg_to_rad(g.pitch)))
	var accel=force-drag-decel-rear*8.5
	if g.speed<=0: accel=maxf(0,accel)
	g.load_shift=lerpf(g.load_shift,clampf(accel/16,-1,1),1-exp(-dt*10))
	g.speed=clampf(g.speed+dt*accel,0,19.0 if g.avenue.active else (22.0 if g.school.active else g.max_speed))
	reverse=move_toward(reverse,1.45 if brake_started_still and not g.lift_locked and not Input.is_action_pressed("gas") and not g.avenue.active else 0,dt*7)
	if gas>0: reverse=0

func steer_bike(g,dt,axis):
	# Limit curvature by available tyre grip, sharing it with hard braking.
	var v=g.speed-reverse
	var response=lerpf(14,7,absf(v)/45)
	g.steer=lerpf(g.steer,axis,1-exp(-dt*response))
	var grip=14.8*sqrt(1-.62*pressure*pressure)
	var steering_lock=.51*g.garage.TURN[g.garage.model]
	var demand=-g.steer*minf(steering_lock,atan(BASE*grip/maxf(1,v*v)))
	var requested=v*tan(demand)/BASE
	var wheelie=clampf(g.pitch/55,0,1)
	requested*=1-.4*wheelie
	if g.avenue.active:
		requested=clampf(angle_difference(g.bike.rotation.y,-g.steer*.28*minf(g.speed*.25,1))*7,-1.4,1.4)
	yaw_rate=lerpf(yaw_rate,requested,1-exp(-dt*(24 if g.avenue.active else 17)))
	if absf(v)<.1: yaw_rate=0
	var old=g.bike.rotation.y
	g.bike.rotation.y+=yaw_rate*dt
	if not g.clear_at(g.bike.position,g.bike_shape):
		g.bike.rotation.y=old
		yaw_rate=0
	fork_angle=lerpf(fork_angle,lerpf(demand,-g.steer*.12,wheelie),1-exp(-dt*14))
	var lean=clampf(atan2(v*yaw_rate,G),-.74,.74)*(1-.38*wheelie)
	roll_rate+=((lean-roll)*100-17*roll_rate)*dt
	roll+=roll_rate*dt
	slip=lerpf(slip,clampf(yaw_rate*absf(v)*(.003+.006*pressure),-.15,.15),1-exp(-dt*12))
	if rear>.3 and absf(v)>7 and g.pitch<3:
		slip=lerpf(slip,-g.steer*.34*rear,1-exp(-dt*9))
	return -g.bike.basis.z.rotated(Vector3.UP,-slip)*v

func wheelie(g,dt,lift,trim,brake):
	impact=move_toward(impact,0,dt*3)
	kick=move_toward(kick,0,dt*5)
	if g.pitch<=0 and not lift:
		g.omega=0
		return
	# COM relative to the rear axle. Gravity acts on the horizontal lever,
	# drive force on the vertical lever. An assisted rider modulates torque.
	var a=deg_to_rad(g.pitch)
	var arm=.60-.042*g.rider.pull
	var x=arm*cos(a)-.59*sin(a)
	var y=.59*cos(a)+arm*sin(a)
	var drive=power*maxf(0,9.1-g.speed*.16)
	var moment=rad_to_deg((y*drive-G*x)/.91)
	var angular=0.0
	if lift and not brake and clutch<.5:
		var balance=49.3+2.3*g.load_shift+1.2*g.rider.stand
		var assist=clampf((balance-g.pitch)*17-g.omega*6.7,-780,820)
		angular=assist+.23*moment+trim*485+kick*160+surge*310-rear*395-absf(roll)*45
		# Blend after launch so the first pull remains predictable.
		var mix=smoothstep(30,48,g.pitch)
		if g.balance.active==0:
			var guided=(54-g.pitch)*24-g.omega*9+trim*360-rear*430+kick*80
			angular=lerpf(angular,guided,mix)
		elif g.balance.active==2:
			var pro=(48-g.pitch)*9-g.omega*5+.26*moment+trim*480+kick*150+surge*260-rear*420-absf(roll)*60
			angular=lerpf(angular,pro,mix)
	else:
		# Engine braking brings the front down. Damping softens ground contact.
		angular=-218-320*rear-390*pressure+minf(0,moment)*.35-g.omega*(2.5+1.8*exp(-g.pitch/12))
		if g.balance.active==0 and g.omega<0: angular-=g.omega*2.6
		if g.speed<3: angular-=190
	g.omega=clampf(g.omega+angular*dt,-165,145)
	g.pitch+=g.omega*dt
	if g.pitch<=0:
		impact=clampf(-g.omega/155,0,1)
		g.spring_speed.x-=impact*1.6
		front_speed=lerpf(front_speed,g.speed,.65)
		g.pitch=0
		g.omega=0

func suspension(g,dt):
	var back=g.bump(g.bike.position)
	var front=maxf(0,g.bump(g.bike.position-g.bike.basis.z*BASE*cos(deg_to_rad(g.pitch)))-BASE*sin(deg_to_rad(g.pitch)))
	var road=Vector2(front,back)
	var pump=float(Input.is_action_pressed("bounce"))
	if last_pump>pump: kick=1
	last_pump=pump
	var load=Vector2(-.05,.042)*g.load_shift+Vector2(.021*pressure,.008*power)
	load+=Vector2(-.02,.028)*sin(deg_to_rad(g.pitch))+Vector2.ONE*g.pump_strength*pump
	var damping=g.damping*(1.35 if g.career.has(2) else 1.0)
	g.spring_speed+=((road-load-body_height)*g.spring-g.spring_speed*damping)*dt*265.0/g.garage.MASS[g.garage.model]
	body_height+=g.spring_speed*dt
	g.compression=(road-body_height).clamp(Vector2(-.084,-.084),Vector2(.145,.145))
	body_height=road-g.compression
	g.frame.position.y=body_height.y
	g.frame.rotation.x=atan2(body_height.x-body_height.y,BASE)
	g.wheels[0].position.y=RADIUS+back
	g.wheels[1].position.y=RADIUS+front
	front_speed=move_toward(front_speed,g.speed if g.pitch<1 else 0,dt*(140 if g.pitch<1 else 1.25+pressure*14))
	g.wheels[0].rotate_x(-(g.speed-reverse)*dt/RADIUS)
	front_spin=wrapf(front_spin-front_speed*dt/RADIUS,-PI,PI)
	g.wheels[1].basis=Basis(Vector3.UP,fork_angle)*Basis(Vector3.RIGHT,front_spin)
	g.frame.get_node("Bars").rotation.y=fork_angle
	for side in [-1,1]:
		var fork=g.frame.get_node("Left" if side<0 else "Right")
		var top=Vector3(.14*side,1.04,-1.216)
		var hub=g.frame.transform.affine_inverse()*(g.wheels[1].position+Vector3(.14*side,0,0))
		fork.position=(hub+top)*.5
		fork.rotation.x=atan2(top.z-hub.z,top.y-hub.y)
		fork.scale.y=hub.distance_to(top)
	g.frame.get_node("Stop").material_override.albedo_color=Color("ff7060") if pressure>.1 or rear>.1 else Color("cd1036")

# Ratios expressed as fractions of top speed at the rev limit.
const RATIOS=[.32,.49,.65,.79,.91,1.0]
const LIMIT=[13500,9200,10600,11200]
var gear=0
var rpm=1400.0
var clutch=0.0
var rear=0.0
var cut=false
var shift=0.0
var surge=0.0
var rl=0.0
var rl_rate=0.0

func transmission(g,dt,ratio):
	var limit=LIMIT[g.garage.model]
	var before=clutch
	clutch=move_toward(clutch,Input.get_action_strength("clutch"),dt*10)
	rear=move_toward(rear,Input.get_action_strength("rear"),dt*9)
	shift=maxf(0,shift-dt)
	surge=move_toward(surge,0,dt*4)
	if shift==0 and clutch<.1:
		if gear<5 and ratio>RATIOS[gear]*.97:
			gear+=1
			shift=.085
		elif gear>0 and ratio<RATIOS[gear-1]*.82:
			gear-=1
			shift=.065
	if before>=.5 and clutch<.5:
		surge=clampf((rpm/limit-.55)*2.3,0,1)*power
	var coupled=maxf(1400+power*limit*.21,limit*ratio/RATIOS[gear])
	var free=1400+power*limit
	if cut: free=limit*.65
	rpm=move_toward(rpm,lerpf(coupled,free,clutch),dt*limit*(3.8 if cut else 1.7))
	cut=rpm>=limit or (cut and rpm>limit*.91)
	return (1-clutch)*(1+.32*surge-.18*shift/.085)*(.35 if cut else 1)

func stoppie(g,dt,brake):
	var active=brake>0 and Input.is_action_pressed("bounce") and g.pitch==0 and g.speed>(3 if rl>0 else 9)
	var target=clampf((g.speed-3)*4,0,38) if active else 0.0
	rl_rate+=((target-rl)*68-rl_rate*12)*dt
	rl+=rl_rate*dt
	if rl<=0:
		rl=0
		rl_rate=0
	if rl>0:
		var hub=Vector3(0,RADIUS,-BASE)
		g.pivot.basis=Basis(Vector3.RIGHT,-deg_to_rad(rl))
		g.pivot.position=hub-g.pivot.basis*hub
