extends StaticBody3D

const Art=preload("res://scripts/art.gd")
const START=Vector3(700,.015,0)
const TITLES=["Primeiro grau","Equilíbrio","Duas poses","Pouso de precisão"]
const GOALS=["Passe de 35° e pouse.","Fique 2 s seguidos no ponto e pouse.","Conte duas poses diferentes e pouse.","Pouse entre 60 e 90 m sem frear forte."]
const TIPS=["Segure Grau ou Espaço até 35°.","Segure Grau e mire na faixa verde.","Estabilize e toque Pose ou T.","Solte Grau ao passar a faixa laranja de 45 m."]
var active=false
var lesson=0
var cleared=0
var peak=0.0
var streak=0.0
var longest=0.0
var poses=0
var impact=0.0
var progress_m=0.0
var verdict=""
var success=false
var delay=-1.0
var has_clip=false
var game
var markers=[]
var geometry=[]
var max_time=0.0

func _ready():
	game=get_parent()
	cleared=int(game.settings.get_value("school","cleared",0))&15
	max_time=game.settings.get_value("school","streak",0.0)
	position=START-Vector3.UP*.015
	build()

func start(index):
	game.restart(false)
	active=true
	lesson=index
	peak=0
	streak=0
	longest=0
	poses=0
	impact=0
	progress_m=0
	verdict=""
	delay=-1
	has_clip=false
	success=false
	game.homes.markers.hide()
	game.traffic.refresh()
	game.safe=START
	game.safe_yaw=0
	game.recover()
	game.sparks.emitting=false
	for item in markers: item.visible=lesson==3

func stop():
	active=false
	delay=-1

func metrics():
	return ["%.0f° / 35°"%peak,"%.2f / 2 s"%longest,"%d / 2 poses"%poses,"%d m"%roundi(progress_m)][lesson]

func hint():
	if delay>=0: return verdict
	if game.pitch>66: return "Baixe a frente"
	if game.timer==0: return TIPS[0] if lesson==0 else "Segure Grau ou Espaço"
	match lesson:
		0: return "Solte e pouse" if peak>=35 else "Levante até 35°"
		1:
			if longest>=2: return "Solte e pouse"
			if game.pitch<49: return "Puxe de leve"
			if game.pitch>59: return "Baixe de leve"
			return "Mantenha no verde"
		2: return "Solte e pouse" if poses>=2 else ("Troque a pose" if poses==1 else "Estabilize por 0,3 s")
		_: return "Solte agora" if progress_m>=45 else "Segure até o laranja"

func tick(dt):
	if delay>=0:
		delay-=dt
		if delay<=0:
			delay=0
			game.hud.open("Boletim")
		return
	progress_m=-game.bike.position.z
	if absf(game.bike.position.x-START.x)>7.2 or progress_m>200 or progress_m< -7:
		verdict="Fora da pista"
		game.finish(false)
		delay=0
		return
	if game.timer<=0: return
	peak=maxf(peak,game.pitch)
	streak=streak+dt if game.balanced() else 0.0
	longest=maxf(longest,streak)
	poses=maxi(poses,game.combo.size())

func finish(landed):
	if not landed: return
	progress_m=-game.bike.position.z
	impact=game.ride.impact
	has_clip=game.timer>=.4
	success=[peak>=35,longest>=1.9999,poses>=2,progress_m>=60 and progress_m<=90 and impact<.72][lesson]
	if absf(game.bike.position.x-START.x)>7.2 or progress_m>200 or progress_m< -7:
		success=false
		verdict="Fora da pista"
	elif success:
		verdict="Meta cumprida!"
		cleared|=1<<lesson
		game.settings.set_value("school","cleared",cleared)
	elif lesson==3:
		verdict="Pouso forte" if impact>=.72 else ("Pouso cedo" if progress_m<60 else "Pouso tarde")
	else:
		verdict=["Faltou altura","Faltou equilíbrio","Faltou outra pose"][lesson]
	max_time=maxf(max_time,longest)
	game.settings.set_value("school","streak",max_time)
	game.save_stats()
	delay=.42

func block(pos,scale_v,tint):
	geometry.append([Transform3D(Basis.from_scale(scale_v),pos),Color(tint)])

func sign_text(pos,msg,size_m):
	var tag=Label3D.new()
	tag.position=pos
	tag.text=msg
	tag.font_size=60
	tag.pixel_size=size_m
	tag.modulate=Color("e6fff9")
	tag.outline_size=4
	add_child(tag)
	return tag

func build():
	Art.collider(self,Vector3(0,-.25,-100),Vector3(80,.5,270))
	block(Vector3(0,-.16,-100),Vector3(400,.28,450),"497a72")
	block(Vector3(0,-.05,-100),Vector3(19,.1,250),"343e52")
	for s in [-1,1]:
		block(Vector3(s*6,.01,-100),Vector3(.14,.015,240),"ecf1e8")
		block(Vector3(s*7,.01,-100),Vector3(1,.02,240),"148888")
		for i in range(-2,45):
			block(Vector3(s*8,.44,-i*5),Vector3(.75,.88,4.95),"1d3445" if i%2 else "f45a36")
			block(Vector3(s*2.5,.01,-i*5),Vector3(.1,.018,2),"e6efe9")
		for i in range(0,11):
			var z=-i*20
			block(Vector3(s*10,4,z),Vector3(.14,8,.14),"222937")
			block(Vector3(s*10,8,z),Vector3(3,.44,.3),"e2f8ea")
			block(Vector3(s*6.6,1,z),Vector3(1.75,2,.18),"142432")
			sign_text(Vector3(s*6.6,1.25,z+.105),str(i*20),.01)
			for j in 6:
				block(Vector3(s*(14+j),j*.54,z),Vector3(1.1,1.1,19.9),["194963","1f6072","34a09a"][j%3])
		for i in 16:
			var h=9+(i*7)%19
			block(Vector3(s*(47+i%4*7),h*.5,8-i*16),Vector3(13,h,13),"546984")
	for d in [30,100,180]:
		for s in [-1,1]: block(Vector3(s*7.55,3.2,-d),Vector3(.55,6.4,.55),"18273a")
		block(Vector3(0,6,-d),Vector3(15.6,1.45,.56),"112436")
		block(Vector3(0,5.26,-d),Vector3(15.6,.08,.57),"3cffcf")
		sign_text(Vector3(0,6,-d+.3),"G R A U   L I F E     /     %d m"%d,.013)
	for i in 24:
		block(Vector3((i-11.5)*.5,.013,-3+(i%2)*.5),Vector3(.5,.02,.5),"f4f6ef")
	for d in [45,60,90]:
		markers.append(Art.part(self,Vector3(0,.022,-d),Vector3(12,.02,1),"ff7621" if d==45 else "33ffc4"))
		markers.append(sign_text(Vector3(0,3.55,-d),"SOLTE" if d==45 else ("POUSE" if d==60 else "FIM"),.011))
	for s in [-1,1]:
		markers.append(Art.part(self,Vector3(5.4*s,.018,-75),Vector3(.7,.01,30),"30edbb"))
	var batch=MultiMeshInstance3D.new()
	var m=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=BoxMesh.new()
	m.mesh.material=StandardMaterial3D.new()
	m.mesh.material.vertex_color_use_as_albedo=true
	m.instance_count=geometry.size()
	for i in geometry.size():
		m.set_instance_transform(i,geometry[i][0])
		m.set_instance_color(i,geometry[i][1])
	batch.multimesh=m
	add_child(batch)
	geometry.clear()
