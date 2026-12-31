extends StaticBody3D
const Art = preload("res://scripts/art.gd")
var blocks = []
var sun = DirectionalLight3D.new()
var workshop=preload("res://scripts/workshop.gd").new()

func box(p,s,c,solid=false):
	blocks.append([Transform3D(Basis.from_scale(s),p),Color(c)])
	if solid: Art.collider(self,p,s)

func _ready():
	var city = preload("res://assets/models/city.glb").instantiate()
	add_child(city)
	city.scale = Vector3.ONE*22
	city.position.y = .22
	Art.collider(self,Vector3(0,-.25,0),Vector3(280,.5,280))
	# Curbs and a separate building envelope for each occupied plot.
	for x in [-104,-33,33,104]:
		for z in [-104,-33,33,104]:
			Art.collider(self,Vector3(x,.11,z),Vector3(62.8 if abs(x)>70 else 52.8,.22,62.8 if abs(z)>70 else 52.8))
	for b in preload("res://scripts/lots.gd").BOXES:
		Art.collider(self,Vector3(b[0],b[2]*.5,b[1]),Vector3(b[3],b[2],b[4]))
	for side in [-1,1]:
		box(Vector3(135*side,.6,0),Vector3(.5,1.2,271),"ff7649",true)
		if side<0: box(Vector3(0,.6,135*side),Vector3(271,1.2,.5),"ff7649",true)
	for road in [-66,0,66]:
		for j in range(-21,22):
			if abs(j*6-round(j*6.0/66)*66)<8: continue
			box(Vector3(road,.009,j*6),Vector3(.14,.014,3),"ffd46b")
			box(Vector3(j*6,.009,road),Vector3(3,.014,.14),"ffd46b")
	for z in [-33,33]:
		for k in range(-5,6):
			var h = .16*cos(k*.28)
			box(Vector3(0,h/2,z+k*.26),Vector3(11,h,.26),"ffc145" if k%2 else "202639")
	south()
	add_child(workshop)
	workshop.setup(self)
	comunidade()
	meetup()
	street_details()
	skyline()
	var batch = MultiMeshInstance3D.new()
	var m = MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = BoxMesh.new()
	m.mesh.material = StandardMaterial3D.new()
	m.mesh.material.vertex_color_use_as_albedo = true
	m.instance_count = blocks.size()
	for n in blocks.size():
		m.set_instance_transform(n,blocks[n][0])
		m.set_instance_color(n,blocks[n][1])
	batch.multimesh=m
	add_child(batch)
	add_child(sun)
	sun.rotation_degrees=Vector3(-48,-35,0)
	sun.light_energy=.77
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=45
	var world = WorldEnvironment.new()
	e = Environment.new()
	e.background_mode=Environment.BG_SKY
	e.sky=Sky.new()
	e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	e.sky.sky_material=ProceduralSkyMaterial.new()
	e.sky.sky_material.sky_top_color=Color("2870e0")
	e.sky.sky_material.sky_horizon_color=Color("98c8ed")
	e.sky.sky_material.ground_horizon_color=Color("98c8ed")
	e.sky.sky_material.ground_bottom_color=Color("7694af")
	e.fog_light_color=Color("98c8ed")
	e.fog_sky_affect=0
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("d8ebff")
	e.ambient_light_energy=.47
	e.fog_enabled=true
	e.fog_density=.0042
	world.environment=e
	add_child(world)

const TIMES=["Ciclo","Dia","Pôr do sol","Noite"]
var e: Environment
var lamp=SpotLight3D.new()
var clock=0.0
var mode=0
var bulbs=MultiMeshInstance3D.new()
var game
var step=0.0

