extends RefCounted

const NAMES=["Escola","Rua","Pro"]
const HELP=["Correção forte e pouso amortecido","Controle original da Beta 13.1","Menos assistência acima de 30°"]
var selected=1
var active=1
var records=[0.0,0.0,0.0]
var chain=0.0
var longest=0.0
var peak=0.0
var last=""
var detail=""
var result_time=0.0

func load_profile(cfg):
	selected=clampi(cfg.get_value("balance","mode",1),0,2)
	for i in 3: records[i]=cfg.get_value("balance",NAMES[i],0.0)

func choose(cfg,i):
	selected=i
	cfg.set_value("balance","mode",i)

func mode(g):
	if g.school.active or g.avenue.active or g.group.room!="": return 1
	return selected

func sample(g,dt):
	peak=maxf(peak,g.pitch)
	chain=chain+dt if g.balanced() else 0.0
	longest=maxf(longest,chain)

func finish(g,landed):
	result_time=0
	if landed and not g.school.active and not g.avenue.active and g.group.room=="":
		var record=longest>records[active] and longest>=.5
		if record:
			records[active]=longest
			g.settings.set_value("balance",NAMES[active],longest)
		var grade="Suave" if g.ride.impact<.50 else ("Firme" if g.ride.impact<.72 else "Forte")
		last="%s   •   %d m   •   %d°   •   %d pts"%[NAMES[active],roundi(g.distance),roundi(peak),int(g.points)]
		detail="Pouso %s   /   %.2f s no ponto"%[grade.to_lower(),longest]
		result_time=2.5
		if record: detail+="   ★"
	chain=0
	longest=0
	peak=0

func hint(g):
	if g.pitch>66 or g.pitch+g.omega*.18>72: return "Baixe a frente!"
	if not g.lifting: return ""
	if g.balanced(): return "No ponto   %.2f s"%chain
	if g.pitch>59: return "Alivie  •  E / Baixa"
	if g.pitch>=30 and g.omega<6: return "Puxe  •  Q / Puxa"
	return ""
