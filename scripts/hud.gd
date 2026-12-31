extends Control
var game
var quality=0
var diagnostics=false
var last_frame=0
var frame_count=0
var frame_total=0.0
var slowest=0.0
var fps=0.0
var worst_ms=0.0
var spikes=0
var scrub=-2
var page="Grau Life"
var touch=DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
var stick=true
var factor=1.0
var stick_walk=false
var pose_menu=false
var fingers={}
var look_id=-2
var look_origin=Vector2.ZERO
var look_start=Vector2.ZERO
var camera_return=""
var portrait=true
var buttons={}
var menu={}
var drag=""
var custom={}
var knob=Vector2.ZERO
var origins={}
var trim=0.0
var press_anim={}
var fx_time=0.0
var cached_styles={}

const INK=Color("101929ed")
const MINT=Color("43f7cb")
const WHITE=Color("f4f8ff")
const ORANGE=Color("ff6535")
const LABEL={"helmet_toggle":"Cap.","gate":"Portão","poses":"Lista","clutch":"EMBR.","rear":"TRÁS","gas":"GÁS","brake":"FREIO","left":"◀","right":"▶","lift":"GRAU","back":"Puxa","front":"Baixa","reset":"R","cam":"C","pause":"II","bounce":"Mola","trick":"Pose","mount":"Moto","jump":"Pulo","sprint":"Corre","stick":""}

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cfg=game.settings
	diagnostics=cfg.get_value("ui","diagnostics",false)
	stick=cfg.get_value("ui","stick",true)
	custom=cfg.get_value("ui","buttons",{})
	factor=cfg.get_value("ui","size",1.0)
	touch=cfg.get_value("ui","touch",touch)
	quality=clampi(cfg.get_value("ui","quality",1 if touch else 0),0,2)
	apply_quality()
	preload("res://scripts/fullscreen.gd").install()
	open(page)

func apply_quality():
	game.get_viewport().scaling_3d_scale=[1.0,.82,.66][quality]
	game.city.sun.shadow_enabled=quality!=2 and game.settings.get_value("ui","shadow",true)
	game.camera.far=[410,300,175][quality]

func open(next):
	pose_menu=false
	look_id=-2
	game.cockpit.aim=Vector2.ZERO
	if page=="Piloto": game.camera.fov=65
	if page=="Replay" and next!="Replay":
		scrub=-2
		game.replay.close(game)
	for id in fingers.keys(): release(id)
	drag=""
	if page in ["Garagem","Piloto","Oficina"] and next not in ["Garagem","Piloto","Oficina"]:
		game.rider.visible=true
		game.showroom()
	if next in ["Garagem","Piloto","Oficina"]:
		game.rider.visible=next=="Piloto"
		angle=.31
	if next!="": game.cancel_lift()
	page=next
	reveal=0
	alert_time=0
	get_tree().paused=page!=""
	menu.clear()
	queue_redraw()

var reveal=1.0
var angle=.31
func _process(dt):
	if diagnostics and page=="":
		var now=Time.get_ticks_usec()
		if last_frame>0:
			var ms=(now-last_frame)/1000.0
			frame_total+=ms
			frame_count+=1
			slowest=maxf(slowest,ms)
			if ms>50: spikes+=1
			if frame_total>=1000:
				fps=1000*frame_count/frame_total
				worst_ms=slowest
				frame_total=0
				frame_count=0
				slowest=0
		last_frame=now
	else: last_frame=0
	alert_time-=dt
	if page=="Replay": game.replay.update(game,dt)
	reveal=minf(1,reveal+dt*4.2)
	if page=="": fx_time+=dt
	if stick_walk and game.state not in [game.State.WALK,game.State.RUN,game.State.JUMP]:
		for id in fingers.keys():
			if fingers[id]=="stick": release(id)
	for key in buttons:
		press_anim[key]=move_toward(press_anim.get(key,0.0),float(key in fingers.values()),dt*13)
	if page in ["Garagem","Piloto","Oficina"]:
		angle+=dt*.28
		var center=game.SPAWN+Vector3(0,1.02 if page=="Piloto" else .65,-.73)
		var direction=Vector3(cos(angle),0,sin(angle))
		game.camera.position=center+direction*2.45+Vector3.UP*.62
		game.camera.look_at(center+direction.cross(Vector3.UP)*.91)
		if page=="Piloto" and portrait:
			center=game.rider.global_transform*game.rider.get_bone_global_pose(1).origin
			game.camera.position=center+Vector3(.28,.04,-.96)
			game.camera.look_at(center+Vector3(.32,-.1,0))
			game.camera.fov=46

	queue_redraw()

func panel(rect,color,radius=16):
	var key=Vector2i(color.to_rgba32(),radius)
	if not cached_styles.has(key):
		var style=StyleBoxFlat.new()
		style.bg_color=color
		style.set_corner_radius_all(radius)
		cached_styles[key]=style
	draw_style_box(cached_styles[key],rect)

func label(p,msg,height=22,color=WHITE,center=false):
	var font=ThemeDB.fallback_font
	if center: p.x-=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,height).x/2
	draw_string(font,p,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,height,color)

func layout():
	buttons.clear()
	var w=size.x
	var h=size.y
	var positions={"clutch":Vector2(446,h-103),"rear":Vector2(446,h-234),"gas":Vector2(w-81,h-93),"brake":Vector2(w-211,h-90),"lift":Vector2(w-124,h-270),"trick":Vector2(w-289,h-251),"bounce":Vector2(w-359,h-89),"mount":Vector2(w-419,h-249),"back":Vector2(314,h-98),"front":Vector2(314,h-234),"cam":Vector2(w-163,64),"reset":Vector2(w-265,64),"pause":Vector2(w-60,64),"jump":Vector2(w-289,h-251),"sprint":Vector2(w-124,h-270)}
	if page!="Editar":
		if game.state in [game.State.WALK,game.State.RUN]:
			positions.helmet_toggle=Vector2(w-420,h-98)
			if game.city.workshop.near_gate(game): positions.gate=Vector2(w-563,h-98)
		if game.riding() and game.pitch>3: positions.poses=Vector2(w-125,h-409)
	if stick: positions.stick=Vector2(143,h-169)
	else:
		positions.left=Vector2(75,h-155)
		positions.right=Vector2(201,h-155)
	for a in positions:
		if page!="Editar":
			if game.state in [game.State.PAIN,game.State.FALL,game.State.RAGDOLL,game.State.RISE] and a not in ["pause","reset","mount"]: continue
			if a=="mount" and not game.riding() and not game.homes.inside and not game.near_bike() and game.state!=game.State.PAIN: continue
			if a=="mount" and (game.school.active or game.avenue.active or (game.riding() and game.speed>.4)): continue
			if a in ["back","front","trick"] and game.pitch<3 and a not in fingers.values(): continue
			if game.riding() and a in ["jump","sprint"]: continue
			if not game.riding() and a in ["trick","lift","bounce","front","back","rear","clutch"]: continue
		elif a in ["jump","sprint"]: continue
		var radius={"stick":103,"lift":74,"gas":62,"brake":56,"sprint":68,"cam":40,"reset":40,"pause":40}.get(a,52)*factor
		var key={"jump":"trick","sprint":"lift"}.get(a,a)
		var pos=custom[key]*size if custom.has(key) else positions[a]
		buttons[a]=[pos.clamp(Vector2.ONE*radius,size-Vector2.ONE*radius),radius]