func street_details():
	var lights=[]
	for road in [-66,0,66]:
		for cross in [-66,0,66]:
			var center=Vector3(road,0,cross)
			for s in [-1,1]:
				for k in range(-5,6):
					box(center+Vector3(k,.014,s*7.8),Vector3(.5,.01,1.65),"f4ebde")
					box(center+Vector3(s*7.8,.014,k),Vector3(1.65,.01,.5),"f4ebde")
				var corner=center+Vector3(s*7.3,0,s*7.3)
				box(corner+Vector3.UP*2.95,Vector3(.14,5.9,.14),"233544",true)
				box(corner+Vector3(-s*1.15,5.9,0),Vector3(2.45,.13,.16),"233544")
				lights.append(corner+Vector3(-s*2.25,5.79,0))
				box(corner+Vector3(0,3.6,0),Vector3(1.8,.5,.14),"127973")
				box(corner+Vector3(0,3.05,0),Vector3(.14,.5,1.8),"127973")
				var tree=center+Vector3(7.6*s,0,-7.6*s)
				box(tree+Vector3.UP*1.45,Vector3(.32,2.9,.32),"694330",true)
				box(tree+Vector3.UP*3,Vector3(2.35,1.85,2.35),"208264")
				box(tree+Vector3.UP*4.25,Vector3(1.6,1.2,1.6),"59b969")
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=BoxMesh.new()
	m.mesh.size=Vector3(.8,.14,.37)
	m.mesh.material=StandardMaterial3D.new()
	m.mesh.material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.mesh.material.albedo_color=Color("ffebac")
	m.instance_count=lights.size()
	for i in lights.size(): m.set_instance_transform(i,Transform3D(Basis.IDENTITY,lights[i]))
	bulbs.multimesh=m
	add_child(bulbs)

func setup_lighting(g):
	neighborhood()
	install_signals()
	game=g
	game.bike.add_child(lamp)
	lamp.position=Vector3(0,1.1,-1.64)
	lamp.rotation.x=-.17
	lamp.spot_range=29
	lamp.spot_angle=31
	lamp.light_color=Color("fff4d6")
	mode=clampi(game.settings.get_value("ui","time",0),0,3)
	update_light()

func _process(dt):
	if game!=null and not game.homes.inside: stroll(dt)
	update_signals(dt)
	if mode!=0 or game==null: return
	clock=fmod(clock+dt/240.0,1.0)
	step+=dt
	if step>.2:
		step=0
		update_light()

func update_light():
	var phase=[clock,0.0,.25,.5][mode]
	var height=cos(phase*TAU)
	var night=1-smoothstep(-.46,.08,height)
	var sunset=1-smoothstep(.02,.58,absf(height))
	var horizon=Color("98c8ed").lerp(Color("ff9759"),sunset).lerp(Color("374271"),night)
	var sky=e.sky.sky_material
	sky.sky_top_color=Color("2870e0").lerp(Color("853c78"),sunset).lerp(Color("08102e"),night)
	sky.sky_horizon_color=horizon
	sky.ground_horizon_color=horizon
	sky.ground_bottom_color=horizon.darkened(.35)
	e.fog_light_color=horizon
	e.ambient_light_color=Color("d8ebff").lerp(Color("92aaed"),night)
	e.ambient_light_energy=.39-.04*night
	sun.light_color=Color.WHITE.lerp(Color("ffab6e"),sunset).lerp(Color("939bf0"),night)
	sun.light_energy=.62-.41*night
	sun.rotation_degrees.x=-19-29*absf(height)
	bulbs.visible=height<.24
	lamp.visible=night>.05
	lamp.light_energy=night*3

