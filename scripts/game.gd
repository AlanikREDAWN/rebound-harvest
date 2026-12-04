extends Node2D

@onready var simple_detective: Sprite2D = $SimpleDetective
@onready var camera_2d: Camera2D = $Camera2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var player_instance = preload("res://scenes/characters/player.tscn")
var _last_spawn_int := -1.0
var _last_brother_int := -1.0
var _last_sewer_int := -1.0


signal click_pressed
signal label_done

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click") and not event.is_echo():
		click_pressed.emit()

func _ready() -> void:
	
	simple_detective.visible = false # hide the detective dupe - used for cutscene 
	
	Global.brotherEntered.connect(_brotherEntered)
	
	# spawn player when the game scene is switched to
	var player = player_instance.instantiate()
	Player.instance = player
	get_tree().root.add_child.call_deferred(player)

	# go to the spawn cutscene right away - don't want the player trying to run away before seeing the story
	if Global.spawnText == false:
		Global.spawnText = true
		Global.cutscene = Global.Cutscenes.SPAWN
	
	LabelManager.label_finished.connect(_on_any_label_finished)

func _on_any_label_finished(label: RichTextLabel) -> void:
	print("FINISHED ", label.get_path(), " groups=", label.get_groups(),
	" spawn=", Global.spawnTextInt, " brother=", Global.brotherTextInt, " sewer=", Global.sewerTextInt)
	if label.is_in_group("spawnText"):
		var in_typing_stage := is_equal_approx(fmod(Global.spawnTextInt, 1.0), 0.0)
		var current := Player.instance.find_child("SpawnText%d" % int(Global.spawnTextInt), true, false)
		if in_typing_stage and current and current.is_ancestor_of(label):
			Global.spawnTextInt += 0.5
		
	elif label.is_in_group("brotherText"):
		var in_typing_stage := is_equal_approx(fmod(Global.brotherTextInt, 1.0), 0.0)
		var current := Player.instance.find_child("BrotherText%d" % int(Global.brotherTextInt), true, false)
		if in_typing_stage and current and current.is_ancestor_of(label):
			Global.brotherTextInt += 0.5
	elif label.is_in_group("sewerText"):
		var in_typing_stage := is_equal_approx(fmod(Global.sewerTextInt, 1.0), 0.0)
		var current := Player.instance.find_child("SewerText%d" % int(Global.sewerTextInt), true, false)
		if in_typing_stage and current and current.is_ancestor_of(label):
			Global.sewerTextInt += 0.5

func simulate_click(click_position: Vector2) -> void:
	var click_event := InputEventMouseButton.new()
	click_event.button_index = MOUSE_BUTTON_LEFT
	click_event.position = click_position
	
	click_event.pressed = true
	Input.parse_input_event(click_event)
	
	await get_tree().process_frame
	
	click_event.pressed = false
	Input.parse_input_event(click_event)

func _brotherEntered():
	_last_brother_int = -1.0
	Global.brotherText = true
	Global.cutscene = Global.Cutscenes.BROTHER

func hideUI():
	Player.instance.find_child("BulletUI").visible = false
	Player.instance.find_child("HealthTracker").visible = false

func showUI():
	Player.instance.find_child("BulletUI").visible = true
	Player.instance.find_child("HealthTracker").visible = true

