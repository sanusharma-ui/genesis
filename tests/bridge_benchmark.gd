extends SceneTree
## Graphical smoke benchmark. Run without --fixed-fps.
func _initialize():
	run.call_deferred()

func sample(title: String):
	for i in 20:
		await process_frame
	var start := Time.get_ticks_usec()
	var frames := 0
	while frames<360 and Time.get_ticks_usec()-start<8000000:
		await process_frame
		frames += 1
	var seconds := (Time.get_ticks_usec()-start)/1000000.0
	print("%s  %.1f fps   %.2f ms/frame   %d frames   %d draw calls" % [
		title,frames/seconds,1000*seconds/frames,frames,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])

func run():
	if DisplayServer.get_name()=="headless":
		printerr("Requires graphical rendering.")
		quit(1)
		return
	var room = load("res://rooms/room_01_crew_quarters.tscn").instantiate()
	root.add_child(room)
	var bridge = room.get_node("CommandCenter")
	room.player.global_transform = bridge.get_node("EntryMarker").global_transform
	room.player.waking = 0
	room.gloves.wake = 0
	room.bus.command.online = true
	room.bus.command.scanned = true
	room.bus.command.allocated = [15,12,10]
	bridge.sync(room.bus.command)
	print("Viewport ",root.size)
	await create_timer(1.5).timeout
	var low_first := "--low-first" in OS.get_cmdline_user_args()
	if low_first:
		room.command.toggle_graphics()
	await sample("Low" if low_first else "Bridge")
	room.bus.command.camera = 3
	room.command.station = "security"
	room.display.show("bridge")
	room.command.refresh()
	await sample("Low + CCTV" if low_first else "Live CCTV")
	room.command.toggle_graphics()
	await sample("Live CCTV" if low_first else "Low + CCTV")
	room.command.close()
	await sample("Bridge" if low_first else "Low")
	room.queue_free()
	await create_timer(.3).timeout
	quit()
