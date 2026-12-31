extends AnimatableBody3D

const Art=preload("res://scripts/art.gd")
const DOOR=Vector3(-33,0,184)
enum Stage { CLOSED, OPENING, OPEN, CLOSING }
var stage=Stage.CLOSED
var height=0.0
var idle=0.0
var shutter
var slats=[]

func setup(city):
	sync_to_physics=false
	position=DOOR
	shutter=Art.collider(self,Vector3.UP*1.6,Vector3(6,3.2,.18))
	for i in 16:
		slats.append(Art.part(self,Vector3.UP*(.1+.2*i),Vector3(6,.198,.16 if i%2 else .21),"728397" if i%2 else "506078"))
	for s in [-1,1]:
		city.box(DOOR+Vector3(s*4,2,4),Vector3(.24,4,8),"b95838",true)
		city.box(DOOR+Vector3(s*3.55,2,0),Vector3(1.1,4,.4),"d77842",true)
		city.box(DOOR+Vector3(s*3,1.6,0),Vector3(.1,3.2,.32),"273346",true)
		city.box(DOOR+Vector3(0,3.9,4+s*2),Vector3(5,.05,.23),"fff7cd")
	city.box(DOOR+Vector3(0,2,8),Vector3(8,4,.22),"214253",true)
	city.box(DOOR+Vector3(0,4.1,4),Vector3(8.6,.2,8.6),"253344",true)
	city.box(DOOR+Vector3(0,3.65,0),Vector3(6,.9,.36),"16384a",true)
	for z in [-.22,.22]:
		var sign=Label3D.new()
		city.add_child(sign)
		sign.position=DOOR+Vector3(0,3.63,z)
		sign.text="G R A U    /    13"
		sign.pixel_size=.012
		sign.modulate=Color("55ffcd")
		if z<0: sign.rotation.y=PI
	# Painted concrete, tool cabinet and floor guides share the city batch.
	for i in 9:
		var x=-3.2+i*.8
		for j in 3:
			city.box(DOOR+Vector3(x,1.1+j*.64+.28*sin(i*1.4),-7.97),Vector3(.82,.7,.1),["145268","1ec8ab","ff9a35"][j])
	for s in [-1,1]:
		city.box(DOOR+Vector3(s*2.45,.012,3.8),Vector3(.08,.015,7),"ffb84d")
		city.box(DOOR+Vector3(s*3.86,1.5,4),Vector3(.04,.24,8),"ffbc4d")
	city.box(DOOR+Vector3(-3.37,.62,2.6),Vector3(.94,1.24,2.2),"ad3328",true)
	for i in 5:
		city.box(DOOR+Vector3(-2.89,.18+i*.23,2.6),Vector3(.07,.04,1.9),"cad5dc")
	var tree=DOOR+Vector3(5.6,0,-1)
	city.box(tree+Vector3.UP*.6,Vector3(.45,1.2,.45),"854735",true)
	for j in 5:
		var r=1.04-j*.17
		city.box(tree+Vector3.UP*(.95+.5*j),Vector3(2*r,.65,2*r),"157054")
		for s in [-1,1]:
			city.box(tree+Vector3(.67*s*r,.95+.5*j,-r),Vector3.ONE*.17,"ffbc33" if j%2 else "ff4938")
	city.box(tree+Vector3.UP*3.44,Vector3.ONE*.38,"ffdd5b")
	# Elevated crossing above the southern entrance, clear of both lanes.
	city.box(Vector3(0,5.6,144),Vector3(24,.65,6),"657181",true)
	for s in [-1,1]:
		city.box(Vector3(s*9,2.7,144),Vector3(1.3,5.4,4),"647383",true)
		city.box(Vector3(0,6.25,144+s*2.9),Vector3(24,.7,.22),"b7c6d1")

func start(g):
	g.first=false
	g.restart(false)
	height=0
	update_shutter()
	stage=Stage.CLOSED
	position=DOOR
	g.bike.position=DOOR+Vector3(1.3,.015,-3)
	g.safe=g.bike.position
	g.walker.position=DOOR+Vector3(0,.04,3)
	g.walker.rotation=Vector3.ZERO
	g.walker.velocity=Vector3.ZERO
	g.walker_shape.disabled=false
	g.change(g.State.WALK)
	g.rider.global_transform=g.walker.global_transform
	g.rider.pose(0,true,0,false,1,0,0,0,0)
	g.update_camera(1)

func near_gate(g):
	return g.state in [g.State.WALK,g.State.RUN] and g.walker.position.distance_to(DOOR)<4.5

func blocked(g):
	for p in [g.focus(),g.bike.position]:
		if absf(p.x-DOOR.x)<4 and absf(p.z-DOOR.z)<2.25: return true
	return false

func tick(g,dt):
	if near_gate(g) and Input.is_action_just_pressed("gate"):
		if stage in [Stage.CLOSED,Stage.CLOSING]: stage=Stage.OPENING
		elif not blocked(g): stage=Stage.CLOSING
	if stage==Stage.OPEN:
		idle=0 if blocked(g) else idle+dt
		if idle>4: stage=Stage.CLOSING
	if stage==Stage.CLOSING and blocked(g): stage=Stage.OPENING
	if stage in [Stage.OPENING,Stage.CLOSING]:
		height=move_toward(height,3.25 if stage==Stage.OPENING else 0,dt*1.85)
		update_shutter()
		idle=0
		if height==3.25: stage=Stage.OPEN
		if height==0: stage=Stage.CLOSED

func update_shutter():
	position.y=height
	var remaining=maxf(.05,3.25-height)
	shutter.shape.size.y=remaining
	shutter.position.y=remaining*.5
	for slat in slats: slat.visible=slat.position.y<remaining
