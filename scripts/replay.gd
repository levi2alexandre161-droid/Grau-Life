extends RefCounted

# Fixed-rate poses, no video capture. Playback owns a separate visual rig.
const CAPACITY=720
const Art=preload("res://scripts/art.gd")
var instrument=preload("res://scripts/cockpit.gd").new()
const Rider=preload("res://scripts/rider.gd")
const VIEWS=["Lateral","Frente","Órbita"]
var tape=[]
var clip=[]
var tail=0
var recording=false
var time=0.0
var rate=.5
var view=0
var playing=true
var model=0
var paint=0
var rims=0
var outfit=ConfigFile.new()
var rig
var pivot
var pilot
var nodes=[]
var camera
var hidden=[]
var peak=0.0
var duration=0.0
var balanced_time=0.0
var run_balance=0.0
var run_peak=0.0
var meters=0.0
var exhaust=false
var neon=false

func parts(frame,wheels):
	return [frame,wheels[0],wheels[1],frame.get_node("Left"),frame.get_node("Right"),frame.get_node("Bars")]

func capture(g):
	if g.timer>0 and (not recording or tail>0):
		tape=[]
		run_balance=0
		run_peak=0
		recording=true
		tail=0
	if not recording: return
	var transforms=[g.bike.transform,g.pivot.transform]
	for n in parts(g.frame,g.wheels): transforms.append(n.transform)
	for i in 10: transforms.append(g.rider.get_bone_global_pose(i))
	for i in 10: transforms.append(g.rider.limbs[i].get_child(0).scale.y)
	if g.timer>0:
		run_peak=maxf(run_peak,g.pitch)
		if g.balanced(): run_balance+=1.0/60
	tape.append([transforms,g.speed,g.pitch,g.timer,g.style,g.balanced(),g.ride.pressure>.1 or g.ride.rear>.1,g.ride.gear+1,roundi(16*g.ride.rpm/g.ride.LIMIT[g.garage.model]),g.ride.clutch,g.ride.pressure,g.rider.fork,g.rider.wrist])
	if tape.size()>CAPACITY: tape.pop_front()
	if tail>0:
		tail-=1
		if tail==0: recording=false

func finish(g,landed):
	if not recording: return
	if tail>0 or not landed or g.timer<.4:
		recording=false
		return
	clip=tape
	tail=24
	duration=g.timer
	peak=run_peak
	balanced_time=run_balance
	meters=g.distance
	exhaust=g.career.has(3)
	neon=g.career.has(4)
	model=g.garage.model
	paint=g.garage.paint
	rims=g.garage.rims
	for key in ["helmet","jacket","pants","shoes","complexion","closed","worn"]:
		outfit.set_value("pilot",key,g.rider.get(key))

func begin(g):
	if clip.is_empty() or is_instance_valid(rig): return
	recording=false
	time=0
	playing=true
	rig=Node3D.new()
	g.add_child(rig)
	pivot=Node3D.new()
	rig.add_child(pivot)
	var build=Art.bike(pivot,model,Color(g.garage.PALETTE[paint]))
	instrument.build(build[0],build[1],Color(g.garage.PALETTE[paint]),model)
	if rims>0:
		for wheel in build[1]: wheel.get_child(1).material_override.albedo_color=Color(g.garage.PALETTE[rims-1])
	g.garage.accessories(build[0],exhaust,neon)
	nodes=[rig,pivot]+parts(build[0],build[1])
	pilot=Rider.new()
	pilot.detailed=true
	build[0].add_child(pilot)
	pilot.outfit(outfit)
	pilot.pose(1,false,0,false,0,0,0,0,0)
	camera=Camera3D.new()
	camera.near=.045
	camera.fov=53
	g.add_child(camera)
	camera.make_current()
	for n in [g.bike,g.rider,g.traffic,g.avenue,g.tour,g.career.beacon,g.homes.markers]:
		if n.visible:
			hidden.append(n)
			n.hide()
	update(g,0)

func update(g,dt):
	if not is_instance_valid(rig): return
	if playing: time=minf(clip.size()-1,time+dt*60*rate)
	if time>=clip.size()-1: playing=false
	var k=floori(time)
	instrument.display(roundi(clip[k][1]*3.6),clip[k][7],clip[k][8],clip[k][9],clip[k][10])
	var a=clip[k][0]
	var b=clip[mini(k+1,clip.size()-1)][0]
	nodes[2].get_node("Stop").material_override.albedo_color=Color("ff7060" if clip[k][6] else "cd1036")
	for i in nodes.size(): nodes[i].transform=a[i].interpolate_with(b[i],time-k)
	for i in 10:
		var t=a[8+i].interpolate_with(b[8+i],time-k)
		pilot.set_bone_global_pose(i,t)
		# Limb scale lives on the attachment mesh, outside the skeleton.
		pilot.limbs[i].get_child(0).scale.y=lerpf(a[18+i],b[18+i],time-k)
		if pilot.tips.has(i): pilot.tips[i].position.y=(pilot.limbs[i].get_child(0).scale.y-.04)*.5
		if pilot.tips.has(i):
			pilot.tips[i].basis=t.basis.inverse()
			if i in [3,7]:
				pilot.tips[i].basis*=Basis(Vector3.UP,clip[k][11])*Basis(Vector3.RIGHT,-clip[k][12] if i==7 else 0.0)
	var angle=[1.32,2.8,TAU*time/maxf(1,clip.size()-1)][view]
	var target=rig.position+Vector3.UP*(.68+.002*clip[k][2])-rig.basis.z*.56
	var eye=target+rig.basis*Vector3(4.72*sin(angle),.38,4.72*cos(angle))
	var hit=g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(target,eye,1))
	if hit: eye=hit.position+hit.normal*.14
	camera.position=eye
	if eye.distance_to(target)>.1: camera.look_at(target,Vector3.UP)

func close(g):
	if not is_instance_valid(rig): return
	for n in hidden: n.show()
	hidden.clear()
	g.camera.make_current()
	camera.queue_free()
	rig.queue_free()
	rig=null
	nodes.clear()
