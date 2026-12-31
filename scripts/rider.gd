extends Skeleton3D
const Art = preload("res://scripts/art.gd")
const LINKS = [-1,0,0,2,0,4,0,6,0,8]
var limbs = []
var bodies = []
var joints = []
var stride = 0.0
var stand = 0.0
var side = 0.0
var blend = 1.0
var salute=0.0
var wings=0.0
const SWATCHES=["ff6028","00dbc0","277aff","fece24","be58f0","f8faff","172038"]
const NAMES=["Fogo","Menta","Azul","Sol","Uva","Neve","Grafite"]
var helmet=0
var jacket=1

func outfit(settings):
	helmet=clampi(settings.get_value("pilot","helmet",0),0,SWATCHES.size()-1)
	jacket=clampi(settings.get_value("pilot","jacket",1),0,SWATCHES.size()-1)
	limbs[1].get_child(0).material_override.albedo_color=Color(SWATCHES[helmet])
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
		if i==0:
			Art.part(n,Vector3(0,.16,0),Vector3(.4,.15,.3),"00dbc0",1)

func pose(dt,walk,pace,air,mount,style,pitch,dip,pain):
	stride+=dt*pace*2.2
	salute=move_toward(salute,float(style==3),dt*3.8)
	wings=move_toward(wings,float(style==4),dt*3.8)
	stand=move_toward(stand,float(style==1),dt*3)
	side=move_toward(side,float(style==2),dt*3)
	var swing=sin(stride)*min(1.0,pace*.4)
	var rise=sin(mount*PI)
	var hip=Vector3(.17*side,.94+.26*stand+.18*rise,-.4).lerp(Vector3(0,.87+.04*abs(swing),0),mount)
	hip.y-=dip+pain*.49
	var shoulder=hip+Vector3(side*.15,.49-.12*pain,-.28*(1-mount)-pitch*.002-pain*.25)
	var lines=[[hip,shoulder],[shoulder,shoulder+Vector3(0,.34,-.08)]]
	for s in [-1,1]:
		var arm=shoulder+Vector3(s*.17,0,0)
		var hand=Vector3(s*.33,1.05,-1.14).lerp(arm+Vector3(s*.06,-.53,s*swing*.29),mount)
		if s<0: hand=hand.lerp(arm+Vector3(-.49,.35,.08),salute)
		hand=hand.lerp(shoulder+Vector3(s*.16,.12,-.12),pain)
		var elbow=arm.lerp(hand,.5)+Vector3(s*.07,-.09,.1)
		var foot=Vector3(s*.25,.36,-.49).lerp(Vector3(s*.14,.065,-s*swing*.35),mount)
		foot=foot.lerp(hip+Vector3(.89*s,-.13,-.15),wings)
		if s==1: foot.y+=rise*1.03
		if air and walk: foot.y+=.24
		foot.y+=max(0.0,cos(stride)*s)*abs(swing)*.24*mount
		var thigh=hip+Vector3(.12*s,0,0)
		var knee=thigh.lerp(foot,.5)+Vector3(s*.09,0,-.33+.23*mount+.17*stand+.22*wings)
		lines.append_array([[arm,elbow],[elbow,hand],[thigh,knee],[knee,foot]])
	blend=minf(1,blend+dt*3)
	for i in lines.size():
		var a=lines[i][0]
		var b=lines[i][1]
		var basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
		var target=Transform3D(basis,(a+b)*.5)
		set_bone_global_pose(i,get_bone_global_pose(i).interpolate_with(target,blend))
		for m in limbs[i].get_children():
			if m==limbs[i].get_child(0): m.scale.y=a.distance_to(b)+.04
			elif i==1: m.scale.y=.15
			else: m.scale.y=.08

func crash(world,impulse):
	for i in limbs.size():
		var b=RigidBody3D.new()
		world.add_child(b)
		b.global_transform=global_transform*get_bone_global_pose(i)
		b.global_position.y+=.22
		b.collision_layer=4
		b.collision_mask=1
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
			pin.global_position=b.global_position.lerp(bodies[LINKS[i]].global_position,.5)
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
