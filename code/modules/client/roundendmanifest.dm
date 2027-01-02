/client/proc/view_rogue_manifest()
	var/dat
	dat += "<h3>Round ID: [GLOB.rogue_round_id]</h1>"
	for(var/X in GLOB.character_list)
		dat += "[GLOB.character_list[X]]"

	var/datum/browser/popup = new(src, "actors", "<center>Inhabitants of Azure Peak</center>", 500, 600)
	popup.set_content(dat)
	popup.open(FALSE)

/client/verb/view_actors_manifest()
	set category = "OOC"
	set name = "View Actors"
	if(!holder && (!isobserver(mob) || isscryeye(mob)) && SSticker.current_state < GAME_STATE_FINISHED && !istype(mob, /mob/dead/new_player))
		to_chat(src, span_danger("I can't use this while alive. No spoilers!"))
		return
	GLOB.actors_manifest.ui_interact(mob)

GLOBAL_DATUM_INIT(actors_manifest, /datum/actors_manifest, new)

/datum/actors_manifest/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		update_static_data(user, ui)
		return
	ui = new(user, src, "ActorsManifest", "This Story's Actors")
	ui.set_autoupdate(FALSE)
	ui.open()

/datum/actors_manifest/ui_state(mob/user)
	return GLOB.always_state

/datum/actors_manifest/ui_static_data(mob/user)
	var/list/categories = list()
	var/list/category_positions = get_actor_categories()
	for(var/category_name in category_positions)
		var/datum/job/department_head = SSjob.GetJob(category_positions[category_name][1])
		categories[category_name] = list(
			"name" = category_name,
			"department" = department_head?.department_flag,
			"actors" = list(),
		)

	var/list/actors_list = get_sorted_actors_list()
	for(var/mob_id in actors_list)
		var/list/actor_data = actors_list[mob_id]
		var/list/character_data = actor_data["data"]
		var/category_name = actor_data["category"]
		var/list/category = categories[category_name]
		if(!category)
			category = list(
				"name" = category_name,
				"department" = null,
				"actors" = list(),
			)
			categories[category_name] = category
		category["actors"] += list(list(
			"id" = "[mob_id]",
			"name" = character_data["name"],
			"rank" = character_data["rank"],
		))

	var/list/category_list = list()
	for(var/category_name in categories)
		category_list += list(categories[category_name])
	return list("categories" = category_list)
