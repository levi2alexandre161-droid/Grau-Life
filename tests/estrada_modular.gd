extends SceneTree
const Helper = preload('res://scripts/road_segment_helper.gd')
func _initialize(): call_deferred('run')
func run():
 var scene=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(scene)
 await physics_frame
 scene.set_process(false)
 var ext=scene.get_node('Estradas/Extensao')
 assert(ext.get_child_count()==7 and scene.roads.size()==27)
 var prev=scene.get_node('Estradas/Trecho19').to_global(Vector3(0,0,-20))
 for piece in ext.get_children():
  var start=piece.to_global(Vector3(0,0,20))
  assert(prev.distance_to(start)<0.85)
  for x in [-6.0,0.0,6.0]:
   var v=piece.to_global(Vector3(x,0,19.9))
   var query=PhysicsRayQueryParameters3D.create(v+Vector3.UP*2,v-Vector3.UP*2,8)
   assert(not scene.get_world_3d().direct_space_state.intersect_ray(query).is_empty())
  for t in [0.0, 0.25, 0.5, 0.75, 1.0]:
   var v=piece.to_global(Vector3(0,0,lerpf(19.9,-19.9,t)))
   var surf=Helper.superficie(v,scene.roads)
   assert(not surf.is_empty() and abs(surf.altura-v.y)<0.15)
   var query=PhysicsRayQueryParameters3D.create(v+Vector3.UP*2,v-Vector3.UP*2,8)
   assert(not scene.get_world_3d().direct_space_state.intersect_ray(query).is_empty())
  prev=piece.to_global(Vector3(0,0,-20))
 var steep=ext.get_node('Segmento03')
 var mid=steep.to_global(Vector3(0,0,-5))
 scene.truck.global_position=mid-Vector3.UP*.2
 scene.speed=1.0
 scene._process(1.0/60.0)
 assert(abs(scene.truck.global_position.y-mid.y)<.3)
 assert(scene.destino.position.z == -540)
 var minimap=scene.get_node('MapaHUD/Minimapa')
 assert(minimap.limite_z_min <= prev.z and minimap.limite_x_max >= prev.x)
 print('PASS segmentos, junções, colisão, altura e destino')
 scene.queue_free()
 await process_frame
 quit()