func _process(delta: float) -> void:
	match Global.cutscene:
		Global.Cutscenes.SPAWN:
			if Global.spawnText == true:
				hideUI()
				get_tree().paused = true
				
				if Global.spawnTextInt != _last_spawn_int:
					_last_spawn_int = Global.spawnTextInt
				
					# create list of SpawnText scenes (since they're just numbered 1-5)
					var spawnTexts = [] 
					for i in range(6):
						spawnTexts.append("SpawnText" + str(i))
				
					spawnTexts.remove_at(0) # remove SpawnText0 since it doesn't actually exist
				
					# loop through list and hide em all 
					for i in spawnTexts.size():
						var spawnText = spawnTexts[i]
						Player.instance.find_child(spawnText).visible = false

					match Global.spawnTextInt:
						1.0:
							Player.instance.find_child("SpawnText1").visible = true
						1.5:
							Player.instance.find_child("SpawnText1").visible = true
							Player.instance.find_child("SpawnText1").find_child("FullText").visible = true
							Player.instance.find_child("SpawnText1").find_child("Text").visible = false
						2.0:
							Player.instance.find_child("SpawnText1").visible = false
							Player.instance.find_child("SpawnText2").visible = true
						2.5:
							Player.instance.find_child("SpawnText2").visible = true
							Player.instance.find_child("SpawnText2").find_child("FullText").visible = true
							Player.instance.find_child("SpawnText2").find_child("Text").visible = false
						3.0:
							Player.instance.find_child("SpawnText2").visible = false
							Player.instance.find_child("SpawnText3").visible = true
						3.5:
							Player.instance.find_child("SpawnText3").visible = true
							Player.instance.find_child("SpawnText3").find_child("FullText").visible = true
							Player.instance.find_child("SpawnText3").find_child("Text").visible = false
						4.0:
							Player.instance.find_child("SpawnText3").visible = false
							Player.instance.find_child("SpawnText4").visible = true
						4.5:
							Player.instance.find_child("SpawnText4").visible = true
							Player.instance.find_child("SpawnText4").find_child("FullText").visible = true
							Player.instance.find_child("SpawnText4").find_child("Text").visible = false
						5.0:
							Player.instance.find_child("SpawnText4").visible = false
							Player.instance.find_child("SpawnText5").visible = true
						5.5:
							Player.instance.find_child("SpawnText5").visible = true
							Player.instance.find_child("SpawnText5").find_child("FullText").visible = true
							Player.instance.find_child("SpawnText5").find_child("Text").visible = false
						var n when n > 5.5:
							Global.spawnText = false
							print("hello")
			elif Global.spawnText == false:
				# create list of SpawnText scenes (since they're just numbered 1-5)
				var spawnTexts = [] 
				for i in range(6):
					spawnTexts.append("SpawnText" + str(i))
				
				spawnTexts.remove_at(0) # remove SpawnText0 since it doesn't actually exist
				
				# loop through list and hide em all 
				for i in spawnTexts.size():
					var spawnText = spawnTexts[i]
					Player.instance.find_child(spawnText).visible = false
				
				if Global.spawnTextCompleted == false:
					showUI()
					get_tree().paused = false
					Global.spawnTextCompleted = true
		Global.Cutscenes.BROTHER:
			if Global.brotherText == true:
				hideUI()
				get_tree().paused = true
				
				if Global.brotherTextInt != _last_brother_int:
					_last_brother_int = Global.brotherTextInt
					
					# create list of BrotherText scenes (since they're just numbered 1-21)
					var brotherTexts = []
					for i in range(22):
						brotherTexts.append("BrotherText" + str(i))
						
					brotherTexts.remove_at(0) # remove BrotherText0 since it doesn't actually exist
					
					# loop through list and hide em all
					for i in brotherTexts.size():
						var brotherText = brotherTexts[i]
						Player.instance.find_child(brotherText).visible = false
						
					
					match Global.brotherTextInt:
						1.0:
							Player.instance.find_child("BrotherText1").visible = true
						1.5:
							Player.instance.find_child("BrotherText1").visible = true
							Player.instance.find_child("BrotherText1").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText1").find_child("Text").visible = false
						2.0:
							Player.instance.find_child("BrotherText1").visible = false
							Player.instance.find_child("BrotherText2").visible = true
						2.5:
							Player.instance.find_child("BrotherText2").visible = true
							Player.instance.find_child("BrotherText2").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText2").find_child("Text").visible = false
						3.0:
							Player.instance.find_child("BrotherText2").visible = false
							Player.instance.find_child("BrotherText3").visible = true
						3.5:
							Player.instance.find_child("BrotherText3").visible = true
							Player.instance.find_child("BrotherText3").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText3").find_child("Text").visible = false
						4.0:
							Player.instance.find_child("BrotherText3").visible = false
							Player.instance.find_child("BrotherText4").visible = true
						4.5:
							Player.instance.find_child("BrotherText4").visible = true
							Player.instance.find_child("BrotherText4").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText4").find_child("Text").visible = false
						5.0:
							Player.instance.find_child("BrotherText4").visible = false
							Player.instance.find_child("BrotherText5").visible = true
						5.5:
							Player.instance.find_child("BrotherText5").visible = true
							Player.instance.find_child("BrotherText5").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText5").find_child("Text").visible = false
						6.0:
							Player.instance.find_child("BrotherText5").visible = false
							Player.instance.find_child("BrotherText6").visible = true
						6.5:
							Player.instance.find_child("BrotherText6").visible = true
							Player.instance.find_child("BrotherText6").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText6").find_child("Text").visible = false
						7.0:
							Player.instance.find_child("BrotherText6").visible = false
							Player.instance.find_child("BrotherText7").visible = true
						7.5:
							Player.instance.find_child("BrotherText7").visible = true
							Player.instance.find_child("BrotherText7").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText7").find_child("Text").visible = false
						8.0:
							Player.instance.find_child("BrotherText7").visible = false
							Player.instance.find_child("BrotherText8").visible = true
						8.5:
							Player.instance.find_child("BrotherText8").visible = true
							Player.instance.find_child("BrotherText8").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText8").find_child("Text").visible = false
						9.0:
							Player.instance.find_child("BrotherText8").visible = false
							Player.instance.find_child("BrotherText9").visible = true
						9.5:
							Player.instance.find_child("BrotherText9").visible = true
							Player.instance.find_child("BrotherText9").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText9").find_child("Text").visible = false
						10.0:
							Player.instance.find_child("BrotherText9").visible = false
							Player.instance.find_child("BrotherText10").visible = true
						10.5:
							Player.instance.find_child("BrotherText10").visible = true
							Player.instance.find_child("BrotherText10").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText10").find_child("Text").visible = false
						11.0:
							Player.instance.find_child("BrotherText10").visible = false
							Player.instance.find_child("BrotherText11").visible = true
						11.5:
							Player.instance.find_child("BrotherText11").visible = true
							Player.instance.find_child("BrotherText11").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText11").find_child("Text").visible = false
						12:
							Player.instance.find_child("BrotherText11").visible = false
							Player.instance.find_child("BrotherText12").visible = true
						12.5:
							Player.instance.find_child("BrotherText12").visible = true
							Player.instance.find_child("BrotherText12").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText12").find_child("Text").visible = false
						13.0:
							Player.instance.find_child("BrotherText12").visible = false
							Player.instance.find_child("BrotherText13").visible = true
						13.5:
							Player.instance.find_child("BrotherText13").visible = true
							Global.brotherTextInt += 0.5
						14.0:
							Player.instance.find_child("BrotherText13").visible = false
							Player.instance.find_child("BrotherText14").visible = true
						14.5:
							Player.instance.find_child("BrotherText14").visible = true
							Player.instance.find_child("BrotherText14").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText14").find_child("Text").visible = false
						15.0:
							Player.instance.find_child("BrotherText14").visible = false
							Player.instance.find_child("BrotherText15").visible = true
						15.5:
							Player.instance.find_child("BrotherText15").visible = true
							Player.instance.find_child("BrotherText15").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText15").find_child("Text").visible = false
						16.0:
							Player.instance.find_child("BrotherText15").visible = false
							Player.instance.find_child("BrotherText16").visible = true
						16.5:
							Player.instance.find_child("BrotherText16").visible = true
							Global.brotherTextInt += 0.5
						17.0:
							Player.instance.find_child("BrotherText16").visible = false
							Player.instance.find_child("BrotherText17").visible = true
						17.5:
							Player.instance.find_child("BrotherText17").visible = true
							Global.brotherTextInt += 0.5
						18.0:
							Player.instance.find_child("BrotherText17").visible = false
							Player.instance.find_child("BrotherText18").visible = true
						18.5:
							Player.instance.find_child("BrotherText18").visible = true
							Global.brotherTextInt += 0.5
						19.0:
							Player.instance.find_child("BrotherText18").visible = false
							Player.instance.find_child("BrotherText19").visible = true
						19.5:
							Player.instance.find_child("BrotherText19").visible = true
							Player.instance.find_child("BrotherText19").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText19").find_child("Text").visible = false
						20.0:
							Player.instance.find_child("BrotherText19").visible = false
							Player.instance.find_child("BrotherText20").visible = true
						20.5:
							Player.instance.find_child("BrotherText20").visible = true
							Player.instance.find_child("BrotherText20").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText20").find_child("Text").visible = false
						21.0:
							Player.instance.find_child("BrotherText20").visible = false
							Player.instance.find_child("BrotherText21").visible = true
						21.5:
							Player.instance.find_child("BrotherText21").visible = true
							Player.instance.find_child("BrotherText21").find_child("FullText").visible = true
							Player.instance.find_child("BrotherText21").find_child("Text").visible = false
						var n when n > 21.5:
							Global.brotherText = false
							Global.disableBrother.emit()
			elif Global.brotherText == false:
				showUI()
					
				var brotherTexts = []
				for i in range(22):
					brotherTexts.append("BrotherText" + str(i))
				
				brotherTexts.remove_at(0)
					
				for i in brotherTexts.size():
					var brotherText = brotherTexts[i]
					Player.instance.find_child(brotherText).visible = false
				
				if Global.talkedToBrother == false:
					get_tree().paused = false
					Global.talkedToBrother = true
		Global.Cutscenes.ROCK:
			if Global.rockText == true:
				hideUI()
				get_tree().paused = true
				Player.instance.position = Vector2(5868.0, 1249.0)
				Player.instance.visible = false
				
				simple_detective.visible = true
				camera_2d.visible = true
				camera_2d.enabled = true
				camera_2d.make_current()
				animation_player.play("player fall")
				await animation_player.animation_finished
				
				simple_detective.visible = false
				camera_2d.visible = false
				camera_2d.enabled = false
				Player.instance.position = Vector2(5903.0, 1942.0)
				Player.instance.visible = true
				Player.instance.find_child("Camera2D").make_current()
				Global.rockText = false
				showUI()
				get_tree().paused = false
		Global.Cutscenes.SEWER:
			if Global.sewerText == true:
				hideUI()
				get_tree().paused = true
				
				if Global.sewerTextInt != _last_sewer_int:
					_last_sewer_int = Global.sewerTextInt
					
					var sewerTexts = []
					for i in range(7):
						sewerTexts.append("SewerText" + str(i))
					
					sewerTexts.remove_at(0)
					
					for i in sewerTexts.size():
						var sewerText = sewerTexts[i]
						Player.instance.find_child(sewerText).visible = false
					
					
					match Global.sewerTextInt:
						1.0:
							for i in sewerTexts.size():
								var sewerText = sewerTexts[i]
								Player.instance.find_child(sewerText).visible = false
								
							Player.instance.find_child("SewerText1").visible = true
						1.5:
							Player.instance.find_child("SewerText1").visible = true
							Player.instance.find_child("SewerText1").find_child("FullText").visible = true
							Player.instance.find_child("SewerText1").find_child("Text").visible = false
						2.0:
							for i in sewerTexts.size():
								var sewerText = sewerTexts[i]
								Player.instance.find_child(sewerText).visible = false
								
							Player.instance.find_child("SewerText2").visible = true
						2.5:
							Player.instance.find_child("SewerText2").visible = true
							Player.instance.find_child("SewerText2").find_child("FullText").visible = true
							Player.instance.find_child("SewerText2").find_child("Text").visible = false
						3.0:
							for i in sewerTexts.size():
								var sewerText = sewerTexts[i]
								Player.instance.find_child(sewerText).visible = false
								
							Player.instance.find_child("SewerText3").visible = true
						3.5:
							Player.instance.find_child("SewerText3").visible = true
							Player.instance.find_child("SewerText3").find_child("FullText").visible = true
							Player.instance.find_child("SewerText3").find_child("Text").visible = false
						4.0:
							for i in sewerTexts.size():
								var sewerText = sewerTexts[i]
								Player.instance.find_child(sewerText).visible = false
								
							Player.instance.find_child("SewerText4").visible = true
						4.5:
							Player.instance.find_child("SewerText4").visible = true
							Global.sewerTextInt += 0.5
						5.0:
							for i in sewerTexts.size():
								var sewerText = sewerTexts[i]
								Player.instance.find_child(sewerText).visible = false
								
							Player.instance.find_child("SewerText5").visible = true
							var sewer_text = Player.instance.find_child("SewerText5")
							
							if Global.sewerAnimPlay == false:
								sewer_text.get_node("AnimatedSprite2D").play("default")
								Global.sewerAnimPlay = true
						5.5:
							Player.instance.find_child("SewerText5").visible = true
							Player.instance.find_child("SewerText5").find_child("FullText").visible = true
							Player.instance.find_child("SewerText5").find_child("Text").visible = false
						6.0:
							for i in sewerTexts.size():
								var sewerText = sewerTexts[i]
								Player.instance.find_child(sewerText).visible = false
								
							Player.instance.find_child("SewerText6").visible = true
						6.5:
							Player.instance.find_child("SewerText6").visible = true
							Player.instance.find_child("SewerText6").find_child("FullText").visible = true
							Player.instance.find_child("SewerText6").find_child("Text").visible = false
						var n when n > 6.5:
							Global.sewerText = false
		
			elif Global.sewerText == false:
				showUI()
				
				if Global.sewerTextCompleted == false:
					get_tree().paused = false
					Global.sewerTextCompleted = true
	if Input.is_action_just_pressed("click"):
		print("CLICK sewer=", Global.sewerTextInt)
		if Global.spawnText == true && Global.spawnTextInt <= 5.5:
			Global.spawnTextInt += 0.5
		if Global.brotherText == true && Global.brotherTextInt <= 21.5:
			Global.brotherTextInt += 0.5
		if Global.sewerText == true && Global.sewerTextInt <= 6.5:
			Global.sewerTextInt += 0.5
		#await label_done
		#Global.spawnTextInt += 0.5



		


func _on_rock_sewer_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		Global.cutscene = Global.Cutscenes.ROCK
		Global.rockText = true
		var player_health = Player.instance.find_children("*", "Health")[0]
		player_health.set_health(3)


func _on_sewer_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		_last_sewer_int = -1.0
		if Global.sewerTextCompleted == false:
			Global.cutscene = Global.Cutscenes.SEWER
			Global.sewerText = true


func _on_end_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		Player.instance.queue_free()
		get_tree().change_scene_to_file("res://scenes/UI/Grannify.tscn")
