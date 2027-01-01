extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	for angle in [0.0, PI/2]:
		var scene=load("res://estrada/rodovia.tscn").instantiate()
		var shift=Vector3(0,0,0) if angle==0 else Vector3(60,0,40)
		var edit=Transform3D(Basis(Vector3.UP,angle),shift)
		for item in [scene.get_node("Caminhao"),scene.get_node("Entrega"),scene.get_node("Estradas")]:
			item.transform=edit*item.transform
		root.add_child(scene)
		await physics_frame
		assert(scene.on_road() and scene.wheels.size()==6)
		scene.get_node("Estradas").position.x+=100
		scene.get_node("Estradas").position.z+=100
		assert(not scene.on_road())
		scene.get_node("Estradas").position=shift
		scene.fingers[0]="GÁS"
		for i in 900:
			if scene.truck.position.distance_to(scene.destino.position)<=scene.speed*scene.speed/14+1:
				scene.fingers[0]="FREIO"
			await physics_frame
			if scene.delivered: break
		assert(scene.delivered and scene.speed==0)
		scene.reset()
		assert(scene.truck.transform.is_equal_approx(edit*Transform3D(Basis.IDENTITY,Vector3(3,0,0))))
		print("PASS entrega e reinício ",angle)
		scene.queue_free()
		await process_frame
	quit()