func _draw():
	if page=="Replay":
		replay_panel()
		return
	layout()
	if page!="" and page!="Editar":
		draw_rect(Rect2(Vector2.ZERO,size),Color("08122768"))
		panel(Rect2(46,40,500,size.y-80),INK,26)
		label(Vector2(90,99),"G L    /    B E T A     1 4",18,MINT)
		label(Vector2(86,175),page.to_upper(),42 if page=="Configurações" else 49)
		if page in ["Escola","Boletim"]:
			school_panel()
			return
		if page in ["Missões","Casas","Oficina"]:
			career_panel()
			return
		if page=="Grau Life":
			action("Pátio","Começar a pé   /   Sul",Rect2(585,185,300,54),true)
			action("Escola","Escola de grau",Rect2(864,52,285,54),true)
		if page in ["Pausa","Grau Life"] and not game.replay.clip.is_empty():
			action("Replay","Rever último grau",Rect2(585,119,270,54),true)
		if page=="Câmera":
			for i in 5:
				var y=201+i*68
				label(Vector2(80,y+34),game.cockpit.TITLES[i],19)
				action("dec"+str(i),"−",Rect2(310,y,54,50))
				label(Vector2(403,y+33),game.cockpit.readout(i),18,MINT,true)
				action("inc"+str(i),"+",Rect2(446,y,54,50))
			for i in 3:
				action("preset"+str(i),game.cockpit.NAMES[i],Rect2(74+i*148,550,142,50),true)
			action("Fechar visão","Voltar",Rect2(74,611,438,49))
			return
		if page in ["Configurações","Pausa"]:
			action("Ajustar visão","Primeira pessoa",Rect2(585,105 if page=="Configurações" else 193,300,56),true)
		if page=="Pausa":
			balance_panel()
		if page=="Configurações":
			panel(Rect2(580,185,530,178),INK)
			action("Qualidade","Imagem   /   "+["Nítida","Equilibrada","Leve"][quality],Rect2(610,215,470,56),true)
			label(Vector2(610,317),["Resolução 3D completa","82% de resolução 3D","66% de resolução 3D, sem sombras"][quality],20)
			panel(Rect2(580,380,530,206),INK)
			action("Diagnóstico","Diagnóstico   /   "+("Ligado" if diagnostics else "Desligado"),Rect2(610,403,470,52),diagnostics)
			label(Vector2(610,490),"FPS e quadro mais lento do último intervalo.",19)
			label(Vector2(610,522),"Quadros acima de 50 ms nesta sessão     %d"%spikes,18,MINT)
			label(Vector2(610,555),"Medição local durante o jogo.",18)
		var entries=["Jogar","Desafio da Avenida","Garagem","Cidade","Configurações","Controles"]
		match page:
			"Grupos":
				var net=game.group
				entries=["Vila","Centro","Quadra","Pilotar","Sair da sala","Voltar"]
				panel(Rect2(580,162,size.x-632,423),INK)
				label(Vector2(612,218),"ENCONTRO   /   "+net.room.to_upper().left(14),24,MINT)
				label(Vector2(612,259),net.info if net.info!="" else "Escolha uma sala e depois toque em Pilotar.",20)
				label(Vector2(612,299),"Melhor grau com pouso   •   %d s"%net.remaining,19)
				var rank=0
				for id in net.standings():
					rank+=1
					label(Vector2(612,302+rank*38),"%dº   P%s     %.2f s"%[rank,id,net.round_scores[id]],22,MINT if int(id)==net.number else WHITE)
				label(Vector2(612,565),net.winner if net.winner!="" else "Rodadas de 90 s   •   servidor WebSocket necessário",17)
			"Pausa": entries=["Continuar","Cidade","Configurações","Controles","Reiniciar","Passeio livre" if game.avenue.active else "Desafio da Avenida","Menu inicial"]
			"Cidade":
				var tour=game.tour
				label(Vector2(90,229),"Caça às medalhas",26,MINT)
				label(Vector2(90,270),"Passe de grau nas moedas amarelas.",20)
				label(Vector2(90,301),"Levante a frente a pelo menos 24°.",20)
				label(Vector2(90,348),"%d / 9   •   "%tour.count+("Ouro liberado!" if tour.count==9 else "Complete para ganhar Ouro"),19,MINT)
				label(Vector2(90,389),"Melhor grau com pouso   %d m"%tour.best_distance,20)
				label(Vector2(90,425),"Recorde de poses   %d / 7"%game.best_combo,20)
				entries=["Partir • Vila Sul","Horário   "+game.city.TIMES[game.city.mode],"Trânsito   "+("Ligado" if game.traffic.enabled else "Desligado"),"Voltar"]
				var center=Vector2((size.x+540)/2,size.y/2)
				panel(Rect2(center-Vector2(238,265),Vector2(476,530)),INK)
				label(center+Vector2(0,-216),"MAPA DAS MEDALHAS",21,MINT,true)
				for road in [-66,0,66]:
					draw_rect(Rect2(center+Vector2(road*1.48-9,-195),Vector2(18,390)),Color("50627c"))
					draw_rect(Rect2(center+Vector2(-195,road*1.48-9),Vector2(390,18)),Color("50627c"))
				for i in tour.SPOTS.size():
					var point=center+tour.SPOTS[i]*1.48
					var found=tour.collected & (1<<i)
					draw_circle(point,11,MINT if found else Color("ffcd35"))
				var pos=game.focus()
				draw_circle(center+Vector2(pos.x,pos.z)*1.48,7,WHITE)
				label(center+Vector2(0,236),"Branco • você     Verde • coletada",18,WHITE,true)
			"Garagem":
				var g=game.garage
				label(Vector2(90,236),g.MODELS[g.model],34,MINT)
				label(Vector2(90,271),g.NOTES[g.model],21)
				for i in g.available(game):
					var pos=Vector2(113+i*59,323)
					if i==g.paint: draw_circle(pos,26,WHITE)
					draw_circle(pos,22,INK)
					draw_circle(pos,19,Color(g.PALETTE[i]))
					menu["Cor "+str(i)]=Rect2(pos-Vector2(29,29),Vector2(58,58))
				action("Rodas","Aros   /   "+("Carroceria" if g.rims==0 else g.COLORS[g.rims-1]),Rect2(580,size.y-112,255,54))
				if not g.unlocked:
					action("Brasa","Comprar Brasa 900   •   950 GL",Rect2(850,size.y-112,340,54),true)
					label(Vector2(855,size.y-126),"Saldo insuficiente" if alert_time>0 else "Saldo   %d GL"%game.career.credits,21)
				entries=["Trocar moto","Pintura   "+g.COLORS[g.paint],"Piloto","Oficina","Jogar","Voltar"]
			"Piloto":
				var r=game.rider
				action("Pele","Pele  "+str(r.complexion+1),Rect2(580,size.y-110,154,54))
				action("Viseira","Abrir viseira" if r.closed else "Fechar viseira",Rect2(745,size.y-110,220,54))
				action("Retrato","Corpo" if portrait else "Rosto",Rect2(976,size.y-110,161,54))
				for row in 4:
					var selected=[r.helmet,r.jacket,r.pants,r.shoes][row]
					var y=210+row*82
					label(Vector2(90,y),["Capacete","Jaqueta","Calça","Tênis"][row]+"   /   "+r.NAMES[selected],23,MINT)
					for i in r.SWATCHES.size():
						var pos=Vector2(113+i*59,y+48)
						if i==selected: draw_circle(pos,26,WHITE)
						draw_circle(pos,22,INK)
						draw_circle(pos,19,Color(r.SWATCHES[i]))
						menu[["helmet ","jacket ","pants ","shoes "][row]+str(i)]=Rect2(pos-Vector2(29,29),Vector2(58,58))
				entries=["Jogar","Garagem"]
			"Resultado","Queda":
				var score="%d / 15 estrelas" % game.avenue.stars if page=="Resultado" else "Tente pousar com segurança"
				label(Vector2(90,260),score,25,MINT)
				label(Vector2(90,310),"Recorde   %d / 15"%game.avenue.record,21)
				entries=["Tentar de novo","Passeio livre"]
			"Avenida":
				for i in 5:
					label(Vector2(90,235+i*39),["Passe pelos 5 arcos de grau.","+1 por passar acima de 24°","+1 por equilibrar entre 49° e 59°","+1 em pé ou de lado • T ou Pose","Pouse após o último arco."][i],21,MINT if i==0 else WHITE)
				entries=["Largar","Voltar"]
			"Configurações":
				entries=["Motor   "+("SIM" if game.sound else "NÃO"),"Toque   "+("SIM" if touch else "NÃO"),"Direção   "+("Analógico" if stick else "Setas"),"Tamanho   %d%%"%roundi(factor*100),"Posicionar botões","Sombras   "+("Modo leve" if quality==2 else ("SIM" if game.city.sun.shadow_enabled else "NÃO")),"Voltar"]
			"Controles":
				entries=["Voltar"]
				var i=0
				for line in ["W / S    Acelera e freia • anda a pé","A / D    Direção     C    Câmera","Espaço    Grau    Q / E    Puxa / baixa","M + T   Cadeira / Surfe   •   S + M   RL","F    Monta / desce parado","Shift    Corre     J    Pula a pé","R    Recupera     Esc    Pausa","Espaço acelera e dá grau sozinho.","X   Embreagem    Z   Freio traseiro"]:
					label(Vector2(90,225+i*36),line,20)
					i+=1
		if page=="Pausa" and game.school.active: entries=["Continuar","Repetir aula","Escola","Configurações","Controles","Passeio livre","Menu inicial"]
		if not OS.has_feature("web") and page in ["Grau Life","Pausa"]:
			entries.append("Tela cheia" if get_window().mode==Window.MODE_WINDOWED else "Sair da tela cheia")
		for i in entries.size():
			var top=216
			if page=="Controles": top=558
			if page=="Garagem": top=367
			if page in ["Cidade","Avenida","Resultado","Queda"]: top=450
			if page=="Piloto": top=545
			var compact=page in ["Grau Life","Pausa","Garagem"]
			var rect=Rect2(88-32*pow(1-reveal,3),top+i*(50 if compact else 59),413,46 if compact else 53)
			menu[entries[i]]=rect
			panel(rect,MINT if i==0 else Color("293950"),12)
			label(rect.position+Vector2(22,35),entries[i],22,INK if i==0 else WHITE)
		if page=="Grau Life":
			lobby()
			label(Vector2(90,size.y-119),"MELHOR GRAU",17,MINT)
			label(Vector2(90,size.y-79),"%.2f s    /    %d pts"%[game.best_time,game.best_score],31)
			label(Vector2(590,size.y-40),"Low_poly City v2  •  Riyan  /  CC BY 4.0",16)
		return
	if page=="Editar":
		menu["Padrão"]=Rect2(size.x/2-115,125,230,50)
		panel(menu["Padrão"],INK)
		label(Vector2(size.x/2,159),"Restaurar posições",20,WHITE,true)
		menu["Salvar"]=Rect2(size.x/2-100,35,200,66)
		panel(menu.Salvar,MINT)
		label(Vector2(size.x/2,77),"Salvar",25,INK,true)
	else:
		draw_motion()
		if diagnostics:
			var x0=size.x-270
			panel(Rect2(x0,231,251,91),INK,12)
			label(Vector2(x0+13,257),"%.0f FPS    /    %.0f ms máx."%[fps,worst_ms] if fps>0 else "Medindo quadros…",19,MINT)
			label(Vector2(x0+13,284),"Motor %d%%    Freio %d%%"%[game.ride.power*100,game.ride.pressure*100],17)
			label(Vector2(x0+13,308),"Traseiro %d%%    Emb. %d%%"%[game.ride.rear*100,game.ride.clutch*100],17)
		if not game.school.active and game.group.room!="" and game.group.remaining>0:
			panel(Rect2(18,349,240,36),INK)
			label(Vector2(138,374),game.group.winner if game.group.remaining>82 and game.group.winner!="" else "Rodada %ds  •  %.1fs"%[game.group.remaining,game.group.round_scores.get(str(game.group.number),0)],17,WHITE,true)
		if not game.school.active and game.group.info!="":
			panel(Rect2(18,307,240,36),INK)
			label(Vector2(138,332),game.group.info,17,MINT,true)
		trip()
		var x=size.x*.5
		if game.riding():
			panel(Rect2(x-223,22,446,110),Color("091528e5"),22)
			draw_line(Vector2(x-105,40),Vector2(x-105,111),Color("455363"),2)
			for tick in 9:
				var col=ORANGE if tick>=7 else MINT
				draw_rect(Rect2(x-201+tick*10,77,7,4),col if game.ride.rpm/game.ride.LIMIT[game.garage.model]*9>tick else Color("586376"))
			label(Vector2(x-202,68),"%03d"%roundi(game.speed*3.6),39)
			label(Vector2(x-198,101),"KM/H  %dª"%(game.ride.gear+1),15,MINT)
			label(Vector2(x-87,64),"%.1f°    %.2f s    %d pts"%[game.pitch,game.timer,int(game.points)],21)
			draw_rect(Rect2(x-86,87,280,10),Color("495464"))
			draw_rect(Rect2(x-86,87,280*game.pitch/game.fall_angle,10),MINT if game.pitch<68 else ORANGE)
			draw_rect(Rect2(x-86+280*49/game.fall_angle,82,280*10/game.fall_angle,20),Color("43f7cb65"))
			draw_rect(Rect2(x-86+280*54/game.fall_angle,83,3,18),WHITE)
			var cursor=x-86+280*minf(1,game.pitch/game.fall_angle)
			draw_circle(Vector2(cursor,92),7,WHITE)
			if game.riding() and game.timer==0:
				label(Vector2(x+50,119),"RL   %d°"%game.ride.rl if game.ride.rl>2 else "%d RPM   •   %s"%[game.ride.rpm,"CORTE" if game.ride.cut else ("EMBREAGEM" if game.ride.clutch>.1 else game.garage.MODELS[game.garage.model])],15,MINT,true)
			if game.timer>0:
				for i in game.POSES.size():
					draw_circle(Vector2(x-191+i*13,116),5,MINT if game.combo.has(i) else Color("445973"))
				label(Vector2(x+52,121),"%d m     ×%.1f     %s"%[int(game.distance),game.multiplier,game.POSES[game.style]],16,MINT if game.balanced() else WHITE,true)
		elif game.state in [game.State.WALK,game.State.RUN,game.State.JUMP]:
			panel(Rect2(x-164,24,328,56),INK)
			var activity="Correndo" if game.state==game.State.RUN else "A pé"
			var hat="Tirar" if game.rider.worn else "Pôr"
			label(Vector2(x,61),activity+"   /   "+hat+" capacete [K]",20,MINT,true)
		var line=""
		if game.riding() and game.speed==0: line="Segure Grau" if touch else "Segure Espaço"
		if game.sparks.emitting: line="Raspão!  +195/s"
		elif game.pitch>67: line="Baixe a frente!"
		elif game.combo.size()>=5: line="Pouse para +%d!"%game.combo_bonus()
		elif game.timer>0: line=game.balance.hint(game)
		if game.avenue.active: line=game.avenue.hint(game.bike.position)
		if game.school.active: line=""
		menu.erase("Rever")
		if game.note_time>0:
			line=game.stunt_note
			if game.riding() and game.timer==0 and not game.replay.clip.is_empty() and not game.avenue.active and not game.school.active:
				action("Rever","Rever   [V]",Rect2(x+169,146,138,50))
		if game.balance.result_time>0 and game.note_time>0 and game.riding():
			line=""
			panel(Rect2(x-169,142,332,65),INK)
			label(Vector2(x-3,167),game.balance.last,18,WHITE,true)
			label(Vector2(x-3,193),game.balance.detail,17,MINT,true)
		if not game.riding(): line=""
		if game.near_bike(): line="F  •  Montar"
		if game.city.workshop.near_gate(game):
			line=["G  •  Abrir portão","Abrindo…","G  •  Fechar portão","Fechando…"][game.city.workshop.stage]
			if game.city.workshop.stage==2 and game.city.workshop.blocked(game): line="Libere a passagem"
		if game.state==game.State.PAIN and game.elapsed>.62: line="F  •  A pé    R  •  Moto"
		if not game.riding() or game.pitch<3: pose_menu=false
		for i in game.POSES.size():
			var key="pose_"+str(i)
			menu.erase(key)
			if pose_menu:
				var pos=Vector2(x-399+i*114,210)
				action(key,game.POSES[i],Rect2(pos,Vector2(109,54)),i==game.style)
		if line:
			panel(Rect2(x-154,146,308,50),INK)
			label(Vector2(x,179),line,23,MINT,true)
	if touch or page=="Editar":
		for a in buttons:
			control_button(a,buttons[a][0],buttons[a][1])

