extends RefCounted

static func part(parent, pos, size, color, roundness=0):
	var n = MeshInstance3D.new()
	n.mesh = [BoxMesh,CylinderMesh,SphereMesh][roundness].new()
	if roundness:
		n.mesh.radial_segments = 16
		n.mesh.height = 1
		if roundness == 2: n.mesh.rings = 8
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.roughness = .65
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	n.scale = size
	return n

static func collider(parent, pos, size):
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	parent.add_child(shape)
	shape.position = pos
	return shape

static func bike(root,model,paint):
	var wheels = []
	for z in [0,-1.46]:
		var pivot = Node3D.new()
		root.add_child(pivot)
		pivot.position = Vector3(0,.32,z)
		wheels.append(pivot)
		ring(pivot,.178,.32,"141723",1.32)
		ring(pivot,.196,.233,paint,3.3)
		ring(pivot,.109,.15,"98acbc",.72).position.x=.058
		part(pivot,Vector3.ZERO,Vector3(.134,.15,.134),"243145",1).rotation.z=PI/2
		for i in 4:
			part(pivot,Vector3.ZERO,Vector3(.06,.42,.026),"3a4557").rotation.x=PI*i/4
	var frame = Node3D.new()
	root.add_child(frame)
	part(frame,Vector3(0,.52,-.77),Vector3(.38,.39,.76),"182031")
	if model!=0:
		# Both smaller bikes share the fork and the seat contact points.
		if model==3:
			# Twin-cylinder roadster with a short tail, frame braces and LED masks.
			shell(frame,[[-1.61,.98,.08,.05],[-1.49,1,.196,.129],[-1.30,1.04,.146,.08]],Color("222738"))
			shell(frame,[[-.48,.8,.18,.07],[-.18,.85,.14,.09],[.21,.89,.075,.04]],paint)
			for side in [-1,1]:
				part(frame,Vector3(side*.112,1,-1.593),Vector3(.143,.042,.04),"cbffff").rotation.z=side*.34
				part(frame,Vector3(side*.183,.605,-.89),Vector3(.205,.4,.21),"525464",1).rotation.x=-.35
				part(frame,Vector3(side*.24,.7,-.73),Vector3(.045,.055,.84),paint).rotation.x=-.35
				part(frame,Vector3(side*.24,.72,-.59),Vector3(.045,.055,.51),paint).rotation.x=.82
				part(frame,Vector3(side*.18,.42,-1.05),Vector3(.064,.58,.064),"c18955",1).rotation.x=-.26
				part(frame,Vector3(side*.26,.48,-.22),Vector3(.16,.66,.16),"303444",1).rotation.x=1.22
		elif model==1:
			part(frame,Vector3(0,1,-1.41),Vector3(.31,.14,.31),"202837",1).rotation.x=PI/2
			part(frame,Vector3(0,1,-1.49),Vector3(.25,.04,.25),"fffbd5",1).rotation.x=PI/2
			part(frame,Vector3(0,.8,-.04),Vector3(.31,.12,.46),paint)
			for y in 4:
				part(frame,Vector3(0,.52+y*.06,-.87),Vector3(.45,.026,.39),"939eaf")
		else:
			part(frame,Vector3(0,.86,-1.54),Vector3(.27,.06,.73),paint).rotation.x=.09
			part(frame,Vector3(0,1.06,-1.42),Vector3(.34,.35,.08),"ecf2ee").rotation.x=.25
			part(frame,Vector3(0,.87,.02),Vector3(.29,.075,.67),paint).rotation.x=.22
			for side in [-1,1]:
				part(frame,Vector3(side*.206,.82,-.94),Vector3(.08,.26,.65),paint).rotation.x=.38
				part(frame,Vector3(side*.35,1.05,-1.22),Vector3(.26,.11,.08),paint)
		part(frame,Vector3(0,.865,.195),Vector3(.24,.045,.065),"fc2637")
	# Sculpt the tank, seat and tail from cross sections along the chassis.
	shell(frame,[[-1.19,.93,.086,.065],[-1.04,.951,.225,.15],[-.84,.96,.245,.166],[-.65,.91,.183,.115],[-.56,.862,.125,.055]],paint)
	shell(frame,[[-.7,.82,.13,.055],[-.39,.83,.175,.059],[-.17,.858,.168,.06],[.13,.95,.095,.034]],Color("182033"))
	if model==0:
		shell(frame,[[-1.32,.76,.12,.12],[-1.1,.67,.218,.295],[-.91,.63,.235,.312],[-.58,.46,.179,.115]],paint)
		shell(frame,[[-.5,.76,.13,.065],[-.21,.81,.18,.093],[.08,.887,.15,.082],[.235,.936,.073,.034]],paint)
		shell(frame,[[-1.644,.97,.09,.032],[-1.48,.984,.236,.099],[-1.22,1,.14,.047]],paint)
		shell(frame,[[-1.56,1.03,.15,.02],[-1.39,1.147,.159,.028],[-1.295,1.2,.126,.018]],Color("25354a"))
		for side in [-1,1]:
			part(frame,Vector3(.105*side,.976,-1.596),Vector3(.148,.034,.06),"e5ffff").rotation.z=side*.26
	var brake=part(frame,Vector3(0,.917 if model==0 else .864,.218),Vector3(.194,.04,.05),"fa1833")
	brake.name="Stop"
	brake.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	part(frame,Vector3(0,.731,.182),Vector3(.176,.115,.026),"c9d3d9").rotation.x=-.28
	var bars=Node3D.new()
	frame.add_child(bars)
	bars.name="Bars"
	bars.position=Vector3(0,1.05,-1.14)
	part(bars,Vector3.ZERO,Vector3(.79,.044,.044),"161c26")
	for s in [-1,1]:
		var tube=part(frame,Vector3(.14*s,.68,-1.34),Vector3(.054,.8,.054),"ffc260",1)
		tube.name="Left" if s<0 else "Right"
		tube.rotation.x=.32
		part(frame,Vector3(.247*s,.342,-.49),Vector3(.175,.034,.088),"222839")
		part(frame,Vector3(.243*s,.39,.035),Vector3(.102,.08,.102),"151a27",1).rotation.x=1.28
		part(frame,Vector3(.14*s,.36,-.32),Vector3(.06,.08,.72),"536279").rotation.x=.14
		part(frame,Vector3(.24*s,.43,-.19),Vector3(.13,.53,.13),"98aac0",1).rotation.x=1.28
		if model==0:
			part(frame,Vector3(.231*s,.735,-1.03),Vector3(.025,.09,.48),"112435").rotation.x=.37
			part(frame,Vector3(.248*s,.69,-1.06),Vector3(.02,.036,.36),"37f2d4").rotation.x=.37
		part(frame,Vector3(.235*s,.49,-.72),Vector3(.095,.32,.32),"344555",1).rotation.z=PI/2
		part(frame,Vector3(.258*s,.49,-.72),Vector3(.106,.2,.2),"162334",1).rotation.z=PI/2
		part(frame,Vector3(.27*s,1.14,-1.32),Vector3(.035,.31,.035),"141d2a",1).rotation.z=-s*.73
		part(frame,Vector3(.38*s,1.25,-1.32),Vector3(.16,.1,.075),"182535",2)
	return [frame,wheels]

