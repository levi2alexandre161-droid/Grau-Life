extends StaticBody3D
const Art = preload("res://scripts/art.gd")
var blocks = []
var sun = DirectionalLight3D.new()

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
		box(Vector3(0,.6,135*side),Vector3(271,1.2,.5),"ff7649",true)
	for road in [-66,0,66]:
		for j in range(-21,22):
			if abs(j*6-round(j*6.0/66)*66)<8: continue
			box(Vector3(road,.009,j*6),Vector3(.14,.014,3),"ffd46b")
			box(Vector3(j*6,.009,road),Vector3(3,.014,.14),"ffd46b")
	for z in [-33,33]:
		for k in range(-5,6):
			var h = .16*cos(k*.28)
			box(Vector3(0,h/2,z+k*.26),Vector3(11,h,.26),"ffc145" if k%2 else "202639")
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
