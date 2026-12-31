extends RefCounted
const Art=preload("res://scripts/art.gd")
const Cockpit=preload("res://scripts/cockpit.gd")
const DARK="151a26"
const TRIM="e6f4ee"
const SKIN=["b8724f","75402c","d89a72","925336"]
var skin=[]
var shell=[]
var panels=[]
var helmet_root=Node3D.new()
var hair
var shield
var sleeves=[]
var trim=[]
var eyes=[]
var front

# Stacked elliptical sections give the jacket, jaw, shoulders and limbs a taper.
static func profile(node,rows):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings=[]
	for row in rows:
		var loop=[]
		for i in 20:
			var angle=i*TAU/20
			loop.append(Vector3(cos(angle)*row[1],row[0],sin(angle)*row[2]+row[3]))
		rings.append(loop)
	for i in 20:
		var j=(i+1)%20
		for k in rings.size()-1:
			var a=rings[k]
			var b=rings[k+1]
			for v in [a[i],a[j],b[i],a[j],b[j],b[i]]: st.add_vertex(v)
		for k in [0,-1]:
			var row=rings[k]
			for v in [(row[0]+row[10])*.5,row[j if k==0 else i],row[i if k==0 else j]]: st.add_vertex(v)
	st.generate_normals()
	st.index()
	node.mesh=st.commit()
	node.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED

func face(head):
	var face_mesh=head.get_child(0)
	profile(face_mesh,[[-.47,.043,.062,-.035],[-.40,.074,.09,-.02],[-.24,.10,.102,-.008],[-.065,.111,.113,0],[.16,.11,.117,0],[.31,.102,.102,.006],[.42,.068,.08,.011],[.45,.02,.03,0]])
	face_mesh.scale.x=1
	face_mesh.scale.z=1
	skin.append(face_mesh)
	var neck=head.get_child(1)
	neck.position=Vector3(0,-.16,.024)
	neck.scale=Vector3(.159,.15,.143)
	skin.append(neck)
	for s in [-1,1]:
		var x=s*.045
		var socket=Art.part(head,Vector3(x,.008,-.107),Vector3(.054,.021,.011),"ede1cf",2)
		eyes.append(socket)
		eyes.append(Art.part(head,Vector3(x,.008,-.113),Vector3(.019,.02,.008),"27190f",2))
		eyes.append(Art.part(head,Vector3(x-.003,.012,-.117),Vector3(.005,.005,.002),TRIM,2))
		Art.part(head,Vector3(x,.033,-.108),Vector3(.065,.014,.014),"231922",2).rotation.z=s*.11
		skin.append(Art.part(head,Vector3(.11*s,-.021,.001),Vector3(.032,.066,.036),SKIN[0],2))
		side_cover(helmet_root,s)
	skin.append(Art.part(head,Vector3(0,-.013,-.115),Vector3(.031,.066,.036),SKIN[0],2))
	skin.append(Art.part(head,Vector3(0,-.038,-.125),Vector3(.042,.023,.031),SKIN[0],2))
	Art.part(head,Vector3(0,-.071,-.114),Vector3(.066,.014,.012),"793d32",2)
	Art.part(head,Vector3(0,-.067,-.121),Vector3(.054,.004,.004),"42231d",2)
	Art.part(head,Vector3(0,-.108,-.087),Vector3(.074,.048,.05),"332323",2)
	# Jet helmet, liner, pivot caps and a movable sun visor.
	head.add_child(helmet_root)
	hair=Art.part(head,Vector3(0,.098,.012),Vector3(.231,.16,.239),"281f22",2)
	var dome=Art.part(helmet_root,Vector3.ZERO,Vector3.ONE,"ff6028")
	profile(dome,[[.056,.151,.153,.002],[.095,.146,.16,.006],[.14,.122,.14,.007],[.17,.078,.097,.012],[.186,.01,.024,.012]])
	shell.append(dome)
	shell.append(Art.part(helmet_root,Vector3(0,-.004,.086),Vector3(.29,.29,.175),"ff6028",2))
	Art.part(helmet_root,Vector3(0,.059,-.072),Vector3(.285,.025,.196),DARK,2)
	Art.part(helmet_root,Vector3(0,.097,-.146),Vector3(.095,.022,.017),DARK,2)
	shield=Node3D.new()
	helmet_root.add_child(shield)
	front=Art.part(shield,Vector3(0,.005,-.126),Vector3(.29,.15,.11),"152a43",2)
	front.material_override.metallic=.56
	front.material_override.roughness=.15
	Art.part(shield,Vector3(0,.038,-.176),Vector3(.161,.008,.009),"6eceda",2)

