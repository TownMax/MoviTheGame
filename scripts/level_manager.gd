extends Node

const LEVELS := [
	"res://scenes/levels/level_01.tscn",
	"res://scenes/levels/level_02.tscn",
	"res://scenes/levels/level_03.tscn",
	"res://scenes/levels/level_04.tscn",
	"res://scenes/levels/level_05.tscn",
	"res://scenes/levels/level_06.tscn",
	"res://scenes/levels/level_07.tscn",
	"res://scenes/levels/level_08.tscn",
	"res://scenes/levels/level_09.tscn",
	"res://scenes/levels/level_10.tscn",
	"res://scenes/levels/level_11.tscn",
	"res://scenes/levels/level_12.tscn",
	"res://scenes/levels/level_13.tscn",
	"res://scenes/levels/level_14.tscn",
	"res://scenes/levels/level_15.tscn",
	"res://scenes/levels/level_16.tscn",
	"res://scenes/levels/level_17.tscn",
	"res://scenes/levels/level_18.tscn",
	"res://scenes/levels/level_19.tscn",
	"res://scenes/levels/level_20.tscn",
	"res://scenes/levels/level_21.tscn",
	"res://scenes/levels/level_22.tscn",
	"res://scenes/levels/level_23.tscn",
	"res://scenes/levels/level_24.tscn",
	"res://scenes/levels/level_25.tscn",
	"res://scenes/levels/level_26.tscn",
	"res://scenes/levels/level_27.tscn",
	"res://scenes/levels/level_28.tscn",
	"res://scenes/levels/level_29.tscn",
	"res://scenes/levels/level_30.tscn",
	"res://scenes/levels/level_31.tscn",
	"res://scenes/levels/level_32.tscn",
	"res://scenes/levels/level_33.tscn",
	"res://scenes/levels/level_34.tscn",
	"res://scenes/levels/level_35.tscn",
	"res://scenes/levels/level_36.tscn",
	"res://scenes/levels/level_37.tscn",
	"res://scenes/levels/level_38.tscn",
	"res://scenes/levels/level_39.tscn",
	"res://scenes/levels/level_40.tscn",
	"res://scenes/levels/level_41.tscn",
	"res://scenes/levels/level_42.tscn",
	"res://scenes/levels/level_43.tscn",
	"res://scenes/levels/level_44.tscn",
	"res://scenes/levels/level_45.tscn",
	"res://scenes/levels/level_46.tscn",
	"res://scenes/levels/level_47.tscn",
	"res://scenes/levels/level_48.tscn",
	"res://scenes/levels/level_49.tscn",
	"res://scenes/levels/level_50.tscn",
	"res://scenes/levels/level_51.tscn",
	"res://scenes/levels/level_52.tscn",
	"res://scenes/levels/level_53.tscn",
	"res://scenes/levels/level_54.tscn",
	"res://scenes/levels/level_55.tscn",
	"res://scenes/levels/level_56.tscn",
	"res://scenes/levels/level_57.tscn",
	"res://scenes/levels/level_58.tscn",
	"res://scenes/levels/level_59.tscn",
	"res://scenes/levels/level_60.tscn",
	"res://scenes/levels/level_61.tscn",
	"res://scenes/levels/level_62.tscn",
	"res://scenes/levels/level_63.tscn",
	"res://scenes/levels/level_64.tscn",
	"res://scenes/levels/level_65.tscn",
	"res://scenes/levels/level_66.tscn",
	"res://scenes/levels/level_67.tscn",
	"res://scenes/levels/level_68.tscn",
	"res://scenes/levels/level_69.tscn",
	"res://scenes/levels/level_70.tscn",
	"res://scenes/levels/level_71.tscn",
	"res://scenes/levels/level_72.tscn",
	"res://scenes/levels/level_73.tscn",
	"res://scenes/levels/level_74.tscn",
	"res://scenes/levels/level_75.tscn",
	"res://scenes/levels/level_76.tscn",
	"res://scenes/levels/level_77.tscn",
	"res://scenes/levels/level_78.tscn",
	"res://scenes/levels/level_79.tscn",
	"res://scenes/levels/level_80.tscn",
	"res://scenes/levels/level_81.tscn",
	"res://scenes/levels/level_82.tscn",
	"res://scenes/levels/level_83.tscn",
	"res://scenes/levels/level_84.tscn",
	"res://scenes/levels/level_85.tscn",
	"res://scenes/levels/level_86.tscn",
	"res://scenes/levels/level_87.tscn",
	"res://scenes/levels/level_88.tscn",
	"res://scenes/levels/level_89.tscn",
	"res://scenes/levels/level_90.tscn",
]

