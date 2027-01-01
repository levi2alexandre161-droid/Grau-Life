extends SceneTree
var pedidos := 0
func _initialize(): call_deferred('run')
func contar(_truck: Node3D) -> void: pedidos += 1
func run():
 var scene=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(scene)
 await process_frame
 scene.set_process(false)
 var zona=scene.get_node('PostoCombustivel/ZonaAbastecimento')
 zona.set_process(false)
 zona.reabastecimento_solicitado.connect(contar)
 scene.fuel=50.0
 root.get_node('GameManager').definir_combustivel(50.0)
 zona._process(1.0)
 assert(scene.fuel==50.0 and pedidos==0 and zona.estado_atual=='')
 scene.truck.global_position=zona.global_position
 scene.speed=3.0
 zona._process(1.0)
 assert(scene.fuel==50.0 and pedidos==0 and zona.estado_atual.contains('PARE'))
 scene.speed=0.0
 zona._process(0.4)
 assert(scene.fuel==50.0 and pedidos==0)
 zona._process(0.4)
 assert(scene.fuel>50.0 and pedidos==1 and zona.estado_atual.contains('ABASTECENDO'))
 assert(is_equal_approx(scene.fuel,root.get_node('GameManager').combustivel))
 var antes=scene.fuel
 scene.set_pause(true)
 zona._process(1.0)
 assert(scene.fuel==antes)
 scene.set_pause(false)
 zona._process(10.0)
 assert(scene.fuel==100.0 and pedidos==1 and zona.estado_atual.contains('CHEIO'))
 assert(scene.posto_texto.contains('CHEIO'))
 scene.truck.global_position=Vector3(100,0,100)
 zona._process(.1)
 assert(zona.estado_atual=='' and scene.posto_texto=='')
 zona.gerenciador=null
 scene.truck.global_position=zona.global_position
 zona._process(1.0)
 assert(pedidos==2 and zona.estado_atual.contains('SOLICITADO'))
 assert(scene.destino.position.z==-540)
 print('PASS posto: aproximação, parada, abastecimento, pausa e saída')
 scene.queue_free()
 await process_frame
 quit()
