extends SceneTree
func _initialize(): call_deferred('run')
func run():
 var s=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(s)
 await process_frame
 s.set_process(false)
 var c=s.carreta
 var truck=s.truck
 assert(c.get_parent()==truck.get_parent())
 assert(s.wheels.size()==4 and s.rodas_carreta.size()==4)
 assert(c.to_global(c.pino_rei_pos).distance_to(truck.to_global(c.engate_pos))<0.001)
 s.action('CÂMERA')
 assert(s.cockpit_view)
 s.action('LUZ')
 s.action('PISCA')
 assert(s.lights_on and s.blinkers)
 s.action('CÂMERA')
 assert(not s.cockpit_view)
 truck.rotation.y=0.35
 c.atualizar(1.0/60.0,0.0)
 assert(absf(c.angulo)<0.001)
 assert(c.to_global(c.pino_rei_pos).distance_to(truck.to_global(c.engate_pos))<0.001)
 truck.position -= truck.basis.z * 0.5
 c.atualizar(1.0/60.0,5.0)
 var avanço=c.angulo
 assert(avanço>0.0 and avanço<0.35)
 s.reset()
 truck.rotation.y=0.35
 c.atualizar(1.0/60.0,0.0)
 truck.position += truck.basis.z * 0.5
 c.atualizar(1.0/60.0,-5.0)
 assert(c.angulo<0.0)
 for i in 100:
  truck.position += truck.basis.z * 0.2
  c.atualizar(1.0/60.0,-4.0)
 assert(absf(wrapf(c.angulo-truck.rotation.y,-PI,PI))<=deg_to_rad(c.angulo_max_graus)+0.0001)
 assert(c.to_global(c.pino_rei_pos).distance_to(truck.to_global(c.engate_pos))<0.001)
 s.set_pause(true)
 var antes=c.global_transform
 s._process(0.2)
 assert(c.global_transform.is_equal_approx(antes))
 s.set_pause(false)
 s.reset()
 assert(absf(wrapf(c.angulo-truck.rotation.y,-PI,PI))<0.001)
 assert(c.to_global(c.pino_rei_pos).distance_to(truck.to_global(c.engate_pos))<0.001)
 s.recuperar_em(Transform3D(Basis(Vector3.UP,0.8),Vector3(3,0,-130)))
 assert(absf(wrapf(c.angulo-truck.rotation.y,-PI,PI))<0.001)
 print('PASS articulação: avanço, ré, limite, parada, pausa e recuperação')
 s.queue_free()
 await process_frame
 quit()