# Finish a level faster than this (seconds) to earn its 3rd star.
const PAR_TIMES := [25.0, 40.0, 45.0, 50.0, 55.0, 95.0, 75.0, 75.0, 130.0, 110.0, 70.0, 75.0, 80.0, 80.0, 90.0, 85.0, 100.0, 110.0, 150.0, 120.0, 150.0, 150.0, 160.0, 160.0, 170.0, 170.0, 170.0, 190.0, 230.0, 200.0, 140.0, 150.0, 160.0, 160.0, 170.0, 170.0, 180.0, 190.0, 200.0, 150.0, 170.0, 170.0, 180.0, 190.0, 190.0, 190.0, 200.0, 200.0, 220.0, 170.0, 170.0, 190.0, 190.0, 180.0, 190.0, 200.0, 200.0, 210.0, 230.0, 170.0, 230.0, 240.0, 240.0, 250.0, 250.0, 260.0, 260.0, 260.0, 280.0, 200.0, 260.0, 270.0, 270.0, 280.0, 280.0, 280.0, 290.0, 290.0, 300.0, 220.0, 290.0, 300.0, 300.0, 300.0, 310.0, 310.0, 320.0, 320.0, 340.0, 260.0]

const LEVEL_NAMES := ["First Steps", "Slime Hills", "Double Jump", "Spike Pits", "Bat Cave", "The Long Road", "Hedgehogs", "Falling Floors", "Arrow Gauntlet", "King Slime", "Return to the Village", "Beetle Bridge", "Ladder Cliffs", "Thorn Garden", "Crusher Caves", "Sky Steps", "Arrow Fortress", "Mixed Mayhem", "The Long March", "Toad Baron", "The Alliance", "Bomb Valley", "Brute Force", "Wheel of Arrows", "Lava Fields", "Crusher Fortress", "Sky Gauntlet", "Alliance Strikes", "Road to Krishku", "Krishku", "Welcome to Trouble", "Butterfly Meadows", "Winds of Trouble", "Bunny Business", "Sunflower Showdown", "Hay Day", "Digging for Answers", "Cloudy with Trouble", "The Broken Road", "Fowl Play", "Castle Gates", "The Great Hall", "The Armory", "The Royal Library", "Throne Corridor", "Royal Kitchens", "The Tower Stairs", "Shade's Crystals", "Hall of Echoes", "The Puppet King", "Frostpeak Foothills", "Snowball Slope", "Howling Pass", "Icicle Caves", "Frozen Bridges", "Archer's Ridge", "Shade's Watchtowers", "The Long Climb", "Peak of Shadows", "The Hollow Hero", "Amber Border", "Rootwork", "The Falling Grove", "Ropewood", "The Lost Child", "Lantern Hollow", "Wind in the Leaves", "Updraft Hollow", "The Warden's Road", "Amber Warden", "Buried Sun", "Needle Canopy", "The Broken Loom", "Cinder Roots", "Shrine of Silence", "The Buried Sky", "Guarded Timber", "The Relay Run", "Threaded Fortress", "Threadkeeper", "Storm of Gold", "The Deepest Root", "Rising Ruins", "The Last Patrol", "Pip's Lantern", "Ash and Amber", "The Narrow Hour", "Unbound", "Memory Road", "The Last Light"]
const LEVEL_FEATURES := ["Run & jump", "Purple slime", "Double jumps", "Spike pits", "Bats", "Long road", "Hedgehogs", "Falling floors", "Arrow traps", "BOSS", "Mystery boxes", "Beetles", "Ladders", "Thorn plants", "Crusher caves", "Sky steps", "Arrow fortress", "Everything!", "Long & hard", "BOSS", "Bombers", "Bomb bats", "Brutes", "Arrow wheels", "Lava!", "Fortress", "Sky gauntlet", "Everything", "Very long", "FINAL BOSS", "Rumble Roots", "Loop Moths", "Wind gusts", "Spring Buns", "Seed Spitters", "Hay bales", "Diggy moles", "Puff Clouds", "Crumbling bridges", "BOSS", "Rust Guards", "Candle Wisps", "Fast arrows", "Climbing", "Crumbling floors", "Rolling barrels", "The messenger", "Shade crystals", "Everything", "BOSS", "Snowy slopes", "Snowballs!", "Wind gusts", "Crushers", "Crumbling ice", "Arrow traps", "Shade crystals", "Climbing", "Everything", "FINAL BOSS", "Leaf ferries", "Root gates", "Falling trees", "Swinging logs", "Rescue!", "Darkness", "Wind + leaves", "Updrafts", "Everything", "BOSS", "Tunnels", "Crossfire", "Gate chains", "Lava again", "Lantern lanes", "Updraft maze", "Guards", "Gate sprint", "Three trials", "BOSS", "Golden storm", "The deep", "Gate ruins", "Last patrol", "Lantern run", "Fire roots", "Fast gates", "Unbound", "All worlds!", "FINAL BOSS"]
# Worlds: a boss every 10 levels. Beat a world's boss OR pay to open the next world.
const WORLDS := [
	{"name": "Greenlands", "boss": "King Slime, Toad Baron, Krishku", "levels": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29], "preview": "res://assets/sprites/world_greenlands.png", "intro": "res://scenes/cutscenes/intro_world1.tscn"},
	{"name": "Frostpeak", "boss": "Captain Cluck, The Puppet King, The Hollow Hero", "levels": [30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59], "preview": "res://assets/sprites/world_frostpeak.png", "intro": "res://scenes/cutscenes/ch2_arrival.tscn"},
	{"name": "Autumnwood", "boss": "Amber Warden, Threadkeeper, Lord Shade", "levels": [60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89], "preview": "res://assets/sprites/world_autumnwood.png", "intro": "res://scenes/cutscenes/aw_arrival.tscn"},
]
const FIRST_WORLD_PRICE := 30000   # doubles for every world after
const BOSS_EVERY := 10
const LEVELS_PER_WORLD := 30
# story films: before a level (first time only), boss intros, boss victories, after a level
const STORY_BEFORE := {65: "res://scenes/cutscenes/aw_rescue.tscn", 75: "res://scenes/cutscenes/aw_truth.tscn", 85: "res://scenes/cutscenes/aw_promise.tscn", 10: "res://scenes/cutscenes/intro_level11.tscn", 20: "res://scenes/cutscenes/intro_level21.tscn", 47: "res://scenes/cutscenes/ch2_messenger_secret.tscn"}
const BOSS_INTRO := {69: "res://scenes/cutscenes/aw_warden_intro.tscn", 79: "res://scenes/cutscenes/aw_keeper_intro.tscn", 89: "res://scenes/cutscenes/aw_shade_intro.tscn", 19: "res://scenes/cutscenes/pre_boss_toad.tscn", 29: "res://scenes/cutscenes/pre_boss_krishku.tscn", 39: "res://scenes/cutscenes/ch2_royal_guardian.tscn", 49: "res://scenes/cutscenes/ch2_puppet_rises.tscn", 59: "res://scenes/cutscenes/ch2_hollow_rises.tscn"}
const BOSS_VICTORY := {69: "res://scenes/cutscenes/aw_warden_freed.tscn", 79: "res://scenes/cutscenes/aw_keeper_down.tscn", 89: "res://scenes/cutscenes/aw_finale.tscn", 19: "res://scenes/cutscenes/victory_toad.tscn", 29: "res://scenes/cutscenes/victory_krishku.tscn", 39: "res://scenes/cutscenes/ch2_feathers_truth.tscn", 49: "res://scenes/cutscenes/ch2_strings_cut.tscn", 59: "res://scenes/cutscenes/ch2_sun_returns.tscn"}
const STORY_AFTER := {18: "res://scenes/cutscenes/shop_prompt.tscn", 28: "res://scenes/cutscenes/rally_level29.tscn"}
var shop_return_level := -1   # set by the shop prompt film
const PRE_BOSS_CUTSCENE := "res://scenes/cutscenes/pre_boss.tscn"
const VICTORY_CUTSCENE := "res://scenes/cutscenes/victory.tscn"
const WORLD_SELECT := "res://scenes/ui/world_select.tscn"
var current_world := 0
const WORLD2_TEASER := "res://scenes/levels/world2_teaser.tscn"
const TUTORIAL := "res://scenes/levels/tutorial.tscn"