func skyline():
	# Group distant geometry with the street furniture in one MultiMesh.
	var rng=RandomNumberGenerator.new()
	rng.seed=275
	for i in 64:
		var angle=i*TAU/64
		var center=Vector3(cos(angle),0,sin(angle))*rng.randf_range(213,254)
		var height=rng.randf_range(17,55)
		var tint=["536785","547484","64799a","867882"][i%4]
		box(center+Vector3.UP*height*.5,Vector3(16,height,16),tint)
		box(center+Vector3.UP*height,Vector3(12,3,12),"385469")
		for floor_index in range(6,int(height),5):
			box(center+Vector3.UP*floor_index,Vector3(16.15,1.75,16.15),"324560")
	for road in [-66,0,66]:
		for s in [-1,1]:
			for d in [-112,-89,-44,-22,22,44,89,112]:
				var p=Vector3(road+7.55*s,0,d)
				box(p+Vector3.UP*2.2,Vector3(.25,4.4,.25),"604e48")
				for k in 3:
					box(p+Vector3(.2*sin(d+k),3.15+k*.82,.26*cos(d+k)),Vector3(1.74-k*.26,1.2,1.9-k*.25),["116850","218560","56a866"][k])
			for d in [-99,-33,33,99]:
				box(Vector3(road+6.03*s,.018,d),Vector3(.11,.012,45),"e9ede2")
				box(Vector3(d,.018,road+6.03*s),Vector3(45,.012,.11),"e9ede2")
	for i in 3:
		var p=Vector3(5.91,3.6,[-74,-8,58][i])
		box(p,Vector3(2.85,.78,.12),"112e43")
		box(p+Vector3(1.24,-1.75,0),Vector3(.09,3.6,.12),"253446")
		var sign=Label3D.new()
		add_child(sign)
		sign.position=p+Vector3(0,0,.075)
		sign.text=["NORTE   ↑","CENTRO   ↑","VILA   /   01"][i]
		sign.font_size=58
		sign.pixel_size=.006
		sign.outline_size=0
		sign.visibility_range_end=72

var walkers=[]
var street_clock=0.0

func neighborhood():
	for street in [-66,0,66]:
		for side in [-1,1]:
			for block in [-33,33]:
				var body=Node3D.new()
				add_child(body)
				body.position=Vector3(street+side*7.12,.23,block)
				var shirt=["146b68","e45629","5654a9","ffb627"][walkers.size()%4]
				Art.part(body,Vector3(0,1.13,0),Vector3(.43,.67,.28),shirt,2)
				Art.part(body,Vector3(0,1.55,0),Vector3(.27,.33,.27),"a56443",2)
				Art.part(body,Vector3(0,1.67,.02),Vector3(.29,.17,.3),"352337",2)
				for sign_x in [-1,1]:
					for leg in [true,false]:
						var joint=Node3D.new()
						body.add_child(joint)
						joint.position=Vector3(sign_x*(.1 if leg else .228),.86 if leg else 1.37,0)
						var length=.84 if leg else .56
						Art.part(joint,Vector3(0,-length*.5,0),Vector3(.143,length,.168),"203754" if leg else "a56443",1)
				walkers.append([body,block])
	for x in [-66,0,66]:
		for z in [-66,0,66]:
			var sign_board=Label3D.new()
			sign_board.text=["VILA NORTE","CENTRO","JD. IPÊ"][int(z/66)+1]
			sign_board.font_size=36
			sign_board.pixel_size=.006
			sign_board.position=Vector3(x+7.3,3.6,z+7.38)
			sign_board.visibility_range_end=45
			add_child(sign_board)

func stroll(dt):
	street_clock+=dt
	for i in walkers.size():
		var person=walkers[i][0]
		var t=street_clock*(1.12+.13*(i%4))+i*13
		person.position.z=walkers[i][1]+absf(fposmod(t,76)-38)-19
		var gap=person.position.distance_to(game.focus())
		person.position.x=lerpf(person.position.x,round(person.position.x/66)*66+signf(person.position.x-round(person.position.x/66)*66)*(7.12+.55*clampf(4-gap,0,1)),1-exp(-dt*7))
		person.visible=person.position.distance_squared_to(game.camera.global_position)<45*45
		if not person.visible: continue
		person.rotation.y=PI if fposmod(t,76)>38 else 0
		var swing=sin(t*4.6)*.41
		for j in 4:
			person.get_child(3+j).rotation.x=swing*(1 if j==0 or j==3 else -1)

# Southern extension, with a service lane and a central meeting square.
const SHOPS=["Oficina","Posto","Concessionária","Entregas"]
const STOPS=[Vector3(-33,0,162),Vector3(-14,0,162),Vector3(14,0,162),Vector3(33,0,162)]