func draw_motion():
	if not game.riding(): return
	var strength=clampf((game.speed-21)/20,0,1)
	if strength>.01:
		for i in 18:
			var t=fposmod(fx_time*2+i*.618,1)
			var origin=size*.5+Vector2(0,size.y*.06)
			var ray=Vector2((1 if i%2 else -1)*size.x*.62,sin(i*9.7)*size.y*.64)
			var start=origin+ray*(.58+t*.39)
			draw_line(start,start+ray*(.04+strength*.065),Color(1,1,1,.24*strength*sin(PI*t)),1.8,true)
	if game.ride.impact>.4:
		draw_rect(Rect2(Vector2.ZERO,size),Color(1,.89,.65,(game.ride.impact-.4)*.105))

func control_button(a,pos,radius):
	var amount=press_anim.get(a,0.0)
	var r=radius*(1-.085*amount)
	var accent=ORANGE if a=="lift" else (Color("ff696c") if a=="brake" else MINT)
	var bg=Color("0a1529ce").lerp(accent,amount)
	var fg=INK if amount>.55 else WHITE
	var center=pos+Vector2.DOWN*amount*4
	if a=="stick":
		draw_circle(pos,r,Color("0a142878"))
		draw_arc(pos,r,0,TAU,48,Color("c0ddf6a0"),2,true)
		for s in [-1,1]:
			draw_polyline(PackedVector2Array([pos+Vector2(.63*s,-.13)*r,pos+Vector2(.78*s,0)*r,pos+Vector2(.63*s,.13)*r]),WHITE,3,true)
		var handle=pos+knob*r*.59
		draw_circle(handle,r*.375,INK)
		draw_circle(handle,r*.32,MINT)
		draw_circle(handle,r*.15,Color("17c8a8"))
		return
	if a=="lift":
		bg=ORANGE.lerp(Color("ffba56"),amount)
		fg=INK
	draw_circle(center+Vector2.DOWN*5,r,Color("05102880"))
	draw_circle(center,r,bg)
	draw_arc(center,r,0,TAU,52,Color("d5edffb0"),2,true)
	if a in ["gas","brake","lift","sprint","jump"]:
		draw_arc(center,r-6,PI*.99,PI*2.01,28,accent if a!="lift" else WHITE,4,true)
	if a=="pause":
		for x in [-8,8]: draw_rect(Rect2(center+Vector2(x-3,-12),Vector2(6,24)),fg)
	elif a=="cam":
		panel(Rect2(center-Vector2(18,12),Vector2(36,24)),fg,5)
		draw_circle(center,9,bg)
		draw_circle(center,5,fg)
		draw_rect(Rect2(center-Vector2(8,16),Vector2(16,5)),fg)
	elif a in ["left","right"]:
		var s=-1 if a=="left" else 1
		draw_polyline(PackedVector2Array([center+Vector2(-9*s,-18),center+Vector2(10*s,0),center+Vector2(-9*s,18)]),fg,5,true)
	else:
		var title=LABEL[a]
		if a=="mount" and game.state==game.State.PAIN: title="A pé"
		if game.homes.inside and a=="mount": title="Sair"
		if a=="gate" and game.city.workshop.stage==2: title="Fechar"
		if not game.riding() and a in ["gas","brake"]: title="Anda" if a=="gas" else "Volta"
		if a=="lift":
			for i in 2:
				var p=center+Vector2.UP*r*(.27+i*.14)
				draw_polyline(PackedVector2Array([p+Vector2(-.18,.08)*r,p,p+Vector2(.18,.08)*r]),fg,3,true)
			label(center+Vector2.DOWN*r*.22,title,roundi(24*factor),fg,true)
			if amount>.1: draw_circle(center+Vector2(r*1.09,-trim*r*.76),6,WHITE)
		else:
			label(center+Vector2.DOWN*7,title.to_upper(),roundi(18*factor),fg,true)