const START_LIVES := 3
const NO_CHECKPOINT := Vector2.INF

var current_level := 0
var lives := START_LIVES
var checkpoint := NO_CHECKPOINT
var level_time := 0.0  # keeps counting across deaths in the same attempt
var in_tutorial := false
var collected_coins: Array[String] = []  # coins taken this attempt (kept across deaths)
var shortcuts_open: Array[String] = []   # walls broken / doors opened this attempt (kept across deaths)

func shortcut_key(n: Node) -> String:
	return "%d:%s" % [current_level, n.name]

func is_shortcut_open(n: Node) -> bool:
	return shortcut_key(n) in shortcuts_open

func open_shortcut(n: Node) -> void:
	if not shortcut_key(n) in shortcuts_open:
		shortcuts_open.append(shortcut_key(n))

# A fresh attempt at a level: full lives, no checkpoint, timer at zero.
# Fresh start for every level: nothing held, normal speed, not paused.
func reset_inputs() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "attack", "power", "switch_weapon"]:
		Input.action_release(a)
	Engine.time_scale = 1.0
	get_tree().paused = false

func start_level(index: int, skip_intro := false) -> void:
	reset_inputs()
	in_tutorial = false
	collected_coins.clear()
	shortcuts_open.clear()
	current_level = index
	current_world = index / LEVELS_PER_WORLD
	# first level of a world: its opening film, the first time only
	if index % LEVELS_PER_WORLD == 0 and not skip_intro and not current_world in SaveData.intros_seen:
		var intro: String = WORLDS[current_world].get("intro", "")
		if intro != "":
			get_tree().change_scene_to_file(intro)  # it calls start_level(index, true)
			return
	var story_key := "L%d" % index
	if STORY_BEFORE.has(index) and not skip_intro and not story_key in SaveData.intros_seen:
		get_tree().change_scene_to_file(STORY_BEFORE[index])
		return
	if is_boss(index) and not skip_intro:
		get_tree().change_scene_to_file(BOSS_INTRO.get(index, PRE_BOSS_CUTSCENE))  # it calls start_level(index, true)
		return
	lives = max_lives()
	checkpoint = NO_CHECKPOINT
	level_time = 0.0
	get_tree().change_scene_to_file(LEVELS[index])

