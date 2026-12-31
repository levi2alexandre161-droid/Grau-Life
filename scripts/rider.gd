extends Skeleton3D
const Art = preload("res://scripts/art.gd")
const LINKS = [-1,0,0,2,0,4,0,6,0,8]
var limbs = []
var bodies = []
var joints = []
var stride = 0.0
var turn=0.0
var tuck=0.0
var lean=0.0
var fork=0.0
var landing=0.0
var support=0.0
var braking=0.0
var breathing=0.0
var bend=0.0
var tips={}
var detailed=false
var kit
var complexion=0
var closed=false
var worn=true
var gesture=0.0
var pull=0.0
var slide=0.0
var step_side=1
var landing_bend=0.0
var airborne=false
var inertia=Vector3.ZERO
var body_velocity=Vector3.ZERO
var wrist=0.0
var previous_impact=0.0
var anchors=[]

func reset_body():
	inertia=Vector3.ZERO
	body_velocity=Vector3.ZERO
	wrist=0
	pull=0
	slide=0
	previous_impact=0
	landing=0


func follow(g,dt):
	# Damped upper body, expressed in the local frame of the motorcycle.
	var response=1-exp(-dt*9)
	var drive=g.ride
	var balance_input=clampf(Input.get_axis("front","back")+g.hud.trim,-1,1)
	pull=lerpf(pull,balance_input*smoothstep(10,38,g.pitch),response)
	slide=lerpf(slide,drive.rear*g.steer*smoothstep(7,12,g.speed) if g.pitch<3 else 0.0,response)
	var target=Vector3(-drive.roll*.08,-absf(g.load_shift)*.024,g.load_shift*.085)
	target.y+=clampf(g.spring_speed.y*.033,-.047,.047)
	if drive.impact>previous_impact: body_velocity.y-=(drive.impact-previous_impact)*1.65
	previous_impact=drive.impact
	var step=minf(dt,.033)
	body_velocity+=((target-inertia)*119-body_velocity*16)*step
	inertia=(inertia+body_velocity*step).clamp(Vector3.ONE*-.12,Vector3.ONE*.12)
	wrist=lerpf(wrist,drive.power*.48,response)
	turn=lerpf(turn,g.ride.yaw_rate*.24,response)
	support=move_toward(support,1-smoothstep(.15,2.5,g.speed+g.ride.reverse*3),dt*4.8)
	braking=lerpf(braking,g.ride.rl/38.0,response)
	tuck=lerpf(tuck,clampf(g.speed/42+g.load_shift*.26,0,1),response)
	lean=lerpf(lean,g.ride.roll,response)
	fork=g.ride.fork_angle
	landing=lerpf(landing,g.ride.impact,1-exp(-dt*21))
	bend=lerpf(bend,clampf(g.load_shift,-1,1),response)

# The joint lies in the plane formed by the endpoint and the bend pole.
func joint(a,b,pole,length):
	var axis=(b-a).normalized()
	var outward=pole.slide(axis).normalized()
	var reach_sq=a.distance_squared_to(b)*.25
	return (a+b)*.5+outward*sqrt(maxf(.001,length*length-reach_sq))

var chair=0.0
var surf=0.0
var stand = 0.0
var side = 0.0
var blend = 1.0
var salute=0.0
var wings=0.0
const SWATCHES=["ff6028","00dbc0","277aff","fece24","be58f0","f8faff","172038"]
const NAMES=["Fogo","Menta","Azul","Sol","Uva","Neve","Grafite"]
var helmet=0
var jacket=1
var pants=6
var shoes=6

func outfit(settings):
	complexion=clampi(settings.get_value("pilot","complexion",0),0,3)
	worn=settings.get_value("pilot","worn",true)
	closed=settings.get_value("pilot","closed",false)
	pants=clampi(settings.get_value("pilot","pants",6),0,6)
	shoes=clampi(settings.get_value("pilot","shoes",6),0,6)
	for i in [4,5,8,9]: limbs[i].get_child(0).material_override.albedo_color=Color(SWATCHES[pants])
	for i in [5,9]: tips[i].get_child(0).material_override.albedo_color=Color(SWATCHES[shoes])
	helmet=clampi(settings.get_value("pilot","helmet",0),0,SWATCHES.size()-1)
	jacket=clampi(settings.get_value("pilot","jacket",5),0,SWATCHES.size()-1)
	if kit: kit.tint(self)
	else: limbs[1].get_child(0).material_override.albedo_color=Color(SWATCHES[helmet])
	for i in [2,6]: limbs[i].get_child(0).material_override.albedo_color=Color(SWATCHES[jacket])
	limbs[0].get_child(1).material_override.albedo_color=Color(SWATCHES[jacket])
	limbs[0].get_child(0).material_override.albedo_color=Color(SWATCHES[jacket]).darkened(.53)