func side_cover(head,s):
	shell.append(Art.part(head,Vector3(.132*s,-.01,.026),Vector3(.051,.215,.192),"ff6028",2))
	Art.part(head,Vector3(.146*s,-.028,-.03),Vector3(.022,.14,.083),DARK,2)
	Cockpit.tube(head,Vector3(.14*s,.027,-.017),Vector3(.165*s,.027,-.017),.052,"273643")
	Cockpit.tube(head,Vector3(.164*s,.027,-.017),Vector3(.167*s,.027,-.017),.024,TRIM)
	Cockpit.tube(head,Vector3(.119*s,-.041,-.033),Vector3(.06*s,-.144,-.071),.019,DARK)

func dress(r):
	face(r.limbs[1])
	var body=r.limbs[0]
	var coat=body.get_child(0)
	coat.scale.x=1
	coat.scale.z=1
	profile(coat,[[-.52,.154,.111,.012],[-.445,.176,.13,0],[-.37,.166,.124,0],[-.2,.155,.119,0],[.06,.181,.145,0],[.29,.217,.152,-.006],[.42,.219,.131,.002],[.5,.138,.094,0]])
	Art.part(body,Vector3(0,.245,0),Vector3(.274,.082,.215),DARK,1)
	Art.part(body,Vector3(0,.03,-.145),Vector3(.012,.416,.014),"9cacb7")
	Art.part(body,Vector3(0,.17,-.158),Vector3(.023,.048,.008),DARK)
	Art.part(body,Vector3(0,.06,.141),Vector3(.215,.247,.041),"1f2b3b",2)
	for s in [-1,1]:
		Cockpit.tube(body,Vector3(.135*s,.19,.12),Vector3(.067*s,-.125,.125),.036,DARK)
		Cockpit.tube(body,Vector3(.09*s,.05,-.142),Vector3(.143*s,.072,-.124),.009,TRIM)
		trim.append(Art.part(body,Vector3(.048*s,.03,.166),Vector3(.086,.019,.008),TRIM))
		trim.back().rotation.z=-s*.43
	for i in [2,3,4,5,6,7,8,9]:
		var n=r.limbs[i]
		var base=n.get_child(0)
		var lower=i in [3,5,7,9]
		var arm=i in [2,3,6,7]
		var radius=.078 if arm else .099
		base.scale.x=radius
		base.scale.z=radius
		profile(base,[[-.53,.67,.66,0],[-.43,1,1,0],[-.19,1.04,1,0],[.02,.97,.96,0],[.15,.92,.94,0],[.24,.96,.95,0],[.45,.69 if lower else .85,.77,0],[.5,.61,.65,0]])
		if not lower:
			var shoulder=Art.part(n,Vector3(0,-.145,0),Vector3.ONE*radius*2.2,DARK,2)
			if arm: panels.append(shoulder)
		if arm:
			var stripe=Art.part(n,Vector3(0,.06,0),Vector3(.159,.021,.159),TRIM,1)
			panels.append(Art.part(n,Vector3(0,.09,0),Vector3(.156,.029,.156),TRIM,1))
			stripe.material_override.roughness=.47
			if lower:
				Art.part(n,Vector3(0,.134,0),Vector3(.139,.071,.14),DARK,1)
				Art.part(n,Vector3(0,-.09,0),Vector3(.173,.136,.171),"242938",2)
				# Continue the first-person sleeve past the near plane without moving the grip.
				var sleeve=Art.part(n,Vector3(0,-.31,0),Vector3(.157,.44,.157),"173045",1)
				sleeve.hide()
				sleeves.append(sleeve)
				glove(r.tips[i],-1 if i==3 else 1)
		elif lower:
			Art.part(n,Vector3(0,.157,0),Vector3(.15,.045,.149),"323844",1)
			for z in [-.05,-.087,-.124]:
				Art.part(r.tips[i],Vector3(0,.052,z),Vector3(.092,.01,.013),TRIM)

func glove(tip,s):
	var palm=tip.get_child(0)
	palm.scale=Vector3(.136,.096,.121)
	palm.position=Vector3(0,.025,.009)
	Art.part(tip,Vector3(0,.061,.006),Vector3(.113,.044,.09),"273342",2)
	panels.append(Art.part(tip,Vector3(0,.082,.005),Vector3(.077,.008,.022),"ff6b39",2))
	for j in 4:
		var x=(j-1.5)*.028
		Art.part(tip,Vector3(x,.015,-.04),Vector3(.027,.083,.048),"101623",2).rotation.x=-.24
		Art.part(tip,Vector3(x,.058,-.021),Vector3(.025,.023,.032),"52616d",2)
	Art.part(tip,Vector3(-.055*s,-.004,.024),Vector3(.039,.043,.094),"182331",2).rotation.y=-s*.65

func tint(r):
	for n in skin: n.material_override.albedo_color=Color(SKIN[r.complexion])
	for n in shell: n.material_override.albedo_color=Color(r.SWATCHES[r.helmet])
	for n in panels: n.material_override.albedo_color=Color(r.SWATCHES[r.jacket])
	helmet_root.visible=r.worn
	hair.visible=not r.worn
	shield.visible=r.closed