func street_offsets():
	var pos=game.focus()
	var roads=[]
	for road in [-66,0,66]:
		roads.append(Vector2(road-pos.x,road-pos.z)*1.2)
	return roads

func map():
	var origin=Vector2(116,114)
	panel(Rect2(20,18,192,192),INK)
	for offset in street_offsets():
		var x=offset.x
		var y=offset.y
		if absf(x)<86: draw_rect(Rect2(origin+Vector2(x-7,-90),Vector2(14,180)),Color("637089"))
		if absf(y)<86: draw_rect(Rect2(origin+Vector2(-90,y-7),Vector2(180,14)),Color("637089"))
	if not game.avenue.active:
		var pos=game.focus()
		if pos.z>80:
			var block=Rect2(origin+Vector2(-48-pos.x,135-pos.z)*1.2,Vector2(192,69))
			var court=Vector2(98-pos.x,179-pos.z)*1.2
			var area=block.intersection(Rect2(26,24,180,180))
			if area.has_area(): draw_rect(area,Color("516983"))
			if absf(court.x)<80 and absf(court.y)<80: draw_arc(origin+court,7,0,TAU,16,MINT,3)
			for shop in game.city.STOPS:
				var pt=Vector2(shop.x-pos.x,shop.z-pos.z)*1.2
				if absf(pt.x)<86 and absf(pt.y)<86: draw_circle(origin+pt,4,ORANGE)
		for token in game.tour.tokens:
			if not token.visible: continue
			var diff=token.position-pos
			var dot=Vector2(diff.x,diff.z)*1.2
			if absf(dot.x)<88 and absf(dot.y)<88: draw_circle(origin+dot,5,Color("ffcd35"))
		panel(Rect2(20,216,192,38),INK)
		label(Vector2(116,242),"GL   %d / 9"%game.tour.count,19,Color("ffcd35"),true)
	if not game.avenue.active:
		for door in game.homes.DOORS:
			var d=door-game.focus()
			var pt=Vector2(d.x,d.z)*1.2
			if pt.length()<86: draw_rect(Rect2(origin+pt-Vector2(4,4),Vector2(8,8)),MINT)
		if game.career.route>=0:
			var target=game.career.beacon.position-game.bike.position
			draw_arc(origin+(Vector2(target.x,target.z)*1.2).limit_length(80),9,0,TAU,22,MINT,4)
	if game.avenue.active and game.avenue.passed<5:
		var p=game.focus()
		var offset=(game.avenue.COURSE[game.avenue.passed]-Vector2(p.x,p.z))*1.2
		draw_circle(origin+offset.limit_length(80),6,ORANGE)
	for car in game.traffic.cars:
		if not car.visible: continue
		var delta=car.position-game.focus()
		var marker=Vector2(delta.x,delta.z)*1.2
		if absf(marker.x)<86 and absf(marker.y)<86:
			draw_circle(origin+marker,4,ORANGE)
	for marker in [game.city.workshop.DOOR,game.bike.position]:
		if marker==game.bike.position and game.riding(): continue
		var d=marker-game.focus()
		var point=Vector2(d.x,d.z)*1.2
		if point.length()<85: draw_circle(origin+point,6,Color("ff547e") if marker==game.bike.position else Color("ffdf62"))
	var yaw=game.bike.rotation.y if game.riding() else game.rider.rotation.y
	var triangle=PackedVector2Array()
	for pt in [Vector2(0,-16),Vector2(11,11),Vector2(0,6),Vector2(-11,11)]:
		triangle.append(origin+pt.rotated(-yaw))
	draw_colored_polygon(triangle,MINT)