func south():
	box(Vector3(0,-.11,164),Vector3(98,.22,59),"414c5a",true)
	for side in [-1,1]:
		if side<0: box(Vector3(side*48,.65,164),Vector3(.5,1.3,59),"557579",true)
		box(Vector3(side*71,.65,135),Vector3(130,1.3,.5),"557579",true)
	box(Vector3(0,.65,193),Vector3(96,1.3,.5),"557579",true)
	for i in STOPS.size():
		var p=STOPS[i]
		var color=["ec572c","20a67d","148fc7","fdac3c"][i]
		box(p+Vector3(0,3,10),Vector3(16,6,8),"223749",true)
		box(p+Vector3(0,4.9,5.8),Vector3(16,1.65,.55),color)
		for x in [-5,0,5]:
			box(p+Vector3(x,1.95,5.94),Vector3(4.6,3.9,.18),"618796")
			box(p+Vector3(x,.025,0),Vector3(.11,.02,8),color)
		var sign_board=Label3D.new()
		sign_board.text=SHOPS[i].to_upper()
		sign_board.font_size=58
		sign_board.pixel_size=.021
		sign_board.position=p+Vector3(0,4.88,5.48)
		sign_board.rotation.y=PI
		add_child(sign_board)
		if i==1:
			box(p+Vector3(0,4,1),Vector3(14,.3,9),color)
			for side in [-1,1]:
				box(p+Vector3(side*5,1.95,1),Vector3(.4,4,.4),"e9e4de",true)
				box(p+Vector3(side*5,.86,0),Vector3(1,1.72,.8),color,true)
	for i in range(-7,8):
		box(Vector3(i*6,.02,151),Vector3(3,.02,.12),"ffc140")
		if abs(i)<2: continue
		var p=Vector3(i*6,0,140)
		var height=3.6+abs(i*7)%4
		box(p+Vector3.UP*height*.5,Vector3(5.8,height,6),["de794c","87a997","f8c770"][abs(i)%3],true)
		box(p+Vector3.UP*height,Vector3(6,.2,6.35),"a84026")
		box(p+Vector3(-1.3,1.2,3),Vector3(1.3,2.4,.1),"683125")
		box(p+Vector3(1,1.7,3),Vector3(1.8,1.35,.1),"25435e")
		box(p+Vector3(0,height+.65,0),Vector3(1.7,1.3,1.7),"3262bc")
	for i in 3:
		var display=Node3D.new()
		add_child(display)
		display.position=Vector3(-3+i*3,.03,169)
		display.rotation.y=.4
		Art.bike(display,i,Color(["ee4422","fac82a","00dba0"][i]))
		Art.collider(self,display.position+Vector3(0,.55,-.7),Vector3(1,1.1,2.2))

func nearby_shop():
	if not game.riding() or game.speed>.4 or game.avenue.active or game.career.route>=0: return -1
	for i in STOPS.size():
		if game.bike.position.distance_to(STOPS[i])<5: return i
	return -1

