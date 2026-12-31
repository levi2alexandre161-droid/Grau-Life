extends RefCounted

const Art=preload("res://scripts/art.gd")
var screen
var number
var gear
var strips=[]
var levers=[]
var bars
var last_speed=-1
var last_gear=-1
var last_tick=-1
var width=76.0
var distance=.64
var tilt=19.0
var roll_gain=.32
var motion=.65
var look=Vector2.ZERO
var aim=Vector2.ZERO

func load_options(cfg):
	for key in ["width","distance","tilt","roll_gain","motion"]:
		set(key,float(cfg.get_value("cockpit",key,get(key))))

static func tube(parent,a,b,r,color):
	var n=Art.part(parent,(a+b)*.5,Vector3(r,a.distance_to(b),r),color,1)
	n.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized())).scaled_local(n.scale)
	return n

static func lettering(parent,p,txt,unit,color):
	var label=Label3D.new()
	label.text=txt
	label.font_size=64
	label.pixel_size=unit
	label.outline_size=0
	label.modulate=Color(color)
	label.position=p
	label.double_sided=false
	parent.add_child(label)
	return label

func build(frame,wheels,paint,model):
	bars=frame.get_node("Bars")
	strips.clear()
	levers.clear()
	last_tick=-1
	last_speed=-1
	last_gear=-1
	var steel="8c9cad"
	var black="151b24"
	var accent=["37ffcd","92eaff","ffe26b","ff7647"][model]
	# Steering plate, fork adjusters, tachometer and master cylinder.
	Art.part(bars,Vector3(0,-.042,-.038),Vector3(.38,.045,.106),black)
	for s in [-1,1]:
		for i in 3:
			var d=[.071,.054,.033][i]
			Art.part(bars,Vector3(s*.14,-.02+i*.012,-.04),Vector3(d,.018,d),[steel,"c88a32","33445b"][i],1)
		Art.part(bars,Vector3(.062*s,.006,0),Vector3(.049,.061,.067),"525e6b")
		Art.part(bars,Vector3(.062*s,.039,0),Vector3(.021,.012,.021),steel,1)
		tube(bars,Vector3(.262*s,0,0),Vector3(.417*s,0,0),.047,"181b20")
		tube(bars,Vector3(.417*s,0,0),Vector3(.441*s,0,0),.044,steel)
		Art.part(bars,Vector3(.237*s,.003,0),Vector3(.065,.078,.076),"232932")
		Art.part(bars,Vector3(.237*s,.026,.033),Vector3(.036,.027,.014),"f14838" if s>0 else "9cabba").rotation.x=-.3
		Art.part(bars,Vector3(.237*s,-.009,.04),Vector3(.037,.011,.008),"87909e")
		var lever=Node3D.new()
		bars.add_child(lever)
		levers.append(lever)
		lever.position=Vector3(.2*s,.012,-.035)
		tube(lever,Vector3.ZERO,Vector3(.083*s,0,-.063),.018,steel)
		tube(lever,Vector3(.083*s,0,-.063),Vector3(.228*s,-.022,-.056),.014,steel)
		Art.part(lever,Vector3(.228*s,-.022,-.056),Vector3.ONE*.026,steel,2)
		tube(bars,Vector3(.20*s,-.022,0),Vector3(.08*s,-.037,-.18),.013,black)
		tube(bars,Vector3(.2*s,.01,-.04),Vector3(.11*s,.05,-.157),.009,black)
		# Brake caliper fixed to the fork, independent of wheel spin.
		var leg=frame.get_node("Left" if s<0 else "Right")
		Art.part(leg,Vector3(0,-.355,.042),Vector3(1.6,.17,1.5),"b07b31")
		for w in wheels:
			var rotor=Art.ring(w,.118,.172,"b5bac4",.22)
			rotor.position.x=s*.093
			rotor.material_override.metallic=.68
			rotor.material_override.roughness=.32
		tube(frame,Vector3(.136*s,.43,-.87),Vector3(.136*s,.217,-.98),.045,"9b7650")
		tube(frame,Vector3(.136*s,.217,-.98),Vector3(.18*s,.244,-.4),.046,"a18461")
		tube(frame,Vector3(.19*s,.64,-.49),Vector3(.19*s,.86,-.07),.036,steel)
		Art.part(frame,Vector3(.18*s,.838,.096),Vector3(.079,.033,.05),"ff9224",2)
	Art.part(bars,Vector3(.182,.055,-.061),Vector3(.081,.051,.069),black)
	Art.part(bars,Vector3(.182,.082,-.061),Vector3(.086,.01,.073),"404752")
	Art.part(bars,Vector3(0,-.016,.037),Vector3(.052,.038,.052),steel,1)
	Art.part(bars,Vector3(0,.005,.037),Vector3(.024,.007,.024),black,1)
	# Fuel cap and longitudinal tank stripe.
	Art.part(frame,Vector3(0,1.126,-.851),Vector3(.146,.015,.146),steel,1)
	Art.part(frame,Vector3(0,1.135,-.851),Vector3(.113,.009,.113),black,1)
	Art.part(frame,Vector3(0,1.142,-.851),Vector3(.055,.009,.076),"758695")
	for i in 6:
		var a=i*TAU/6
		Art.part(frame,Vector3(.063*cos(a),1.136,-.851+.063*sin(a)),Vector3(.009,.003,.009),black,1)
	for s in [-1,1]:
		Art.part(frame,Vector3(s*.102,1.113,-.88),Vector3(.025,.012,.196),"1c2734").rotation.x=.04
		Art.part(frame,Vector3(s*.117,1.105,-.88),Vector3(.006,.01,.195),"e4ebee")
	screen=Node3D.new()
	bars.add_child(screen)
	screen.position=Vector3(0,.119,-.113)
	screen.rotation.x=-.46
	Art.part(screen,Vector3.ZERO,Vector3(.322,.157,.055),black)
	Art.part(screen,Vector3(0,0,.028),Vector3(.294,.131,.007),"091324").material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	number=lettering(screen,Vector3(-.032,-.008,.033),"000",.00103,"f5fcff")
	gear=lettering(screen,Vector3(.103,-.009,.034),"1",.00082,accent)
	lettering(screen,Vector3(-.03,-.049,.034),"K M / H",.00021,accent)
	lettering(screen,Vector3(-.118,-.013,.034),"GL",.00032,accent)
	for i in 16:
		var led=Art.part(screen,Vector3(-.126+i*.0168,.042,.034),Vector3(.013,.012,.003),accent if i<13 else "ff513c")
		led.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		strips.append(led)
	for s in [-1,1]:
		Art.part(screen,Vector3(.158*s,0,.015),Vector3(.012,.135,.021),paint)
	# Rear shock spring and axle hardware.
	for i in 7:
		Art.part(frame,Vector3(0,.46+.036*i,-.33-.016*i),Vector3(.125,.019,.125),"ffbe24",1).rotation.x=-.42
	for s in [-1,1]:
		tube(frame,Vector3(.14*s,.32,0),Vector3(.183*s,.32,0),.062,steel)