func restart_level() -> void:
	if in_tutorial:
		start_tutorial()
	else:
		start_level(current_level, true)  # no cutscene on retry

# The tutorial lives outside LEVELS, so level numbers don't shift.
func start_tutorial() -> void:
	reset_inputs()
	in_tutorial = true
	collected_coins.clear()
	shortcuts_open.clear()
	lives = max_lives()
	checkpoint = NO_CHECKPOINT
	level_time = 0.0
	get_tree().change_scene_to_file(TUTORIAL)

func next_level() -> void:
	if STORY_AFTER.has(current_level):
		get_tree().change_scene_to_file(STORY_AFTER[current_level])
		return
	if current_level + 1 < LEVELS.size():
		start_level(current_level + 1)
	else:
		checkpoint = NO_CHECKPOINT
		get_tree().change_scene_to_file(WORLD_SELECT)

func is_boss(index: int) -> bool:
	return (index + 1) % BOSS_EVERY == 0

func world_price(world: int) -> int:
	return FIRST_WORLD_PRICE * int(pow(2, world - 1)) if world > 0 else 0

func world_unlocked(world: int) -> bool:
	return world in SaveData.unlocked_worlds

# Called by the boss when it dies: save, open the next world, play the victory film.
func boss_defeated() -> void:
	Engine.time_scale = 1.0
	var gm := get_tree().current_scene.get_node_or_null("GameManager")
	var coins: int = gm.score if gm else 0
	var total: int = gm.total_coins if gm else 0
	SaveData.complete_level(current_level, coins, total, level_time)
	var world := current_level / LEVELS_PER_WORLD
	if current_level == LEVELS_PER_WORLD - 1 and not current_level in SaveData.beaten_bosses:
		SaveData.total_coins += 500   # a reward for saving the Greenlands
	if not current_level in SaveData.beaten_bosses:
		SaveData.beaten_bosses.append(current_level)
	# the next world opens after the world's FINAL boss (level 30, 60, ...)
	if (current_level + 1) % LEVELS_PER_WORLD == 0 and world + 1 < WORLDS.size() and not (world + 1) in SaveData.unlocked_worlds:
		SaveData.unlocked_worlds.append(world + 1)
	SaveData.save_game()
	get_tree().change_scene_to_file(BOSS_VICTORY.get(current_level, VICTORY_CUTSCENE))

# Hearts you can have: 3 + hearts bought in the shop (Part 3).
func max_lives() -> int:
	var c: Dictionary = GameData.CHARACTERS.get(SaveData.selected_character, GameData.CHARACTERS["knight"])
	return int(c.hearts) + SaveData.bonus_hearts

func has_checkpoint() -> bool:
	return checkpoint != NO_CHECKPOINT

# Called by the player after the death animation.
# Called when the LAST heart is lost.
func player_died() -> void:
	if has_checkpoint():
		lives = max_lives()
		get_tree().reload_current_scene()   # back to the checkpoint, collected coins stay
	else:
		restart_level()                     # no checkpoint yet: start the level again

func par_time(index: int) -> float:
	return PAR_TIMES[index] if index < PAR_TIMES.size() else 60.0

# 75.3 seconds -> "1:15.3"
static func format_time(seconds: float) -> String:
	var minutes := int(seconds) / 60
	return "%d:%04.1f" % [minutes, seconds - minutes * 60]
