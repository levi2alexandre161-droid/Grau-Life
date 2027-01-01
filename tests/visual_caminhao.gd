extends SceneTree
func _initialize(): call_deferred('run')
func run():
 var s=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(s)
 await process_frame
 s.set_process(false)
 var a=s.animacao_visual
 assert(is_instance_valid(a.cabine) and a.eixos.size()==2 and a.rodas.size()==8)
 assert(a.cabine==s.visual_cavalo and s.cab_eye.get_parent()==a.cabine)
 var raiz=s.truck.transform
 var engate=s.carreta.global_transform
 for i in 60: a.atualizar(1.0/60,14.0,28.0,0.8,2.0,false,true)
 assert(a.roll<0 and a.pitch>0)
 assert(a.eixos[0].rotation.y>0 and a.eixos[1].rotation.y>0)
 assert(absf(a.rodas[0].rotation.x)>0.01 and absf(a.rodas[4].rotation.x)>0.01)
 assert(s.truck.transform.is_equal_approx(raiz) and s.carreta.global_transform.is_equal_approx(engate))
 for i in 60: a.atualizar(1.0/60,10.0,28.0,0,-6.0,true,true)
 assert(a.pitch<0)
 a.reiniciar()
 a.atualizar(0.02,0,28,0,0,false,true)
 assert(absf(a.cabine.position.y)>0.0001)
 var antes=a.cabine.transform
 var giro=a.giro
 s.set_pause(true)
 s._process(.1)
 assert(a.cabine.transform.is_equal_approx(antes) and a.giro==giro)
 s.set_pause(false)
 s.action('CÂMERA')
 s.follow(0.016)
 assert(s.camera.global_position.distance_to(s.cab_eye.global_position)<0.001)
 assert(s.camera.global_basis.is_equal_approx(s.cab_eye.global_basis))
 s.reset()
 assert(a.roll==0 and a.pitch==0 and a.giro==0 and a.cabine.position.is_equal_approx(a.posicao_original))
 s.fingers['GÁS']=true
 s.fingers['DIR']=true
 for i in 120: s._process(1.0/60)
 assert(s.speed>0.0 and a.pitch>0.0 and a.roll<0.0 and a.giro!=0.0)
 s.fingers.clear()
 s.fingers['FREIO']=true
 for i in 30: s._process(1.0/60)
 assert(a.pitch<0.0)
 s.reset()
 print('PASS visual: inclinação, vibração, rodas, direção, câmera e pausa')
 s.queue_free()
 await process_frame
 quit()
