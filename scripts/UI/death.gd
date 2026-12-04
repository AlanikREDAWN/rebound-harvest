extends Control



func _on_main_menu_pressed() -> void:
	Global.cutscene = Global.Cutscenes.SPAWN
	Global.sewerTextInt = 1.0
	Global.sewerText = false
	Global.sewerTextCompleted = false
	Global.sewerAnimPlay = false
	Global.rockTextInt = 1.0
	Global.rockText = false
	Global.rockTextCompleted = false
	Global.spawnTextInt = 1.0
	Global.spawnText = true
	Global.spawnTextCompleted = false
	Global.talkedToBrother = false
	Global.brotherTextInt = 1.0
	Global.brotherText = false
	Global.in_sewer = false
	Global.death = false
	get_tree().change_scene_to_file("res://scenes/UI/storyIntro.tscn")
	#get_tree().quit()