static func ring(parent,inner,outer,color,width):
	var n=MeshInstance3D.new()
	var mesh=TorusMesh.new()
	mesh.inner_radius=inner
	mesh.outer_radius=outer
	mesh.rings=32
	mesh.ring_segments=10
	n.mesh=mesh
	n.scale.y=width
	n.rotation.z=PI/2
	n.material_override=StandardMaterial3D.new()
	n.material_override.albedo_color=Color(color)
	parent.add_child(n)
	return n

static func shell(parent,sections,color):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows=[]
	for s in sections:
		var row=[]
		for i in 12:
			var a=TAU*i/12
			row.append(Vector3(cos(a)*s[2],s[1]+sin(a)*s[3],s[0]))
		rows.append(row)
	for i in 12:
		var j=(i+1)%12
		for k in rows.size()-1:
			var a=rows[k]
			var b=rows[k+1]
			for v in [a[i],b[i],b[j],a[i],b[j],a[j]]: surface.add_vertex(v)
		for end in [0,-1]:
			var row=rows[end]
			surface.add_vertex((row[0]+row[6])*.5)
			surface.add_vertex(row[i] if end==0 else row[j])
			surface.add_vertex(row[j] if end==0 else row[i])
	surface.generate_normals()
	var n=MeshInstance3D.new()
	n.mesh=surface.commit()
	n.material_override=StandardMaterial3D.new()
	n.material_override.albedo_color=color
	n.material_override.roughness=.34
	parent.add_child(n)
