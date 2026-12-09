extends Node
## All NPC dialogue. get_dialogue(id) returns an Array of lines:
##   {"who": speaker_key, "text": String, "choices": [{"text", "action"}], "action": String}
## Actions: "shop:<id>", "heal", "rest:<cost>", "quest:<stage>", "give:<item>:<qty>", "gold:<n>", "flag:<name>"

const AVATAR := "res://Asset/Tiny Swords Godot 2/Tiny Swords (Free Pack)/UI Elements/UI Elements/Human Avatars/Avatars_%02d.png"

var speakers := {
	"cyrus": {"name": "Cyrus", "avatar": 1},
	"narrator": {"name": "", "avatar": 0},
	"king": {"name": "King Arthur", "avatar": 11},
	"guard": {"name": "Royal Guard", "avatar": 3},
	"gate_guard": {"name": "Gate Guard", "avatar": 2},
	"captain": {"name": "Sir Lancelot", "avatar": 6},
	"smith": {"name": "Gareth the Smith", "avatar": 4},
	"tavern": {"name": "Bertha", "avatar": 10},
	"monk": {"name": "Brother Aldric", "avatar": 14},
	"priest": {"name": "Father Bedwyr", "avatar": 19},
	"jeweler": {"name": "Elric", "avatar": 9},
	"outfitter": {"name": "Wynn the Trader", "avatar": 15},
	"farmer": {"name": "Farmer Hob", "avatar": 24},
	"woodcutter": {"name": "Tam the Woodcutter", "avatar": 20},
	"elder": {"name": "Elder Mabyn", "avatar": 25},
	"archer": {"name": "Archer Iselde", "avatar": 12},
	"scout": {"name": "Wounded Scout", "avatar": 22},
	"villager": {"name": "Villager", "avatar": 5},
	"armorer": {"name": "Brienne the Armorer", "avatar": 16},
	"herald": {"name": "Royal Herald", "avatar": 21},
	"wat": {"name": "Old Wat", "avatar": 7},
	"maudie": {"name": "Maudie", "avatar": 17},
	"cousin": {"name": "Hob's Cousin", "avatar": 23},
	"warlord": {"name": "Goblin Warlord", "portrait": "res://assets/ui/portrait_warlord.png"},
	"thorn_guard": {"name": "Thornbury Guard", "avatar": 8},
	"rider": {"name": "Pip, the Rider", "avatar": 18},
	"townsfolk": {"name": "Terrified Villager", "avatar": 13},
}


func speaker_name(key: String) -> String:
	return speakers.get(key, {}).get("name", key.capitalize())


func portrait(key: String) -> Texture2D:
	var custom: String = speakers.get(key, {}).get("portrait", "")
	if custom != "":
		return load(custom) if ResourceLoader.exists(custom) else null
	var n: int = speakers.get(key, {}).get("avatar", 0)
	if n <= 0:
		return null
	var p := AVATAR % n
	return load(p) if ResourceLoader.exists(p) else null


func L(who: String, text: String) -> Dictionary:
	return {"who": who, "text": text}


func C(who: String, text: String, choices: Array) -> Dictionary:
	return {"who": who, "text": text, "choices": choices}


