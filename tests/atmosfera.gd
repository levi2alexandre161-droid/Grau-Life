extends SceneTree
func _initialize(): call_deferred('run')
func run():
 var s=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(s)
 await process_frame
 s.set_process(false)
 var a=s.get_node('Atmosfera')
 assert(a.configuracao.fog_enabled and a.sol.shadow_enabled)
 assert(a.nome_modo()=='TARDE')
 a.modo=0
 a.aplicar_atmosfera()
 var env=a.configuracao
 s.action('CÉU')
 assert(a.nome_modo()=='DIA' and is_equal_approx(a.luminosidade,1.0) and env.background_color.is_equal_approx(a.cor_ceu_dia))
 s.action('CÉU')
 assert(a.nome_modo()=='TARDE' and env.background_color.is_equal_approx(a.cor_ceu_fim_de_tarde))
 s.action('CÉU')
 assert(a.nome_modo()=='NOITE' and env.background_color.is_equal_approx(a.cor_ceu_noite))
 s.action('PISCA')
 s._process(.1)
 assert(s.blinkers and s.headlight_nodes[0].light_energy>0)
 s.action('CÉU')
 assert(a.nome_modo()=='AUTO')
 s.set_pause(true)
 var tempo=a.relogio
 a._process(2.0)
 assert(a.relogio==tempo)
 s.set_pause(false)
 a._process(2.0)
 assert(a.relogio!=tempo)
 print('PASS modos, luz, farol, pisca e pausa')
 s.queue_free()
 await process_frame
 quit()