var previous="Grau Life"
func select(title):
	if title.begins_with("assist_"):
		game.balance.choose(game.settings,int(title.right(1)))
		game.save_stats()
		return
	if title.begins_with("pose_"):
		if game.choose_pose(int(title.right(1))): pose_menu=false
		else:
			game.stunt_note="Estabilize o grau"
			game.note_time=1
		return
	if page in ["Grau Life","Pausa","Boletim"]: previous=page
	if title.begins_with("Aula "): game.school.start(int(title.right(1)))
	if page=="Garagem" and title=="Oficina": previous="Garagem"

	if title.begins_with("Cor "):
		game.garage.cycle(game,false,int(title.get_slice(" ",1)))
	if title.get_slice(" ",0) in ["helmet","jacket","pants","shoes"] and title.contains(" "):
		game.settings.set_value("pilot",title.get_slice(" ",0),int(title.get_slice(" ",1)))
		game.rider.outfit(game.settings)
	if page=="Câmera" and title!="Fechar visão":
		game.cockpit.configure(game,int(title.right(1)),0 if title.begins_with("preset") else (1 if title.begins_with("inc") else -1))
	career_action(title)
	match title.split("  ")[0]:
		"Pátio": game.city.workshop.start(game)
		"Escola": open("Escola")
		"Repetir aula": game.school.start(game.school.lesson)
		"Próxima aula": game.school.start((game.school.lesson+1)%4)
		"Missões","Casas","Oficina": open(title)
		"Ajustar visão":
			camera_return=page
			open("Câmera")
		"Fechar visão": open(camera_return)
		"Retrato":
			portrait=!portrait
			game.camera.fov=65
		"Pele","Viseira":
			if title=="Pele": game.settings.set_value("pilot","complexion",(game.rider.complexion+1)%4)
			else: game.settings.set_value("pilot","closed",!game.rider.closed)
			game.rider.outfit(game.settings)
		"Piloto": open("Piloto")
		"Trânsito":
			game.traffic.enabled=!game.traffic.enabled
			game.traffic.refresh()
			game.settings.set_value("city","traffic",game.traffic.enabled)
		"Cidade": open("Cidade")
		"Partir • Vila Sul":
			game.restart(false)
			game.safe=Vector3(-2.7,.015,124)
			game.safe_yaw=PI
			game.recover()
		"Horário":
			game.city.mode=(game.city.mode+1)%game.city.TIMES.size()
			game.city.update_light()
			game.settings.set_value("ui","time",game.city.mode)
		"Garagem": open("Garagem")
		"Trocar moto": game.garage.cycle(game,true)
		"Rodas":
			game.garage.rims=(game.garage.rims+1)%7
			game.settings.set_value("garage","rims",game.garage.rims)
			game.garage.equip(game)
		"Brasa":
			if not game.garage.buy(game): insufficient()
		"Encontro": game.career.start(4)
		"Grupos": open("Grupos")
		"Sair da sala": game.group.leave()
		"Pilotar": select("Jogar")
		"Vila","Centro","Quadra": game.group.enter(title.to_lower())
		"Pintura": game.garage.cycle(game,false)
		"Tela cheia": get_window().mode=Window.MODE_FULLSCREEN
		"Sair da tela cheia": get_window().mode=Window.MODE_WINDOWED
		"Menu inicial":
			game.first=false
			game.restart(false)
			game.showroom()
			open("Grau Life")
		"Jogar":
			open("")
			game.homes.leave()
		"Continuar": open("")
		"Reiniciar": game.restart(game.avenue.active)
		"Desafio da Avenida": open("Avenida")
		"Largar","Tentar de novo": game.restart(true)
		"Passeio livre": game.restart(false)
		"Motor":
			game.sound=!game.sound
			game.settings.set_value("ui","sound",game.sound)
		"Controles","Configurações": open(title)
		"Voltar":
			open(previous)
			if page=="Garagem": previous="Grau Life"
		"Toque": touch=!touch
		"Direção": stick=!stick
		"Tamanho": factor=.8 if factor>=1.19 else factor+.1
		"Sombras":
			if quality!=2: game.city.sun.shadow_enabled=!game.city.sun.shadow_enabled
		"Diagnóstico":
			diagnostics=!diagnostics
			game.settings.set_value("ui","diagnostics",diagnostics)
			frame_count=0
			frame_total=0
			slowest=0
			fps=0
			worst_ms=0
			last_frame=0
		"Qualidade":
			quality=(quality+1)%3
			game.settings.set_value("ui","quality",quality)
			apply_quality()
		"Rever":
			previous=""
			open("Replay")
			game.replay.begin(game)
		"Replay":
			if not game.replay.clip.is_empty():
				open("Replay")
				game.replay.begin(game)
		"Fechar": open(previous)
		"Ângulo": game.replay.view=(game.replay.view+1)%3
		"Ritmo": game.replay.rate={.25:.5,.5:1.0,1.0:.25}[game.replay.rate]
		"Rodar":
			if game.replay.time>=game.replay.clip.size()-1: game.replay.time=0
			game.replay.playing=not game.replay.playing
		"Posicionar botões":
			touch=true
			open("Editar")
		"Padrão": custom.clear()
		"Salvar": open("Configurações")
	menu.clear()
	game.settings.set_value("ui","stick",stick)
	if title.begins_with("Toque") or page=="Editar": game.settings.set_value("ui","touch",touch)
	game.settings.set_value("ui","size",factor)
	game.settings.set_value("ui","buttons",custom)
	if quality!=2: game.settings.set_value("ui","shadow",game.city.sun.shadow_enabled)
	game.save_stats()

