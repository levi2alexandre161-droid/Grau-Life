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
		for layer in [[.64,.19,"151827"],[.49,.2,paint],[.43,.21,"222c40"],[.23,.22,"9baabd"]]:
			part(pivot,Vector3.ZERO,Vector3(layer[0],layer[1],layer[0]),layer[2],1).rotation.z = PI/2
		for i in 5:
			part(pivot,Vector3.ZERO,Vector3(.23,.43,.025),"506180").rotation.x = PI*i/5
	var frame = Node3D.new()
	root.add_child(frame)
	var panels = [
		[.38,.39,.76,.52,-.77,"182031",0],
		[.45,.36,.6,.78,-.97,paint,-.26],
		[.47,.32,.59,.96,-.89,paint.lightened(.16),-.25,2],
		[.34,.1,.71,.83,-.34,"161e30",.09],
		[.3,.14,.53,.84,-.06,paint,.24],
		[.28,.055,.07,.87,.2,"ff1745",0],
		[.41,.22,.38,.92,-1.39,paint,.3],
		[.35,.07,.05,.96,-1.58,"fffad8",.3],
		[.33,.27,.06,1.12,-1.43,"284260",.56],
		[.79,.055,.06,1.05,-1.14,"151827",0]]
	if model!=0:
		# Both smaller bikes share the fork and the seat contact points.
		panels= [panels[0],panels[2],panels[3],panels[9]]
		if model==1:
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
	for row in panels:
		part(frame,Vector3(0,row[3],row[4]),Vector3(row[0],row[1],row[2]),row[5],row[7] if row.size()>7 else 0).rotation.x=row[6]
	for s in [-1,1]:
		part(frame,Vector3(.14*s,.68,-1.34),Vector3(.055,.8,.055),"ffc260",1).rotation.x=.32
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
