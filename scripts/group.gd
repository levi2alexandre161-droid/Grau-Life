extends Node3D
const Art=preload("res://scripts/art.gd")
const Pilot=preload("res://scripts/rider.gd")
var socket=WebSocketPeer.new()
var bikes={}
var records={}
var game
var info=""
var best=0.0
var delay=0.0
var room=""
var number=0

func _ready():
	game=get_parent()
	process_mode=Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):
		var query=JavaScriptBridge.eval("new URLSearchParams(location.search).get('sala')")
		if query: enter(str(query))

var winner=""
var remaining=0
var round_scores={}

func standings():
	var ids=round_scores.keys()
	ids.sort_custom(func(a,b): return round_scores[a]>round_scores[b])
	return ids

func enter(code):
	var host="ws://127.0.0.1:8080"
	if OS.has_feature("web"):
		var secure=JavaScriptBridge.eval("location.protocol === 'https:'")
		host=("wss://" if secure else "ws://")+JavaScriptBridge.eval("location.host")
	join(host,code)

func leave():
	socket.close()
	disconnect_room()
	info=""

func join(host,code):
	if code.is_empty() or code.length()>24 or not ("s"+code.replace("-","_")).is_valid_ascii_identifier(): return
	leave()
	socket=WebSocketPeer.new()
	room=code
	info="Conectando..."
	if socket.connect_to_url(host+"/ride/"+code)!=OK: disconnect_room()

func disconnect_room():
	room=""
	info="Sala indisponível"
	for id in bikes: bikes[id].queue_free()
	bikes.clear()
	records.clear()
	round_scores.clear()
	winner=""
	remaining=0
	best=0
	number=0

func _process(dt):
	if room=="": return
	socket.poll()
	if socket.get_ready_state()==WebSocketPeer.STATE_CLOSED:
		disconnect_room()
		return
	if socket.get_ready_state()!=WebSocketPeer.STATE_OPEN: return
	visible=game.hud.page=="" and not game.homes.inside and not game.avenue.active and not game.school.active
	delay-=dt
	if delay<=0:
		delay=.1
		var p=game.SPAWN if game.school.active else game.bike.position
		socket.send_text(JSON.stringify([p.x,p.z,game.bike.rotation.y,clampf(game.pitch,0,79),game.style,game.garage.model,game.garage.paint,best,int(visible and game.riding()),game.rider.helmet,game.rider.jacket,game.rider.pants,game.rider.shoes,game.garage.rims]))
	while socket.get_available_packet_count():
		var packet=JSON.parse_string(socket.get_packet().get_string_from_utf8())
		if packet is Array:
			number=int(packet[0])
			records=packet[1]
			if packet.size()>3:
				remaining=int(packet[2])
				round_scores=packet[3]
				if packet.size()>4:
					winner="P%d venceu   %.2f s"%packet[4] if packet[4].size()==2 else ""
			refresh()
	for id in bikes:
		var b=bikes[id]
		var data=records[id]
		var pos=Vector3(data[0],.02,data[1])
		var alpha=1-exp(-dt*16)
		b.position=pos if b.position.distance_to(pos)>5 else b.position.lerp(pos,alpha)
		b.visible=b.position.distance_to(game.bike.position)>1.1
		b.rotation.y=lerp_angle(b.rotation.y,data[2],alpha)
		var pivot=b.get_child(0)
		pivot.rotation.x=lerpf(pivot.rotation.x,deg_to_rad(data[3]),alpha)
		pivot.position=Vector3.UP*.32-pivot.basis.y*.32
		pivot.get_child(-1).pose(dt,false,0,false,0,int(data[4]),data[3],0,0)

func refresh():
	for id in bikes.keys():
		if not records.has(id) or not records[id][8] or bikes[id].get_meta("parts")!=records[id].slice(5,7)+records[id].slice(9):
			bikes[id].queue_free()
			bikes.erase(id)
	var leader=""
	var score=0.0
	for id in records:
		var d=records[id]
		if d[7]>score:
			leader=id
			score=d[7]
		if int(id)==number or not d[8] or bikes.has(id): continue
		var b=Node3D.new()
		bikes[id]=b
		add_child(b)
		b.set_meta("parts",d.slice(5,7)+d.slice(9))
		var pivot=Node3D.new()
		b.add_child(pivot)
		var parts=Art.bike(pivot,int(d[5]),Color(game.garage.PALETTE[int(d[6])]))
		var pilot=Pilot.new()
		pivot.add_child(pilot)
		if d.size()>=14:
			var settings=ConfigFile.new()
			for i in 4: settings.set_value("pilot",["helmet","jacket","pants","shoes"][i],int(d[9+i]))
			pilot.outfit(settings)
			if d[13]>0:
				for wheel in parts[1]:
					wheel.get_child(1).material_override.albedo_color=Color(game.garage.PALETTE[int(d[13])-1])
		var tag=Label3D.new()
		tag.text="P"+id
		tag.position.y=3
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		b.add_child(tag)
	info="P%d   •   %d/6"%[number,records.size()]
	if leader!="": info+="   P%s %.1fs"%[leader,score]

func _exit_tree():
	socket.close()