func _ready():
	for i in LINKS.size():
		add_bone(["spine","helmet","armL","forearmL","thighL","shinL","armR","forearmR","thighR","shinR"][i])
		set_bone_parent(i,LINKS[i])
		var n = BoneAttachment3D.new()
		add_child(n)
		n.bone_idx=i
		limbs.append(n)
		var width = [.39,.33,.14,.12,.17,.14,.14,.12,.17,.14][i]
		var color = ["183449","ff6028","00dbc0","173045","24283d","131d30","00dbc0","173045","24283d","131d30"][i]
		Art.part(n,Vector3.ZERO,Vector3(width,1,.28 if i==0 else width),color,2 if i==1 else 1)
		if i==1:
			Art.part(n,Vector3(0,0,-.11),Vector3(.32,.49,.16),"122037",2)
		if i in [4,8]:
			Art.part(n,Vector3(0,-.14,-.055),Vector3(.17,.154,.105),"202637",2)
		if i in [2,6]:
			Art.part(n,Vector3(0,.11,0),Vector3(.167,.17,.17),"293446",2)
		if i==0:
			Art.part(n,Vector3(0,.16,0),Vector3(.4,.15,.3),"00dbc0",1)
			for side_sign in [-1,1]:
				Art.part(n,Vector3(side_sign*.09,.074,.144),Vector3(.15,.043,.017),"e9eeed").rotation.z=side_sign*.34
			Art.part(n,Vector3(0,-.2,0),Vector3(.406,.053,.285),"151c23",1)

		if i in [3,5,7,9]:
			var shoe=i in [5,9]
			var tip=Node3D.new()
			n.add_child(tip)
			tips[i]=tip
			Art.part(tip,Vector3(0,0,-.05 if shoe else 0),Vector3(.15,.128,.28 if shoe else .17),"131928",2)
			if shoe: Art.part(tip,Vector3(0,-.047,-.05),Vector3(.14,.035,.25),"dce6eb")
		if i==1 and not detailed:
			Art.part(n,Vector3(0,-.086,-.115),Vector3(.265,.08,.14),"141b2b",2)
			Art.part(n,Vector3(0,.035,-.184),Vector3(.21,.019,.015),"54dced")

	if detailed:
		kit=preload("res://scripts/kit.gd").new()
		kit.dress(self)
		kit.tint(self)

