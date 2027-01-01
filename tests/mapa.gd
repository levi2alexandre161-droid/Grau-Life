extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	for angle in [0.0, PI/2]:
		var scene=load("res://estrada/rodovia.tscn").instantiate()
		var shift=Vector3(0,0,0) if angle==0 else Vector3(60,0,40)
		var edit=Transform3D(Basis(Vector3.UP,angle),shift)
		scene.transform=edit
		root.add_child(scene)
		await physics_frame
		assert(scene.on_road() and scene.wheels.size()==6)
		scene.get_node("Estradas").position.x+=100
		scene.get_node("Estradas").position.z+=100
		assert(not scene.on_road())
		scene.get_node("Estradas").position=Vector3.ZERO
		scene.fingers["GÁS"]=true
		for i in 3000:
			var stopping_distance=scene.speed*scene.speed/(2.0*(9.5+scene.speed*.23))+1.5
			if scene.truck.global_position.distance_to(scene.destino.global_position)<=stopping_distance:
				scene.fingers.erase("GÁS")
				scene.fingers["FREIO"]=true
			await physics_frame
			if scene.delivered: break
		await process_frame
		assert(scene.delivered and scene.speed<0.1)
		scene.reset()
		assert(scene.truck.transform.is_equal_approx(Transform3D(Basis.IDENTITY,Vector3(3,0,0))))
		print("PASS entrega e reinício ",angle)
		scene.queue_free()
		await process_frame
	quit()