func release(id):
	if not fingers.has(id): return
	var a=fingers[id]
	fingers.erase(id)
	origins.erase(id)
	if a=="lift": trim=0
	if a=="stick":
		for direction in ["gas","brake"]:
			if direction not in fingers.values() and stick_walk: Input.action_release(direction)
		stick_walk=false
		knob=Vector2.ZERO
		Input.action_release("left")
		Input.action_release("right")
	elif a not in fingers.values(): Input.action_release(a)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and page=="":
		open("Pausa")

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if page=="" and e.is_action_pressed("poses"): pose_menu=!pose_menu
		if e.is_action_pressed("replay") and page=="" and not game.school.active and game.riding() and game.timer==0 and not game.replay.clip.is_empty():
			select("Rever")
			return
		if page=="Boletim" and e.keycode in [KEY_ENTER,KEY_R]:
			select("Repetir aula")
			return
		if page=="Boletim" and e.keycode==KEY_ESCAPE:
			select("Escola")
			return
		if e.keycode==KEY_H and page=="" and not game.school.active: select("Bancada" if game.homes.inside else ("Loja" if game.city.nearby_shop()>=0 else "Porta"))
		if e.keycode==KEY_ENTER and page in ["Avenida","Resultado","Queda"]: select("Largar")
		elif e.keycode==KEY_ESCAPE and page in ["Resultado","Queda"]: select("Passeio livre")
		elif e.keycode==KEY_ENTER and page=="Grau Life": select("Jogar")
		elif e.is_action_pressed("pause") and page=="": open("Pausa")
		elif e.keycode==KEY_ESCAPE and page=="Câmera": open(camera_return)
		elif e.keycode==KEY_ESCAPE and page=="Piloto": open("Garagem")
		elif e.keycode==KEY_ESCAPE and page!="": select("Continuar" if page=="Pausa" else "Voltar")
		return
	var mouse=e is InputEventMouseButton or e is InputEventMouseMotion
	if not mouse and not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	if mouse and e.device==InputEvent.DEVICE_ID_EMULATION: return
	var id=-1 if mouse else e.index
	var p=e.position
	if id==look_id:
		if e is InputEventMouseMotion or e is InputEventScreenDrag:
			var delta=(look_origin-p)/size
			game.cockpit.aim=Vector2(look_start.x+delta.x*TAU*1.6,clampf(look_start.y+delta.y*2,-.64,.54))
		elif not e.pressed:
			look_id=-2
			game.orbit.x=wrapf(game.orbit.x,-PI,PI)
			game.cockpit.look.x=wrapf(game.cockpit.look.x,-PI,PI)
			game.cockpit.aim=game.orbit if game.state==game.State.WALK else Vector2.ZERO
		return
	if page=="Replay":
		if e is InputEventMouseButton or e is InputEventScreenTouch:
			if not e.pressed and id==scrub:
				scrub=-2
				return
			if e.pressed and Rect2(85,size.y-160,size.x-170,46).has_point(p): scrub=id
		if id==scrub:
			game.replay.playing=false
			game.replay.time=clampf((p.x-100)/(size.x-200),0,1)*(game.replay.clip.size()-1)
			return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed:
			release(id)
			drag=""
			return
		if not mouse and not game.settings.has_section_key("ui","touch"): touch=true
		for title in menu:
			if menu[title].has_point(p):
				select(title)
				return
		if page!="" and page!="Editar": return
		for a in buttons:
			if not touch: break
			if buttons[a][0].distance_to(p)>buttons[a][1]: continue
			if page=="Editar":
				drag=a
				return
			if a=="poses":
				pose_menu=!pose_menu
				return
			if a=="pause":
				open("Pausa")
				return
			fingers[id]=a
			origins[id]=p
			if a!="stick": Input.action_press(a)
			break
		if page=="" and look_id==-2 and not fingers.has(id) and (game.riding() or game.state in [game.State.WALK,game.State.RUN,game.State.JUMP,game.State.ON,game.State.OFF]):
			look_id=id
			look_origin=p
			look_start=game.cockpit.aim
	if drag!="": custom[drag]=p/size
	if fingers.get(id)=="lift" and buttons.has("lift"):
		var travel=(origins[id].y-p.y)/buttons.lift[1]
		trim=signf(travel)*clampf((absf(travel)-.16)/1.12,0,1)
	if fingers.get(id)=="stick" and buttons.has("stick"):
		knob=((p-buttons.stick[0])/buttons.stick[1]).limit_length(1)
		if game.state in [game.State.WALK,game.State.RUN,game.State.JUMP]:
			stick_walk=true
			for sign_y in [-1,1]:
				var key="gas" if sign_y<0 else "brake"
				if key in fingers.values(): continue
				if knob.y*sign_y>.12: Input.action_press(key,absf(knob.y))
				else: Input.action_release(key)
		for s in [-1,1]:
			var a="left" if s<0 else "right"
			if knob.x*s>.09: Input.action_press(a,pow((absf(knob.x)-.09)/.91,1.28))
			else: Input.action_release(a)

