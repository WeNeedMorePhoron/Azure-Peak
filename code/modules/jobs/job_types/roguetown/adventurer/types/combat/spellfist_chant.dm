/datum/spellblade_chant_menu/spellfist
	interface = "SpellfistChant"
	default_choice = "katar"

/datum/spellblade_chant_menu/spellfist/get_choices()
	return list("katar", "knuckledusters")

/datum/spellblade_chant_menu/spellfist/ui_static_data(mob/user)
	return list(
		"verse" = list(
			"I am a fist of Psydon - His will, made manifest.",
			"My body a weapon! My will a flame!",
			"Where my fists fall short, my wits prevail.",
			"Where my magyck falters, my fists answer.",
			"Humen! Daemons! Beasts! All will be brought low!",
			"In His Name, I strike!",
		),
		"abilities" = list(
			list("name" = "Fist of Psydon", "desc" = "Targeted 3x3 ground slam up to 5 paces. 40 blunt damage. At 3+ momentum: consumes 3 to double damage to 80."),
			list("name" = "Grasp of Psydon", "desc" = "Targeted AoE yank, pulling enemies toward you. At 3+ momentum: consumes 3 to deal 40 additional blunt damage."),
			list("name" = "Storm of Psydon", "desc" = "Leap toward a distant target and unleash a storm of blows. Requires 7 momentum: 3 punches + 1 kick. At 10 momentum: 9 punches + 1 kick. Cannot be parried or dodged — only Defend stance can interrupt. Consumes all momentum."),
			list("name" = "Empower Weapon", "desc" = "Requires 5+ momentum. Burns ALL momentum to empower your next melee attack, bypassing parry and dodge. 30s cooldown."),
		),
		"momentum" = list(
			list("name" = "Building", "desc" = "Unarmed strikes and attacks with unarmed weapons grant 1 Momentum every 2 seconds against living targets."),
			list("name" = "Spending", "desc" = "Fist and Grasp consume 3 for empowered versions. Storm requires 7+ to cast."),
			list("name" = "Decay", "desc" = "Starts decaying 10 seconds after your last strike, losing 1 stack every 6 seconds."),
			list("name" = "Disruption", "desc" = "You lose ALL momentum when knocked down or stunned."),
			list("name" = "Overcharge (7+)", "desc" = "Storm of Psydon becomes available. If overcharged Momentum decays, ALL of it discharges at once, straining you - briefly slowed and left Vulnerable."),
			list("name" = "Maximum (10)", "desc" = "Storm of Psydon becomes fully empowered: 9 punches + 1 kick."),
		),
		"sidearms" = list(
			list("id" = "katar", "name" = "Katar"),
			list("id" = "knuckledusters", "name" = "Knuckledusters"),
		),
	)
