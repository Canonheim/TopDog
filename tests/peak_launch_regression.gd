extends Node
var main: Node
func _ready() -> void:
 main=load("res://game/main.tscn").instantiate()
 add_child(main)
 get_tree().create_timer(100.0).timeout.connect(func():
  push_error("PEAK_LAUNCH_TIMEOUT")
  main.quit_game())
 await get_tree().process_frame
 print("PEAK_LAUNCH_BEGIN menu wipe path")
 await main.start_peak_wiped()
 if main.game.peak==null or main.game.peak.player==null or main._wiping:
  push_error("PEAK_LAUNCH_FAILED")
 else:
  print("PEAK_LAUNCH_READY")
 await get_tree().create_timer(3.0).timeout
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png(OS.get_environment("TEMP")+"/topdog-peak-launch.png")
 print("PEAK_LAUNCH_CAPTURED")
 main.quit_game()
