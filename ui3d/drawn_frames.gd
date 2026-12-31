extends RefCounted
## Waits for frames really drawn, for the effects' warm-ups. A minimised window draws nothing, and waiting for its frame
## (RenderingServer.frame_post_draw) never ended: each frame is given ten process frames at most, then taken as gone.


static func wait(count := 1) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for i in count:
		var drawn := Engine.get_frames_drawn()
		for k in 10:
			await tree.process_frame
			if DisplayServer.get_name() == "headless" or Engine.get_frames_drawn() != drawn:
				break
