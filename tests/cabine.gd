extends SceneTree
func _initialize(): call_deferred('run')
func run():
 var s=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(s)
 await process_frame
 s.set_process(false)
 var interior=s.interior_cabine
 assert(interior.get_parent()==s.visual_cavalo and not interior.visible)
 assert(interior.get_node_or_null('PainelFrontal') and interior.get_node_or_null('Mostrador'))
 assert(interior.get_node_or_null('ColunaEsquerda') and interior.get_node_or_null('ColunaDireita'))
 assert(interior.get_node_or_null('BarraSuperior') and interior.get_node_or_null('EncostoMotorista') and interior.get_node_or_null('EncostoPassageiro'))
 s.action('CÂMERA')
 s.follow(.016)
 assert(interior.visible and s.cockpit_view)
 var volante=interior.get_node('SuporteVolante/PivoVolante')
 assert(not s.camera.is_position_behind(volante.global_position))
 var tela=s.camera.unproject_position(volante.global_position)
 var tela_tamanho=s.get_viewport().get_visible_rect().size
 assert(tela.x>=0 and tela.y>=0 and tela.x<=tela_tamanho.x and tela.y<=tela_tamanho.y)
 s.fingers['DIR']=true
 for i in 30: s._process(1.0/60)
 assert(interior.angulo_atual<0 and absf(interior.angulo_atual)<=deg_to_rad(interior.angulo_max_volante_graus))
 var antes=interior.angulo_atual
 s.action('PAUSA')
 s._process(.1)
 assert(interior.angulo_atual==antes)
 s.action('PAUSA')
 s.action('LUZ')
 s.action('PISCA')
 assert(s.lights_on and s.blinkers)
 s.reset()
 assert(interior.visible and interior.angulo_atual==0 and s.lights_on and s.blinkers)
 s.action('CÂMERA')
 assert(not interior.visible and not s.cockpit_view)
 print('PASS cabine, volante, visibilidade, câmera, pausa e reinício')
 s.queue_free()
 await process_frame
 quit()