# A continuous street connects Vila Sul to the court. The narrow gaps
# between the blocks remain walkable and rideable.
func comunidade():
	box(Vector3(80,-.11,164),Vector3(64,.22,58),"535563",true)
	for z in [135,193]:
		box(Vector3(80,.7,z),Vector3(64,1.4,.45),"47756e",true)
	box(Vector3(112,.7,164),Vector3(.45,1.4,58),"47756e",true)
	for z in [140,162,188]:
		for x in [54,61,74,81,94,101]:
			if z==188 and x>81: continue
			var p=Vector3(x,0,z)
			var floors=1+int(x*17+z*7)%3
			var height=floors*2.8
			var tint=["df835d","d7853a","45a69b","f1bc55","c77578","7192ba"][int(x+z)%6]
			box(p+Vector3.UP*height*.5,Vector3(6.8,height,8),tint,true)
			box(p+Vector3.UP*height,Vector3(7,.22,8.3),"bbafa2")
			box(p+Vector3(.6,height+.62,0),Vector3(1.65,1.1,1.65),"214c7b")
			for s in [-1,1]:
				box(p+Vector3(-1.6,1.1,4*s),Vector3(1.36,2.2,.09),"624241")
				for floor_id in floors:
					var pane=p+Vector3(1.22,1.63+floor_id*2.8,4.04*s)
					box(pane,Vector3(2.2,1.18,.12),"1d3646")
					box(pane,Vector3(.07,1.18,.15),"e6dbbb")
					box(pane+Vector3.UP*.7,Vector3(2.47,.12,.8),"a34c39")
	for x in [51,65,85,106]:
		box(Vector3(x,3.3,145),Vector3(.21,6.6,.21),"60443c",true)
		box(Vector3(x,6.2,145),Vector3(.23,.2,2),"635343")
	for z in [144.35,145.65]: box(Vector3(78,6.3,z),Vector3(55,.04,.04),"242432")
	for x in range(51,109,6): box(Vector3(x,.013,151),Vector3(3,.02,.13),"ffe699")
	box(Vector3(98,.01,179),Vector3(23,.012,23),"26756c")
	for s in [-1,1]:
		box(Vector3(98+s*10,.023,179),Vector3(.12,.01,20),"fff3cb")
		box(Vector3(98,.023,179+s*10),Vector3(20,.01,.12),"fff3cb")
	box(Vector3(98,.023,179),Vector3(.12,.01,20),"fff3cb")
	var banner=Label3D.new()
	banner.text="QUADRA   /   NOVA VISTA"
	banner.font_size=52
	banner.pixel_size=.024
	banner.rotation.y=PI
	banner.position=Vector3(98,3,191)
	add_child(banner)
	box(Vector3(98,3,191.15),Vector3(18,2,.2),"202039")
	for x in [90,106]: box(Vector3(x,1.5,191.15),Vector3(.18,3,.18),"343c44",true)

var signals=[]
var phase_time=0.0

func install_signals():
	for axis in 2:
		for road in [-66,66]:
			for side in [-1,1]:
				var base=Node3D.new()
				add_child(base)
				base.rotation.y=axis*PI/2+(PI if side<0 else 0)
				base.position=Vector3(road,0,0) if axis==0 else Vector3(0,0,road)
				Art.part(base,Vector3(6.3,2.6,10),Vector3(.12,5.2,.12),"344450")
				Art.part(base,Vector3(4.65,5.1,10),Vector3(3.4,.14,.14),"344450")
				Art.part(base,Vector3(3,4.66,10),Vector3(.62,1.07,.32),"132338")
				var signal_lamp=Art.part(base,Vector3(3,4.66,10.17),Vector3(.36,.36,.11),"fc342b",2)
				signal_lamp.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				signals.append([axis,signal_lamp])

func red(axis):
	return fposmod(phase_time+axis*16,32)>=15

func update_signals(dt):
	phase_time=fposmod(phase_time+dt,32)
	for signal_pair in signals:
		var stop=red(signal_pair[0])
		var light=signal_pair[1]
		light.position.y=4.86 if stop else 4.46
		light.material_override.albedo_color=Color("ff423c" if stop else "3cff91")

func meetup():
	# The line-up stays on the far edge, outside the delivery area.
	for i in 3:
		var display=Node3D.new()
		add_child(display)
		display.position=Vector3(93+i*4,.035,188)
		display.rotation.y=.24
		Art.bike(display,[1,3,2][i],Color(["ffc443","f44623","6450ef"][i]))
		var visitor=preload("res://scripts/rider.gd").new()
		display.add_child(visitor)
		visitor.pose(1,false,0,false,0,0,0,0,0)
		var cfg=ConfigFile.new()
		cfg.set_value("pilot","helmet",i+2)
		cfg.set_value("pilot","jacket",i+3)
		visitor.outfit(cfg)
		Art.collider(self,display.position+Vector3(0,.9,-.66),Vector3(1,1.8,2.3))
	var neon=OmniLight3D.new()
	add_child(neon)
	neon.position=Vector3(98,3,186)
	neon.light_color=Color("50ffcf")
	neon.omni_range=11
	neon.light_energy=1.8
	neon.distance_fade_enabled=true
	neon.distance_fade_begin=28