func get_dialogue(id: String) -> Array:
	var q := Game.quest_stage
	match id:
		"intro":
			return [
				L("narrator", "Avalon Vale. The next morning."),
				L("narrator", "A royal messenger gallops into the village and presses a letter, sealed in blue wax, into your hands."),
				L("cyrus", "[i]\"Sir Cyrus. Thornbury has fallen to the Goblin Warlord, and his thieves have robbed my vault. Camelot needs its last knight. Come to the castle at once.\"[/i]"),
				L("cyrus", "[i]\"- Arthur, King of Camelot.\"[/i]"),
				L("cyrus", "Thornbury... burned. The goblins have never dared strike so deep into the realm."),
				L("cyrus", "I am Cyrus, last knight of the Round Table. While I draw breath, Camelot will not fall."),
				L("cyrus", "The castle lies north, past the village gate. I must not keep my King waiting."),
				{"who": "narrator", "text": "[color=#ffd65c]WASD[/color] move   [color=#ffd65c]J / Left Click[/color] attack   [color=#ffd65c]Space[/color] dash\n[color=#ffd65c]E[/color] talk / open   [color=#ffd65c]I[/color] inventory   [color=#ffd65c]Q[/color] potion   [color=#ffd65c]Esc[/color] pause", "action": "flag:intro_done"},
			]
		# ------------------------------------------------ Prologue (Thornbury + throne room)
		"prologue_1":
			return [
				L("narrator", "For a hundred years, the realm of Camelot knew peace, guarded by the Knights of the Round Table."),
				L("narrator", "But the knights grew old, and one by one... they fell."),
				L("narrator", "And on a moonless night, the goblins came to [color=#ff8a6b]Thornbury[/color]."),
			]
		"prologue_warlord":
			return [
				L("warlord", "[shake rate=20 level=10]BURN IT! Burn it ALL![/shake] Take the grain! Take the sheep! Take every shiny thing!"),
				L("townsfolk", "Run! Everyone run! The goblins are in the square!"),
				L("warlord", "Hah! Where are your knights now, little humans? Where is your [i]precious[/i] King?"),
			]
		"prologue_guard":
			return [
				L("thorn_guard", "Hold the line! Don't let them reach the granary!"),
				L("thorn_guard", "Pip! Take the fastest horse and ride for Camelot. Tell the King Thornbury is falling!"),
				L("rider", "But sir, you can't hold them alone-"),
				L("thorn_guard", "[color=#ffd65c]GO![/color] That's an order!"),
			]
		"prologue_warlord2":
			return [
				L("warlord", "Run, little rider! Run to your King!"),
				L("warlord", "Tell him the Goblin Warlord is coming. And tell him his treasure vault was [i]delicious[/i]. [shake rate=18 level=8]HAHAHA![/shake]"),
			]
		"prologue_throne":
			return [
				L("rider", "Your Majesty! Thornbury... Thornbury has fallen! The goblins burned everything!"),
				L("king", "Thornbury... a town sworn to my protection. And I could not shield it."),
				L("captain", "Sire, there is worse. The royal vault was breached in the night. Excalibur is gone."),
				L("king", "Then the Warlord grows bold. If we do nothing, Avalon Vale will be next. Then Camelot itself."),
				L("captain", "Our knights are scattered or dead, Sire. The Round Table... is no more."),
				L("king", "Not all of it, Lancelot. One knight remains."),
				L("king", "Send a messenger to Avalon Vale. Summon [color=#8fd0ff]Sir Cyrus[/color]. Tell him his King has need of him."),
				L("captain", "At once, Your Majesty."),
			]
		# ------------------------------------------------ Kingdom
		"throne_intro":
			return [
				L("herald", "[color=#ffd65c]Announcing Sir Cyrus[/color], last Knight of the Round Table!"),
				L("narrator", "The doors close behind you. Torchlight dances across the banners of Camelot."),
			]
		"throne_guard":
			if q <= 0:
				return [L("guard", "Approach the throne, Sir Cyrus. His Majesty has waited long enough.")]
			return [L("guard", "The King sleeps better knowing you are out there, Sir.")]
		"king":
			if q <= 0:
				return [
					L("king", "Sir Cyrus. You answered my summons. The last of my knights..."),
					L("cyrus", "Your Majesty. I rode as soon as I read your letter. Is it true? Thornbury...?"),
					L("king", "Burned to the ground. The Goblin Warlord led the raid himself, and his thieves took Excalibur from my vault."),
					L("king", "His goblins nest in the Goblin Hollow, east of the village. Somewhere in that den, the sword of kings waits."),
					L("cyrus", "Then I will bring it back, and their Warlord's head with it."),
					{"who": "king", "text": "Take these supplies. Gareth in the village can forge you better steel. Go with honour.", "action": "quest:1|give:i_health_potion:3|gold:100"},
				]
			elif q == 1 or q == 2:
				return [
					L("king", "The Goblin Hollow lies east of the village. Follow the road past the signpost."),
					L("king", "Be wary of the ones carrying dynamite. They strike from afar."),
				]
			elif q == 3:
				return [
					L("cyrus", "Your Majesty. The Goblin Warlord is slain. And I found... this."),
					L("king", "Excalibur! You have done what an army could not."),
					L("king", "Kneel, Cyrus. I name you Champion of Camelot."),
					{"who": "king", "text": "Wear the Heart of Camelot, so that our people's courage goes with you always.", "action": "quest:4|give:c_heart_of_camelot:1|gold:500"},
				]
			else:
				return [L("king", "Camelot sleeps soundly thanks to you, Champion. The realm is in your debt.")]
		"royal_guard":
			if q <= 0:
				return [L("guard", "Halt! ...Ah, Sir Cyrus. The King awaits you in the throne room. The castle doors are open to you.")]
			return [L("guard", "Long live the King! Long live Camelot!")]
		"royal_guard2":
			return [L("guard", "We guard the throne day and night. Nothing gets past the Royal Guard.")]
		"captain":
			if not Game.has_flag("captain_gift"):
				return [
					L("captain", "Cyrus! Good to see a familiar face. The training yard has been empty for months."),
					L("captain", "Remember: strike, then dash out of reach. Goblins telegraph their swings. Watch for the flash."),
					{"who": "captain", "text": "Here, take my old gloves. They served me well.", "action": "give:g_leather_gloves:1|flag:captain_gift"},
				]
			return [L("captain", "Space to dash, Cyrus. Use it. A knight who stands still is a dead knight.")]
		"priest":
			return [C("priest", "May the light watch over you, my son. Do you seek healing?", [
				{"text": "Please heal me, Father.", "action": "heal"},
				{"text": "Not now, thank you.", "action": ""},
			])]
		"archer":
			return [L("archer", "My arrows can reach the hills from here. Shame goblins hide in their hollow.")]
		# ------------------------------------------------ Village
		"gate_guard":
			if q <= 0:
				return [L("gate_guard", "The road north leads to Camelot Castle. The King has been asking for you, Sir.")]
			return [L("gate_guard", "Village is quiet today. Let's keep it that way.")]
		"east_guard":
			if q <= 1:
				return [
					L("gate_guard", "East of here is the Goblin Hollow. Nobody who goes in comes back the same."),
					L("gate_guard", "Stock up on potions before you go. Trust me."),
				]
			return [L("gate_guard", "You actually went in there? Madness. Glorious madness.")]
		"smith":
			return [C("smith", "*CLANG* ...Oh! Cyrus! Need something sharper? Or sturdier?", [
				{"text": "Show me your blades.", "action": "shop:blacksmith"},
				{"text": "Any advice?", "action": "talk:smith_tip"},
				{"text": "Goodbye.", "action": ""},
			])]
		"smith_tip":
			return [L("smith", "Weapons raise your Attack. Armour raises Defence. And a good charm? That can save your life."),
				L("smith", "For helms and mail, talk to Brienne over by the racks. Finest armourer this side of Avalon.")]
		"armorer":
			return [C("armorer", "Steel for your hide, Sir Knight. Helms, gauntlets, greaves, sabatons. What do you need?", [
				{"text": "Show me your armour.", "action": "shop:armorsmith"},
				{"text": "Any advice?", "action": "talk:armorer_tip"},
				{"text": "Farewell.", "action": ""},
			])]
		"armorer_tip":
			return [
				L("armorer", "Goblins hit fast but light. Good boots keep you dancing, a good helm keeps you breathing."),
				L("armorer", "Equip everything from your inventory with [color=#ffd65c]I[/color]. A knight half-dressed is a knight half-dead."),
			]
		"tavern":
			return [C("tavern", "Welcome to the Rusty Tankard, love! What'll it be?", [
				{"text": "Food and drink, please.", "action": "shop:tavern"},
				{"text": "Rest a while (15 gold, full heal).", "action": "rest:15"},
				{"text": "Heard any rumours?", "action": "talk:tavern_rumor"},
				{"text": "Just passing by.", "action": ""},
			])]
		"patron1":
			return [
				L("wat", "Forty years I've sat on this stool. Seen three kings, two dragons and one very large goose."),
				L("wat", "The dragons might have been the ale talking. The goose was real."),
			]
		"patron2":
			if q <= 1:
				return [L("maudie", "Off to the Hollow, are you? Bring me back a goblin ear. For luck! ...Bertha, another round!")]
			return [L("maudie", "To Sir Cyrus! The goblin-slayer! *hic* ...Somebody pay for my drink.")]
		"patron3":
			return [L("cousin", "Hob says his sheep can count. I've met the sheep. It can't. It can barely stand.")]
		"tavern_rumor":
			var r := [
				"They say the Goblin Warlord keeps a treasure chest that glows like the sea.",
				"Hob swears one of his sheep can count to three. I don't believe him.",
				"The goblins with barrels on their heads? Don't stand near them when they go boom.",
				"Old Mabyn says the Hollow was a dwarven mine once. Plenty of chests left behind.",
			]
			return [L("tavern", r[randi() % r.size()])]
		"apothecary":
			return [C("monk", "Peace, traveller. My remedies can mend what blades have broken.", [
				{"text": "Let me see your potions.", "action": "shop:apothecary"},
				{"text": "Farewell.", "action": ""},
			])]
		"jeweler":
			return [C("jeweler", "Charms, amulets, trinkets of power! Each one hand-picked from across the realm.", [
				{"text": "Show me.", "action": "shop:jeweler"},
				{"text": "Maybe later.", "action": ""},
			])]
		"outfitter":
			return [C("outfitter", "Fresh from the road! Leather goods for the budget-minded adventurer.", [
				{"text": "Let's trade.", "action": "shop:outfitter"},
				{"text": "No thanks.", "action": ""},
			])]
		"farmer":
			return [
				L("farmer", "The goblins took three of my sheep last week! Three!"),
				L("farmer", "If you're going after them, Sir Knight... give 'em a whack from me."),
			]
		"woodcutter":
			return [L("woodcutter", "Best timber in the realm grows round here. Mind the trees, they sway when the wind's up.")]
		"elder":
			if q <= 1:
				return [
					L("elder", "Ahh, young Cyrus. I remember when you were knee-high to a sheep."),
					L("elder", "The Hollow was a dwarven mine once. They hid chests in every corner. Search well."),
				]
			return [L("elder", "Excalibur returned to Camelot... I lived to see it. Thank you, child.")]
		"villager1":
			return [L("villager", "Good day, Sir Knight! The market's busy today.")]
		"villager2":
			return [L("villager", "I've heard the tavern's roast meat can heal a broken heart. And a broken arm.")]
		"signpost_east":
			return [L("narrator", "[color=#ffd65c]EAST:[/color] Goblin Hollow  -  [color=#ff8a6b]Danger![/color]\n[color=#ffd65c]NORTH:[/color] Camelot Castle")]
		"signpost_village":
			return [L("narrator", "[color=#ffd65c]Welcome to Avalon Vale[/color]\nNorth: Camelot Castle   East: Goblin Hollow")]
		# ------------------------------------------------ Dungeon
		"scout":
			if not Game.has_flag("scout_help"):
				return [
					L("scout", "Ugh... a knight? Thank the heavens..."),
					L("scout", "The Warlord's den is past the big cavern to the east. The royal chest only opens once he's dead."),
					{"who": "scout", "text": "Take my last potion... you need it more than I do.", "action": "give:i_health_potion:1|flag:scout_help"},
				]
			return [L("scout", "I'll rest here a while... go on, end this.")]
		"dungeon_sign":
			return [L("narrator", "Scratched into the wall: [color=#ff8a6b]TURN BACK, HOOMAN[/color]. The goblins' spelling has not improved.")]
		# ------------------------------------------------ Goblin Warlord
		"warlord_intro":
			return [
				L("narrator", "The cavern trembles. Something huge rises from a throne of stolen treasure..."),
				L("warlord", "Hrrk! A tin-can knight? Alone? In [color=#ff8a6b]MY[/color] Hollow?"),
				L("cyrus", "Goblin Warlord. You burned Thornbury to the ground and robbed the King's own vault."),
				L("warlord", "The shiny sword? Hah! Finders keepers, little knight. It sleeps under MY bed now."),
				L("cyrus", "Then wake it up. I'm taking Excalibur home, and your reign ends here."),
				L("warlord", "Brave words for a snack. Boys, sharpen the spoons. [shake rate=22 level=10][color=#ff6b5c]RAAAARGH![/color][/shake]"),
			]
		"warlord_rematch":
			return [
				L("warlord", "Back again, tin can? Didn't the floor taste nice enough the first time?"),
				L("cyrus", "I've had time to think. This time, you fall."),
				L("warlord", "[shake rate=22 level=10][color=#ff6b5c]Then come and BLEED![/color][/shake]"),
			]
		"warlord_defeat":
			return [
				L("warlord", "Hrrk... impossible... beaten... by [i]one[/i] knight..."),
				L("warlord", "Take your... shiny sword... it never cut right... in goblin hands anyway..."),
				L("cyrus", "That was for Thornbury. Camelot isn't its walls or its knights. It's its people, and I will always stand for them."),
				L("warlord", "Heh... heh... more will come, knight... the Hollow is... deep..."),
				L("narrator", "The Goblin Warlord crumbles to dust. Deep in the den, an ancient seal [color=#8fd8ff]shatters[/color]."),
				L("cyrus", "The royal chest... Excalibur must be inside. Then home, to Camelot."),
			]
		# ------------------------------------------------ Defeat
		"cyrus_defeat":
			return [
				L("cyrus", "No... not like this..."),
				L("cyrus", "Forgive me, my King... Camelot... still needs..."),
				L("narrator", "[color=#ff8a6b]Darkness takes the last knight.[/color]"),
			]
		"cyrus_defeat_boss":
			return [
				L("warlord", "[shake rate=18 level=8]HAH! HAHAHA![/shake] Camelot's last knight... is no knight at all!"),
				L("cyrus", "Ugh... I... will... return..."),
				L("warlord", "Do! Bring more tin next time. My throne needs polishing."),
				L("narrator", "[color=#ff8a6b]The Warlord's laughter echoes as darkness takes the last knight.[/color]"),
			]
		"locked_chest":
			return [L("narrator", "A heavy royal chest, sealed by goblin magic. Perhaps its keeper must fall first...")]
	return [L("villager", "...")]