var alert=""
var alert_time=0.0

func action(id,text,rect,primary=false):
	menu[id]=rect
	panel(rect,MINT if primary else Color("263952f5"),13)
	label(rect.get_center()+Vector2(0,7),text,20,INK if primary else WHITE,true)

func lobby():
	var c=game.career
	var width=size.x-628
	var top=size.y-179
	action("Grupos","Grupos   /   "+("entrar" if game.group.room=="" else game.group.room.left(12)),Rect2(585,52,270,54))
	panel(Rect2(584,top,width,121),INK,19)
	label(Vector2(606,top+33),"CARREIRA    /    %d GL"%c.credits,19,MINT)
	label(Vector2(440+width,top+33),"%d entregas"%c.deliveries,18,WHITE)
	var w=(width-56)/3
	for i in 3:
		var title=["Missões","Oficina","Casas"][i]
		action(title,title,Rect2(604+i*(w+8),top+51,w,52),i==0)

func career_panel():
	var c=game.career
	var h=game.homes
	var x=582
	var w=size.x-x-54
	label(Vector2(90,223),"SALDO     %d GL"%c.credits,22,MINT)
	if page=="Oficina":
		for i in c.MODS.size():
			var status="Remover" if c.has(i) else ("Instalar" if c.owned & (1<<i) else "%d GL"%c.COST[i])
			var y=248+66*i
			action("mod%d"%i,c.MODS[i]+"   /   "+status,Rect2(88,y,414,39),c.has(i))
			label(Vector2(94,y+58),c.DESC[i],15)
		action("Voltar","Voltar",Rect2(88,592,410,52))
	else:
		panel(Rect2(x,164,w,435),INK,22)
		if page=="Missões":
			label(Vector2(90,278),"BÔNUS ÚNICOS",18)
			for i in c.TASKS.size():
				var done=c.tasks & (1<<i)
				label(Vector2(90,325+i*52),c.TASKS[i],19,MINT if done else WHITE)
				label(Vector2(410,325+i*52),"OK" if done else "+%d"%c.PAY[i],18,MINT)
			label(Vector2(x+30,219),"ENTREGAS    /    %d concluídas"%c.deliveries,25,MINT)
			label(Vector2(x+30,260),"Passe pelos aros e pare dentro do último.",20)
			for i in 3:
				action("job%d"%i,["Reta","Bairro","Circuito"][i]+"     /     %d s     +%d GL"%[c.LIMIT[i],c.REWARD[i]],Rect2(x+30,288+82*i,w-60,62),i==0)
			action("job3","Nova Vista    /    38 s    +300 GL",Rect2(x+30,530,w-60,51))
			action("job4","Encontro   •   +400 GL",Rect2(88,487,414,49),true)
			label(Vector2(90,562),"Dois aros de grau a 32° e pare no último.",18)
			label(Vector2(90,587),"Vitórias %d    /    Recorde %.2f s"%[c.events,c.best_run],18,MINT)
		else:
			label(Vector2(90,272),"ENDEREÇO    /    "+h.NAMES[h.index],19)
			for i in 3:
				var status="Selecionar" if h.owns(i) else "Comprar %d GL"%h.COST[i]
				if i==h.index: status="Ativa"
				action("home%d"%i,h.NAMES[i]+"   /   "+status,Rect2(88,302+i*72,414,55),i==h.index)
			var center=Vector2(x+w/2,360)
			for road in [-66,0,66]:
				draw_rect(Rect2(center+Vector2(road*1.25-6,-165),Vector2(12,330)),Color("50627c"))
				draw_rect(Rect2(center+Vector2(-165,road*1.25-6),Vector2(330,12)),Color("50627c"))
			for i in 3:
				var p=h.DOORS[i]
				var point=center+Vector2(p.x,p.z)*1.25
				draw_circle(point,10,Color(h.ACCENT[i]))
				label(point+Vector2(18,6),h.NAMES[i],17)
			action("Entrar","Entrar em casa",Rect2(x+32,532,w-64,48),true)
		action("Voltar","Voltar",Rect2(88,604,414,52))
	if alert_time>0: label(Vector2(94,575),alert,18,ORANGE)

func career_action(id):
	if id=="Loja":
		var shop=game.city.nearby_shop()
		if shop==1:
			if game.career.credits>=10 and game.career.boost<=0:
				game.career.credits-=10
				game.career.boost=90
				game.career.save()
				game.career.message("Aditivo   +9% por 90 s")
			else: game.career.message("Verifique saldo ou aditivo")
		elif shop>=0:
			game.first=false
			game.restart(false)
			game.showroom()
			previous="Grau Life"
			open(["Oficina","","Garagem","Missões"][shop])
	elif id.begins_with("job"):
		game.career.start(int(id.right(1)))
	elif id.begins_with("home"):
		if not game.homes.choose(int(id.right(1))): insufficient()
	elif id.begins_with("mod"):
		if not game.career.modify(int(id.right(1))): insufficient()
	elif id=="Entrar": game.homes.enter()
	elif id=="Porta":
		var i=game.homes.nearby()
		if i>=0 and game.homes.owns(i):
			game.homes.choose(i)
			game.homes.enter()
		elif i>=0:
			previous="Pausa"
			open("Casas")
	elif id=="Bancada":
		game.first=false
		game.restart(false)
		game.showroom()
		previous="Grau Life"
		open("Garagem")

func insufficient():
	alert="Saldo insuficiente"
	alert_time=2