func pose(dt,walk,pace,air,mount,style,pitch,dip,pain):
	stride+=dt*minf(12,pace*2.8)
	breathing+=dt*3.7
	if airborne and walk and not air: landing_bend=.12
	airborne=air
	landing_bend=move_toward(landing_bend,0,dt*.46)
	if walk:
		support=0
		braking=0
		turn=0
		tuck=0
		lean=0
		pull=0
		slide=0
		landing=0
		bend=0
		fork=0
	chair=move_toward(chair,float(style==5),dt*2.8)
	surf=move_toward(surf,float(style==6),dt*2.3)
	salute=move_toward(salute,float(style==3),dt*3.8)
	wings=move_toward(wings,float(style==4),dt*3.8)
	stand=move_toward(stand,float(style==1),dt*3)
	side=move_toward(side,float(style==2),dt*3)
	var swing=sin(stride)*min(1.0,pace*.4)
	var rise=sin(mount*PI)
	var hip=Vector3(.14*side-.058*lean,.945+.21*stand+.18*rise,-.4-.065*stand+.055*bend).lerp(Vector3(0,.87+.04*abs(swing),0),mount)
	hip+=Vector3(0,.025*chair+.63*surf,.16*chair-.065*surf)
	hip+=Vector3(-.055*support,.06*braking,.13*braking)*(1-mount)
	hip.y-=dip+pain*.49+.047*landing+.055*float(air)
	hip+=Vector3(.09*slide,0,.065*pull)
	var fold=-.34*pull-.51*surf-.28*chair+.52+tuck*.24+pitch*.005+landing*.19-.12*bend
	var shoulder=hip+Vector3(side*.13-lean*.13,.56*cos(fold)-.12*pain,-.56*sin(fold)-pain*.25)
	shoulder+=inertia*(1-mount)
	shoulder.y+=sin(breathing)*.008
	if walk:
		hip.y-=landing_bend
		shoulder=hip+Vector3(.032*swing+.13*pain,.54-.16*pain+.009*sin(breathing),-.028*pace-.28*pain-landing_bend)
		if air: shoulder.z-=.08
	var neck=Vector3(0,.371,-.064).rotated(Vector3.RIGHT,-deg_to_rad(pitch)*.68)

	var lines=[[hip,shoulder],[shoulder,shoulder+neck]]
	for s in [-1,1]:
		var arm=shoulder+Vector3(s*.17,0,0)
		var grip=Vector3(0,1.05,-1.14)+Vector3(s*.33,0,0).rotated(Vector3.UP,fork)
		var hand=grip.lerp(arm+Vector3(s*.06,-.53,s*swing*.29),mount)
		if s<0: hand=hand.lerp(arm+Vector3(-.49,.35,.08),salute)
		hand=hand.lerp(arm+Vector3(s*.62,.1,.04),surf)
		if walk and air: hand=arm+Vector3(.24*s,-.25,-.24)
		hand=hand.lerp(shoulder+Vector3(s*.16,.2,-.07),gesture)
		hand=hand.lerp(shoulder+Vector3(s*.16,.21 if s<0 else -.19,-.13),pain)
		var elbow=joint(arm,hand,Vector3(s*.55,-1,.65),.34)
		var foot=Vector3(s*.25,.36,-.49).lerp(Vector3(s*.14,.07,-s*swing*.35),mount)
		if s<0: foot=foot.lerp(Vector3(-.34,.075+dip,-.41),support*(1-mount))
		foot=foot.lerp(hip+Vector3(.89*s,-.13,-.15),wings)
		foot=foot.lerp(Vector3(s*.32,1.03,-1.06),chair)
		foot=foot.lerp(Vector3(s*.09,.963,-.37+s*.157),surf)
		if s==step_side: foot.y+=rise*1.03
		if slide*s>0: foot+=Vector3(.18*slide,-.18*absf(slide),-.35*absf(slide))
		if air and walk: foot.y+=.24
		foot.y+=max(0.0,cos(stride)*s)*abs(swing)*.24*mount
		var thigh=hip+Vector3(.12*s,0,0)
		var knee=joint(thigh,foot,Vector3(s*(.42-.31*mount),0,-1),.425)
		lines.append_array([[arm,elbow],[elbow,hand],[thigh,knee],[knee,foot]])
	anchors.clear()
	blend=minf(1,blend+dt*3)
	for i in lines.size():
		var a=lines[i][0]
		anchors.append(a)
		var b=lines[i][1]
		var basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
		if i==1:
			basis=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,-deg_to_rad(pitch)*.77)*Basis(Vector3.BACK,-lean*.48)
		var target=Transform3D(basis,(a+b)*.5)
		set_bone_global_pose(i,get_bone_global_pose(i).interpolate_with(target,blend))
		limbs[i].get_child(0).scale.y=a.distance_to(b)+.04
		if i==1: limbs[i].get_child(1).scale.y=.15
		if i==0: limbs[i].get_child(1).scale.y=.08
		if tips.has(i):
			tips[i].position=Vector3.UP*a.distance_to(b)*.5
			tips[i].basis=basis.inverse()
			if i in [3,7] and not walk:
				tips[i].basis*=Basis(Vector3.UP,fork)*Basis(Vector3.RIGHT,-wrist if i==7 else 0.0)

func crash(world,impulse):
	for i in limbs.size():
		var b=RigidBody3D.new()
		world.add_child(b)
		b.global_transform=global_transform*get_bone_global_pose(i)
		b.global_position.y+=.22
		b.collision_layer=4
		b.collision_mask=1
		b.mass=[29.0,5.0,2.6,1.8,8.7,4.4,2.6,1.8,8.7,4.4][i]
		b.linear_damp=1.7
		b.angular_damp=3
		b.continuous_cd=true
		b.linear_velocity=impulse
		var w=.29 if i<2 else .13
		Art.collider(b,Vector3.ZERO,Vector3(w,limbs[i].get_child(0).scale.y,w))
		bodies.append(b)
		if i:
			var pin=PinJoint3D.new()
			world.add_child(pin)
			pin.global_position=global_transform*anchors[i]+Vector3.UP*.22
			pin.node_a=pin.get_path_to(b)
			pin.node_b=pin.get_path_to(bodies[LINKS[i]])
			joints.append(pin)

func simulate():
	var speed=0.0
	for i in bodies.size():
		set_bone_global_pose(i,global_transform.affine_inverse()*bodies[i].global_transform)
		speed=maxf(speed,bodies[i].linear_velocity.length())
	return speed

func release():
	for n in joints+bodies: n.queue_free()
	bodies.clear()
	joints.clear()
	blend=0
