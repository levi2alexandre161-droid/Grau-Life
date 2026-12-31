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
	var e = Environment.new()
	e.background_mode=Environment.BG_SKY
	e.sky=Sky.new()
	e.sky.sky_material=ProceduralSkyMaterial.new()
	e.sky.sky_material.sky_top_color=Color("2870e0")
	e.sky.sky_material.sky_horizon_color=Color("a3dffe")
	e.sky.sky_material.ground_horizon_color=Color("a3dffe")
	e.sky.sky_material.ground_bottom_color=Color("7694af")
	e.fog_light_color=Color("a3dffe")
	e.fog_sky_affect=0
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("d8ebff")
	e.ambient_light_energy=.47
	e.fog_enabled=true
	e.fog_density=.003
	world.environment=e
	add_child(world)