func tick(g):
	var v=roundi(g.speed*3.6)
	var shift=g.ride.gear+1 if g.ride.reverse==0 else -1
	var tick_count=roundi(16*g.ride.rpm/g.ride.LIMIT[g.garage.model])
	display(v,shift,tick_count,g.ride.clutch,g.ride.pressure)

func display(v,shift,tick_count,clutch,pressure):
	if v!=last_speed:
		number.text="%03d"%v
		last_speed=v
	if shift!=last_gear:
		gear.text=str(shift) if shift>0 else "R"
		last_gear=shift
	if last_tick!=tick_count:
		for i in strips.size(): strips[i].visible=i<tick_count
		last_tick=tick_count
	levers[0].rotation.y=.29*clutch
	levers[1].rotation.y=-.29*pressure

func position_eye(g,dt):
	look=look.lerp(aim,1-exp(-dt*10))
	var lift=clampf(g.pitch/60,0,1)
	var b=g.bike.basis
	var sway=g.rider.inertia*motion
	var offset=Vector3(.06*g.ride.roll+sway.x,.405-.15*lift+sway.y,distance+sway.z)
	offset.y+=g.rider.stand*.105+g.rider.surf*.35
	offset.z+=g.rider.surf*.1
	return bars.global_position+b*offset

func sight(g):
	var vertical=deg_to_rad(-tilt+g.pitch*.205-g.ride.rl*.12)+look.y
	return g.bike.basis*Basis(Vector3.UP,look.x+g.cam_turn*.1)*Basis(Vector3.RIGHT,vertical)*Vector3.FORWARD

const KEYS=["width","distance","tilt","roll_gain","motion"]
const TITLES=["Campo de visão","Recuo","Olhar para baixo","Inclinação nas curvas","Movimento do corpo"]
const STEPS=[4.0,.04,2.0,.1,.1]
const MINIMUM=[64.0,.6,8.0,0.0,0.0]
const MAXIMUM=[96.0,.96,28.0,.8,1.0]
const PRESETS=[[76,.64,19,.32,.65],[84,.60,15,.56,.9],[72,.70,20,.08,.2]]
const NAMES=["Rua","Esportiva","Estável"]

func configure(g,index,delta):
	if delta==0:
		for i in KEYS.size(): set(KEYS[i],float(PRESETS[index][i]))
	else:
		var key=KEYS[index]
		set(key,clampf(get(key)+STEPS[index]*delta,MINIMUM[index],MAXIMUM[index]))
	for key in KEYS: g.settings.set_value("cockpit",key,get(key))
	if g.first and g.riding(): g.update_camera(1)

func readout(i):
	var value=get(KEYS[i])
	if i==1: return "%d cm"%roundi(value*100)
	if i>2: return "%d%%"%roundi(value*100)
	return "%d°"%roundi(value)