func trip():
	var c=game.career
	var h=game.homes
	var x=size.x/2
	menu.erase("Porta")
	menu.erase("Loja")
	menu.erase("Encontro")
	menu.erase("Bancada")
	if game.school.active:
		var t=game.school
		panel(Rect2(20,22,255,126),INK)
		label(Vector2(36,54),"TREINO   /   0%d"%[t.lesson+1],18,MINT)
		label(Vector2(36,91),t.TITLES[t.lesson],21)
		label(Vector2(36,128),t.metrics(),22,ORANGE)
		panel(Rect2(x-280,146,560,54),INK)
		label(Vector2(x,181),t.hint(),20,MINT,true)
		return
	if h.inside:
		panel(Rect2(20,20,205,96),INK)
		label(Vector2(39,55),h.NAMES[h.index],21,MINT)
		label(Vector2(39,87),"F  •  Sair de moto",17)
		action("Bancada","Garagem [H]",Rect2(x-88,155,176,53),true)
		return
	map()
	if game.avenue.active: return
	panel(Rect2(22,263,189,35),INK)
	label(Vector2(116,287),"%d GL"%c.credits,18,MINT,true)
	if c.route>=0:
		panel(Rect2(x-196,205,392,50),INK)
		label(Vector2(x,238),c.hint(),22,MINT,true)
	elif c.duration>0:
		panel(Rect2(x-164,205,328,47),INK)
		label(Vector2(x,236),c.notice,21,MINT,true)
	elif game.bike.position.distance_to(Vector3(98,0,179))<8 and game.speed<.4 and game.riding():
		action("Encontro","Prova de grau   •   400 GL",Rect2(x-157,210,314,50),true)
	elif game.city.nearby_shop()>=0:
		var shop=game.city.nearby_shop()
		var title=game.city.SHOPS[shop] if shop!=1 else ("Aditivo • 10 GL" if c.boost<=0 else "Aditivo   %d s"%ceili(c.boost))
		action("Loja",title,Rect2(x-130,210,260,50),true)
	elif h.nearby()>=0:
		var i=h.nearby()
		action("Porta",("Entrar" if h.owns(i) else "Casas")+"   [H]",Rect2(x-104,210,208,50),true)

func replay_panel():
	var r=game.replay
	var f=r.clip[floori(r.time)]
	panel(Rect2(50,44,468,138),INK)
	label(Vector2(76,80),"REPLAY    /    %.2f s     •     Pico %.1f°"%[r.duration,r.peak],21,MINT)
	label(Vector2(76,116),"%d km/h     %.1f°     %s"%[f[1]*3.6,f[2],game.POSES[f[4]]],23)
	label(Vector2(76,153),"%.0f m    •    %.2f s no ponto    •    %d%%"%[r.meters,r.balanced_time,roundi(100*r.balanced_time/r.duration)],20,MINT)
	panel(Rect2(58,size.y-197,size.x-116,175),INK)
	var start=Vector2(100,size.y-137)
	var end=Vector2(size.x-100,start.y)
	var head=start.lerp(end,r.time/maxf(1,r.clip.size()-1))
	for i in 120:
		var sample=r.clip[roundi(i*(r.clip.size()-1)/119.0)]
		var mark=start.lerp(end,i/119.0)-Vector2(0,10)
		var color=MINT if sample[5] else (ORANGE if sample[2]>67 else Color("7589a8"))
		draw_line(mark,mark+Vector2.UP*sample[2]*.42,color,4)
	draw_line(start,end,Color("4a566a"),7)
	draw_line(start,head,MINT,7)
	draw_circle(head,12,WHITE)
	var names=["Pausar" if r.playing else "Reproduzir",str(r.rate)+"×",r.VIEWS[r.view],"Voltar"]
	var width=(size.x-236)/4
	for i in 4:
		action(["Rodar","Ritmo","Ângulo","Fechar"][i],names[i],Rect2(100+i*(width+12),size.y-100,width,56),i==0)

func school_panel():
	var t=game.school
	var w=size.x-640
	panel(Rect2(582,182,w,414),INK,20)
	if page=="Escola":
		label(Vector2(90,228),"PISTA FECHADA   /   200 m",20,MINT)
		for i in 4:
			var done=bool(t.cleared & (1<<i))
			action("Aula "+str(i),"0%d    %s%s"%[i+1,t.TITLES[i],"   ✓" if done else ""],Rect2(88,254+i*71,414,57),not done and (t.cleared & ((1<<i)-1))==((1<<i)-1))
			label(Vector2(612,233+i*83),"0%d    %s"%[i+1,t.TITLES[i]],20,MINT)
			label(Vector2(612,264+i*83),t.GOALS[i],19)
		label(Vector2(612,568),"Melhor equilíbrio contínuo    %.2f s"%t.max_time,20)
		action("Voltar","Voltar",Rect2(88,578,414,54))
	else:
		label(Vector2(90,224),t.TITLES[t.lesson],24,MINT)
		label(Vector2(90,283),t.verdict,31,WHITE if t.success else ORANGE)
		action("Repetir aula","Repetir aula   [R]",Rect2(88,323,414,52),true)
		if t.has_clip: action("Replay","Rever tentativa",Rect2(88,387,414,52))
		if t.success and t.lesson<3: action("Próxima aula","Próxima aula",Rect2(88,451,414,52))
		action("Escola","Todas as aulas",Rect2(88,515,414,52))
		action("Menu inicial","Menu inicial",Rect2(88,579,414,52))
		label(Vector2(612,238),"ANÁLISE DA TENTATIVA",23,MINT)
		var report=["Maior inclinação     %.1f°"%t.peak,"Equilíbrio contínuo     %.2f s"%t.longest,"Poses confirmadas     %d"%t.poses,"Avanço na pista     %.1f m"%t.progress_m]
		if t.has_clip: report.append("Pouso     "+("Suave" if t.impact<.45 else ("Moderado" if t.impact<.72 else "Forte")))
		for i in report.size(): label(Vector2(612,289+i*45),report[i],21)
		label(Vector2(612,554),t.TIPS[t.lesson],19,MINT)

func balance_panel():
	var b=game.balance
	panel(Rect2(585,272,530,287),INK,20)
	label(Vector2(612,315),"EQUILÍBRIO DO GRAU",23,MINT)
	for i in 3:
		action("assist_"+str(i),b.NAMES[i],Rect2(611+i*162,336,152,55),i==b.selected)
	label(Vector2(612,428),b.HELP[b.selected],20)
	label(Vector2(612,469),"Melhor sequência na faixa verde    %.2f s"%b.records[b.selected],19,MINT)
	var info="Vale a partir do próximo grau."
	if b.mode(game)!=b.selected: info="Treinos, provas e salas usam Rua."
	label(Vector2(612,506),info,18)
	label(Vector2(612,535),"Recordes no passeio livre, com pouso.",17)
	if b.last!="":
		panel(Rect2(585,573,530,91),INK)
		label(Vector2(612,609),b.last,20)
		label(Vector2(612,641),b.detail,19,MINT)
