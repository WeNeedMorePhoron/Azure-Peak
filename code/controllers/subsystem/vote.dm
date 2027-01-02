#define LAST_STORYTELLER_VOTE_LOG_FILE "data/last_round/storyteller_vote.json"
/// Per-preset vote multiplier (in percent), carried between rounds.
#define STORYTELLER_VOTE_MULTIPLIER_FILE "data/last_round/storyteller_vote_multipliers.json"
/// Multipliers are whole percentages because BYOND's 32-bit floats would turn e.g. 10 * 1.3 into 12.99...
/// Multiplier a preset starts at before it has ever won, and what the admin reset returns it to.
#define STORYTELLER_VOTE_BASE_PERCENT 100
/// Added to every preset's multiplier after each completed player vote, so presets that keep losing become overdue.
#define STORYTELLER_OVERDUE_STEP_PERCENT 20
/// Highest multiplier an overdue preset can reach.
#define STORYTELLER_OVERDUE_MAX_PERCENT 150
/// Multiplier the winner of a player vote drops to for the next vote, so the same preset needs a clearer lead to
/// win twice running. It climbs back by STORYTELLER_OVERDUE_STEP_PERCENT per vote like everything else.
#define STORYTELLER_WIN_COOLDOWN_PERCENT 60
#define DEFAULT_VOTE_PANEL_REFRESH_INTERVAL 2 SECONDS
#define STORYTELLER_VOTE_PANEL_REFRESH_INTERVAL 5 SECONDS

SUBSYSTEM_DEF(vote)
	name = "Vote"
	wait = 10

	flags = SS_KEEP_TIMING|SS_NO_INIT

	runlevels = RUNLEVEL_LOBBY | RUNLEVELS_DEFAULT

	var/initiator = null
	var/started_time = null
	var/time_remaining = 0
	var/custom_vote_period = 0
	var/mode = null
	var/question = null
	var/panel_refresh_interval = DEFAULT_VOTE_PANEL_REFRESH_INTERVAL
	var/next_panel_refresh = 0
	var/list/choices = list()
	var/list/voted = list()
	var/list/option_info = list()
	var/list/vote_selections = list()
	var/list/vote_powers = list()
	var/list/storyteller_vote_log = list()
	/// Storyteller type path -> vote multiplier in percent. Persists via STORYTELLER_VOTE_MULTIPLIER_FILE.
	var/list/storyteller_vote_multipliers = list()
	/// Multipliers from before the last recorded win, so a roundstart preset swap can re-record the win.
	var/list/prev_mults
	var/list/generated_actions = list()
	var/static/list/everyone_is_equal = list("custom")
	/// Vote types that require lobby players to ready up before voting.
	var/static/list/ready_required_modes = list("gamemode", "storyteller")

/datum/controller/subsystem/vote/fire()	//called by master_controller
	if(mode)
		var/vote_period = custom_vote_period || CONFIG_GET(number/vote_period)
		time_remaining = round((started_time + vote_period - world.time)/10)

		if(time_remaining < 0)
			end_vote()
		else if(world.time >= next_panel_refresh)
			next_panel_refresh = world.time + panel_refresh_interval
			SStgui.update_uis(src)

/// Tallies the vote, closes the open panels, and clears state. Called when the timer expires, or by an external
/// system (the lobby ticker closing the gamemode vote at the end buffer) to resolve it early.
/datum/controller/subsystem/vote/proc/end_vote()
	if(!mode)
		return
	result()
	SStgui.close_uis(src)
	reset()


/datum/controller/subsystem/vote/proc/show_vote(client/C)
	if(!C?.mob)
		return
	ui_interact(C.mob)

/datum/controller/subsystem/vote/ui_state(mob/user)
	return GLOB.tgui_always_state

/datum/controller/subsystem/vote/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	if(mode == "storyteller" && !length(storyteller_vote_log))
		load_storyteller_vote_log()
	ui = new(user, src, "VotePanel")
	ui.set_autoupdate(FALSE)
	ui.open()

/datum/controller/subsystem/vote/proc/reset()
	initiator = null
	time_remaining = 0
	custom_vote_period = 0
	panel_refresh_interval = initial(panel_refresh_interval)
	next_panel_refresh = 0
	mode = null
	question = null
	choices.Cut()
	voted.Cut()
	option_info.Cut()
	vote_selections.Cut()
	vote_powers.Cut()
	storyteller_vote_log.Cut()
	remove_action_buttons()

/datum/controller/subsystem/vote/proc/load_storyteller_vote_multipliers()
	storyteller_vote_multipliers = list()
	var/json_file = file(STORYTELLER_VOTE_MULTIPLIER_FILE)
	if(!fexists(json_file))
		return FALSE
	var/list/file_data = safe_json_decode(file2text(json_file))
	if(!islist(file_data))
		return FALSE
	for(var/type_text in file_data)
		var/storyteller_type = text2path(type_text)
		if(!ispath(storyteller_type, /datum/storyteller))
			continue
		var/percent = file_data[type_text]
		if(!isnum(percent))
			percent = text2num("[percent]")
		if(!isnum(percent))
			continue
		storyteller_vote_multipliers[storyteller_type] = clamp(round(percent), 0, STORYTELLER_OVERDUE_MAX_PERCENT)
	return TRUE

/datum/controller/subsystem/vote/proc/save_storyteller_vote_multipliers()
	var/list/file_data = list()
	for(var/storyteller_type in storyteller_vote_multipliers)
		file_data["[storyteller_type]"] = storyteller_vote_multipliers[storyteller_type]
	var/json_file = file(STORYTELLER_VOTE_MULTIPLIER_FILE)
	fdel(json_file)
	WRITE_FILE(json_file, json_encode(file_data))

/// After a completed player vote, every votable preset's multiplier climbs by the overdue step, then every preset
/// in the winning pool drops to the cooldown multiplier. Cooling the whole pool keeps a pool with several options
/// from chaining wins by shifting votes to a sibling preset that still carries its overdue bonus.
/datum/controller/subsystem/vote/proc/record_storyteller_vote_win(winning_choice)
	load_storyteller_vote_multipliers()
	prev_mults = storyteller_vote_multipliers.Copy()
	var/winner_pool = get_storyteller_vote_pool(get_storyteller_choice_type(winning_choice))
	for(var/storyteller_type in SSgamemode.storytellers)
		var/datum/storyteller/storyboy = SSgamemode.storytellers[storyteller_type]
		if(!storyboy.preset_pool) // only votable presets
			continue
		if(winner_pool && storyboy.preset_pool == winner_pool)
			storyteller_vote_multipliers[storyteller_type] = STORYTELLER_WIN_COOLDOWN_PERCENT
			continue
		storyteller_vote_multipliers[storyteller_type] = min(get_storyteller_vote_percent(storyteller_type) + STORYTELLER_OVERDUE_STEP_PERCENT, STORYTELLER_OVERDUE_MAX_PERCENT)
	save_storyteller_vote_multipliers()
	var/list/mult_lines = list()
	for(var/storyteller_type in storyteller_vote_multipliers)
		var/datum/storyteller/storyboy = SSgamemode.storytellers?[storyteller_type]
		mult_lines += "[storyboy ? storyboy.name : storyteller_type]: x[get_storyteller_vote_mult(storyteller_type)]"
	log_vote("Storyteller vote multipliers for next vote: [length(mult_lines) ? jointext(mult_lines, ", ") : "none"]")

/// Puts one preset's multiplier, or every preset's if none is given, back to the base x1.
/datum/controller/subsystem/vote/proc/reset_storyteller_vote_multipliers(storyteller_type = null)
	load_storyteller_vote_multipliers()
	if(storyteller_type)
		storyteller_vote_multipliers[storyteller_type] = STORYTELLER_VOTE_BASE_PERCENT
	else
		for(var/tracked_type in storyteller_vote_multipliers)
			storyteller_vote_multipliers[tracked_type] = STORYTELLER_VOTE_BASE_PERCENT
	save_storyteller_vote_multipliers()

/// A preset's vote multiplier in percent. Presets with no record yet sit at the base.
/datum/controller/subsystem/vote/proc/get_storyteller_vote_percent(storyteller_type)
	var/percent = storyteller_vote_multipliers[storyteller_type]
	return isnum(percent) ? percent : STORYTELLER_VOTE_BASE_PERCENT

/// Display form of the multiplier, e.g. 1.3.
/datum/controller/subsystem/vote/proc/get_storyteller_vote_mult(storyteller_type)
	return get_storyteller_vote_percent(storyteller_type) / 100

/// An option's votes after its multiplier, rounded down. Only votes cast this vote count; the multiplier just
/// scales them, so a preset nobody voted for still scores 0. A preset that got any votes scores at least 1, so in
/// tiny lobbies a cooldown can't round the only votes cast down to nothing and void the vote.
/datum/controller/subsystem/vote/proc/get_storyteller_effective_votes(option)
	var/votes = choices[option] || 0
	if(votes <= 0)
		return 0
	var/percent = get_storyteller_vote_percent(get_storyteller_choice_type(option))
	return max(1, floor(votes * percent / 100))

/datum/controller/subsystem/vote/proc/get_storyteller_vote_pool(storyteller_type)
	if(!ispath(storyteller_type, /datum/storyteller))
		return null
	return SSgamemode.get_story_pool(storyteller_type)

/datum/controller/subsystem/vote/proc/get_storyteller_pool_totals()
	var/list/pool_totals = list()
	for(var/option in choices)
		var/storyteller_type = get_storyteller_choice_type(option)
		var/pool_name = get_storyteller_vote_pool(storyteller_type)
		if(!pool_name)
			continue
		pool_totals[pool_name] = (pool_totals[pool_name] || 0) + get_storyteller_effective_votes(option)
	return pool_totals

/datum/controller/subsystem/vote/proc/get_storyteller_pool_winners()
	var/list/pool_totals = get_storyteller_pool_totals()
	var/greatest_votes = 0
	for(var/pool_name in pool_totals)
		var/pool_votes = pool_totals[pool_name] || 0
		if(pool_votes > greatest_votes)
			greatest_votes = pool_votes
	var/list/winning_pools = list()
	if(!greatest_votes)
		return winning_pools
	for(var/pool_name in pool_totals)
		if((pool_totals[pool_name] || 0) == greatest_votes)
			winning_pools += pool_name
	return winning_pools

/datum/controller/subsystem/vote/proc/get_storyteller_winning_choices(list/winning_pools)
	var/list/winners = list()
	if(!length(winning_pools))
		return winners
	var/greatest_votes = 0
	for(var/option in choices)
		var/storyteller_type = get_storyteller_choice_type(option)
		var/pool_name = get_storyteller_vote_pool(storyteller_type)
		if(!(pool_name in winning_pools))
			continue
		var/option_votes = get_storyteller_effective_votes(option)
		if(option_votes > greatest_votes)
			greatest_votes = option_votes
			winners = list(option)
		else if(option_votes == greatest_votes && option_votes > 0)
			winners += option
	return winners

/datum/controller/subsystem/vote/proc/build_option_info()
	option_info.Cut()
	for(var/option in choices)
		var/storyteller_type = get_storyteller_choice_type(option)
		var/datum/storyteller/preset = SSgamemode.storytellers[storyteller_type]
		if(!preset)
			continue
		var/list/caps = SSgamemode.preset_antag_caps(storyteller_type)
		var/list/threats = list()
		for(var/antag_name in caps)
			threats += list(list("name" = antag_name, "count" = caps[antag_name]))
		var/list/misc = SSgamemode.story_misc(storyteller_type)
		option_info[option] = list(
			"pool" = get_storyteller_vote_pool(storyteller_type),
			"desc" = preset.vote_desc,
			"details" = "This round: [length(misc) ? english_list(misc) : "None"]",
			"threats" = threats,
		)

/datum/controller/subsystem/vote/proc/get_result()
	if(mode == "storyteller")
		var/list/winning_pools = get_storyteller_pool_winners()
		return get_storyteller_winning_choices(winning_pools)

	//get the highest number of votes
	var/greatest_votes = 0
	var/total_votes = 0
	for(var/option in choices)
		var/votes = choices[option]
		total_votes += votes
		if(votes > greatest_votes)
			greatest_votes = votes
	//default-vote for everyone who didn't vote
	if(!CONFIG_GET(flag/default_no_vote) && choices.len)
		var/list/non_voters = GLOB.directory.Copy()
		non_voters -= voted
		for (var/non_voter_ckey in non_voters)
			var/client/C = non_voters[non_voter_ckey]
			if (!C || C.is_afk())
				non_voters -= non_voter_ckey
		if(non_voters.len > 0)
			if(mode == "restart")
				choices["Continue Playing"] += non_voters.len
				if(choices["Continue Playing"] >= greatest_votes)
					greatest_votes = choices["Continue Playing"]
			else if(mode == "gamemode")
				if(GLOB.master_mode in choices)
					choices[GLOB.master_mode] += non_voters.len
					if(choices[GLOB.master_mode] >= greatest_votes)
						greatest_votes = choices[GLOB.master_mode]
			else if(mode == "map")
				for (var/non_voter_ckey in non_voters)
					if(global.config.defaultmap)
						var/default_map = global.config.defaultmap.map_name
						choices[default_map] += 1
						greatest_votes = max(greatest_votes, choices[default_map])
	//get all options with that many votes and return them in a list
	. = list()
	if(greatest_votes)
		for(var/option in choices)
			if(choices[option] == greatest_votes)
				. += option
	return .

/datum/controller/subsystem/vote/proc/announce_result()
	var/list/winners = get_result()
	var/text
	if(winners.len > 0)
		if(question)
			text += "<b>[question]</b>"
		else
			text += "<b>[capitalize(mode)] Vote</b>"
		for(var/i=1,i<=choices.len,i++)
			var/votes = choices[choices[i]]
			if(!votes)
				votes = 0
			if(mode == "storyteller")
				var/storyteller_type = get_storyteller_choice_type(choices[i])
				if(get_storyteller_vote_percent(storyteller_type) != STORYTELLER_VOTE_BASE_PERCENT)
					text += "\n<b>[choices[i]]:</b> [get_storyteller_effective_votes(choices[i])] ([votes] x[get_storyteller_vote_mult(storyteller_type)])"
					continue
			text += "\n<b>[choices[i]]:</b> [votes]"
		if(mode == "storyteller")
			var/list/pool_totals = get_storyteller_pool_totals()
			if(pool_totals.len)
				text += "\n<hr><b>Pool Totals</b>"
				for(var/pool_name in pool_totals)
					text += "\n<b>[pool_name]:</b> [pool_totals[pool_name]]"
		if(mode != "custom")
			if(winners.len > 1)
				if(mode == "storyteller")
					text += "\n<b>Vote Tied Between:</b>"
				else
					text = "\n<b>Vote Tied Between:</b>"
				for(var/option in winners)
					text += "\n\t[option]"
				if(mode == "endround")
					winners = list("End Round")
			. = pick(winners)
			text += "\n<b>Vote Result: [.]</b>"
		else
			text += "\n<b>Did not vote:</b> [GLOB.clients.len-voted.len]"
	else
		if(mode == "endround")
			. = "End Round"
			text += "\n<b>Vote Result: [.]</b>"
		else
			text += "<b>Vote Result: Inconclusive - No Votes!</b>"
	log_vote(text)
	remove_action_buttons()
	to_world("\n<font color='purple'>[text]</font>")
	return .

/datum/controller/subsystem/vote/proc/result()
	. = announce_result()
	var/restart = 0
	if(.)
		switch(mode)
			if("restart")
				if(. == "Restart Round")
					restart = 1
			if("gamemode")
				if(GLOB.master_mode != .)
					SSticker.save_mode(.)
					if(SSticker.HasRoundStarted())
						restart = 1
					else
						GLOB.master_mode = .
			if("map")
				SSmapping.changemap(global.config.maplist[.])
			if("endround")
				if(. == "Continue Playing")
					log_game("LOG VOTE: CONTINUE PLAYING AT [REALTIMEOFDAY]")
					GLOB.round_timer = world.time + ROUND_EXTENSION_TIME
					send2chat(new /datum/tgs_message_content("Round has been extended!"), CONFIG_GET(string/chat_announce_new_game))
				else
					log_game("LOG VOTE: ELSE	[REALTIMEOFDAY]")
					log_game("LOG VOTE: ROUNDVOTEEND [REALTIMEOFDAY]")
					to_world("\n<font color='purple'>[ROUND_END_TIME_VERBAL]</font>")
					SSgamemode.roundvoteend = TRUE
					SSgamemode.round_ends_at = world.time + ROUND_END_TIME
			if("storyteller")
				save_storyteller_vote_log(., "completed")
				record_storyteller_vote_win(.)
				SSgamemode.storyteller_vote_result(.)
	else if(mode == "storyteller")
		// No winner (inconclusive / no votes cast). Still run the result hook so
		// selected_storyteller falls back to the default No Antag / Regular Wretch preset.
		save_storyteller_vote_log(null, "completed")
		record_storyteller_vote_win(null) // no player-vote winner, so nothing resets; everything ticks up
		SSgamemode.storyteller_vote_result(null)

	if(restart)
		var/active_admins = 0
		for(var/client/C in GLOB.admins)
			if(!C.is_afk() && check_rights_for(C, R_SERVER))
				active_admins = 1
				break
		if(!active_admins)
			SSticker.Reboot("Restart vote successful.", "restart vote")
		else
			to_world("<span style='boldannounce'>Notice:Restart vote will not restart the server automatically because there are active gamemasters on.</span>")
			message_admins("A restart vote has passed, but there are active admins on with +server, so it has been canceled. If you wish, you may restart the server.")

	return .

/datum/controller/subsystem/vote/proc/can_client_vote(client/C)
	if(isnull(C))
		return FALSE
	if(C.holder)
		return TRUE
	if(!(mode in ready_required_modes))
		return TRUE
	if(istype(C.mob, /mob/dead/new_player))
		var/mob/dead/new_player/NP = C.mob
		if(NP.ready != PLAYER_READY_TO_PLAY)
			return FALSE
	return TRUE

/datum/controller/subsystem/vote/proc/get_vote_power(mob/voter)
	var/vote_power = 1
	if(ishuman(voter))
		var/mob/living/carbon/H = voter
		if(H.stat != DEAD)
			vote_power += 3
		if(H.job)
			var/list/list_of_powerful = list("Grand Duke", "Bishop")
			if(H.job in list_of_powerful)
				vote_power += 5
			else
				if(H.mind)
					for(var/datum/antagonist/D in H.mind.antag_datums)
						if(D.increase_votepwr)
							vote_power += 3
	if(mode in everyone_is_equal)
		vote_power = 1
	return vote_power

/datum/controller/subsystem/vote/proc/get_storyteller_choice_name(choice_text)
	if(!choice_text)
		return null
	if(ispath(choice_text, /datum/storyteller))
		var/datum/storyteller/storyboy = SSgamemode.storytellers[choice_text]
		return storyboy?.name
	for(var/storyteller_type in SSgamemode.storytellers)
		var/datum/storyteller/storyboy = SSgamemode.storytellers[storyteller_type]
		if(findtext(choice_text, storyboy.name))
			return storyboy.name
	return strip_html("[choice_text]")

/datum/controller/subsystem/vote/proc/get_storyteller_choice_type(choice_text)
	if(!choice_text)
		return null
	if(ispath(choice_text, /datum/storyteller))
		return choice_text
	for(var/storyteller_type in SSgamemode.storytellers)
		var/datum/storyteller/storyboy = SSgamemode.storytellers[storyteller_type]
		if(findtext(choice_text, storyboy.name))
			return storyboy.type
	return null

/datum/controller/subsystem/vote/proc/load_storyteller_vote_log()
	var/json_file = file(LAST_STORYTELLER_VOTE_LOG_FILE)
	if(!fexists(json_file))
		return FALSE
	var/list/file_data = safe_json_decode(file2text(json_file))
	if(!islist(file_data))
		return FALSE
	var/list/file_votes = file_data["votes"]
	if(!islist(file_votes))
		return FALSE
	voted.Cut()
	vote_selections.Cut()
	vote_powers.Cut()
	storyteller_vote_log.Cut()
	for(var/voter_ckey in file_votes)
		var/list/vote_data = file_votes[voter_ckey]
		if(!islist(vote_data))
			continue
		var/choice_name = vote_data["choice"]
		var/vote_power = vote_data["vote_power"]
		if(!(choice_name in choices))
			continue
		voted += voter_ckey
		vote_selections[voter_ckey] = choice_name
		vote_powers[voter_ckey] = vote_power
		storyteller_vote_log[voter_ckey] = list(
			"choice" = choice_name,
			"vote_power" = vote_power,
		)
	return TRUE

/datum/controller/subsystem/vote/proc/save_storyteller_vote_log(winning_choice = null, state = "active", starting_pop = null)
	var/json_file = file(LAST_STORYTELLER_VOTE_LOG_FILE)
	var/list/file_data = list()
	if(!fexists(json_file))
		WRITE_FILE(json_file, "{}")
	else
		file_data = safe_json_decode(file2text(json_file))
	if(!islist(file_data))
		file_data = list()
	file_data["state"] = state
	var/winner_name = get_storyteller_choice_name(winning_choice)
	var/winner_type = get_storyteller_choice_type(winning_choice)
	if(winner_name)
		file_data["winner"] = winner_name
	else
		file_data -= "winner"
	if(winner_type)
		file_data["storyteller_vote"] = "[winner_type]"
	if(!isnull(starting_pop))
		file_data["storyteller_vote_pop"] = starting_pop
	var/list/votes = list()
	for(var/voter_ckey in storyteller_vote_log)
		var/list/vote_data = storyteller_vote_log[voter_ckey]
		if(!islist(vote_data))
			continue
		votes[voter_ckey] = list(
			"choice" = vote_data["choice"],
			"vote_power" = vote_data["vote_power"],
		)
	file_data["votes"] = votes
	fdel(json_file)
	WRITE_FILE(json_file, json_encode(file_data))

/datum/controller/subsystem/vote/proc/remove_vote_for_ckey(voter_ckey)
	if(!(voter_ckey in voted))
		return FALSE
	var/selected_option = vote_selections[voter_ckey]
	var/vote_power = vote_powers[voter_ckey] || 0
	if(selected_option && (selected_option in choices))
		choices[selected_option] = max(0, choices[selected_option] - vote_power)
	voted -= voter_ckey
	vote_selections -= voter_ckey
	vote_powers -= voter_ckey
	storyteller_vote_log -= voter_ckey
	if(mode == "storyteller")
		save_storyteller_vote_log(null, "active")
	return TRUE

/datum/controller/subsystem/vote/proc/submit_vote(vote)
	// Voting where vote power is equal for all
	if(mode)
		if(!can_client_vote(usr.client))
			return FALSE
		if(vote && 1<=vote && vote<=choices.len)
			var/selected_option = choices[vote]
			if(vote_selections[usr.ckey] == selected_option)
				return vote
			if(usr.ckey in voted)
				remove_vote_for_ckey(usr.ckey)
			voted += usr.ckey
			var/vote_power = get_vote_power(usr)
			var/choice_name = selected_option
			if(mode == "storyteller")
				choice_name = get_storyteller_choice_name(selected_option)
			vote_selections[usr.ckey] = selected_option
			vote_powers[usr.ckey] = vote_power
			if(mode == "storyteller")
				storyteller_vote_log[usr.ckey] = list(
					"choice" = choice_name,
					"vote_power" = vote_power,
				)
				save_storyteller_vote_log(null, "active")
			choices[selected_option] += vote_power //check this
			return vote
	return FALSE

/datum/controller/subsystem/vote/proc/initiate_vote(vote_type, initiator_key, vote_period)
	var/sound/vote_alert = new()
	vote_alert.file = null
	vote_alert.priority = 250
	vote_alert.channel = CHANNEL_ADMIN
	vote_alert.frequency = 1
	vote_alert.wait = 1
	vote_alert.repeat = 0
	vote_alert.status = SOUND_STREAM
	vote_alert.volume = 100

	if(!mode)
		if(started_time && initiator_key)
			var/next_allowed_time = (started_time + CONFIG_GET(number/vote_delay))
			if(mode)
				to_chat(usr, span_warning("There is already a vote in progress! please wait for it to finish."))
				return FALSE

			var/admin = FALSE
			var/ckey = ckey(initiator_key)
			if(GLOB.admin_datums[ckey])
				admin = TRUE

			if(next_allowed_time > world.time && !admin)
				to_chat(usr, span_warning("A vote was initiated recently, you must wait [DisplayTimeText(next_allowed_time-world.time)] before a new vote can be started!"))
				return FALSE

		reset()
		switch(vote_type)
			if("restart")
				choices.Add("Restart Round","Continue Playing")
			if("gamemode")
				choices.Add(config.votable_modes)
			if("map")
				for(var/map in global.config.maplist)
					var/datum/map_config/VM = config.maplist[map]
					if(!VM.votable)
						continue
					var/player_count = GLOB.clients.len
					if(VM.config_max_users > 0 && player_count >= VM.config_max_users)
						continue
					if(VM.config_min_users > 0 && player_count <= VM.config_min_users)
						continue
					choices.Add(VM.map_name)
			if("custom")
				question = stripped_input(usr,"What is the vote for?")
				if(!question)
					return FALSE
				for(var/i=1,i<=10,i++)
					var/option = capitalize(stripped_input(usr,"Please enter an option or hit cancel to finish"))
					if(!option || mode || !usr.client)
						break
					choices.Add(option)
			if("endround")
				initiator_key = pick("Psydon", "Zizo")
				choices.Add("Continue Playing","End Round")
				vote_alert.file = 'sound/roundend/roundend-vote-sound.ogg'
			if("storyteller")
				choices.Add(SSgamemode.storyteller_vote_choices())
				load_storyteller_vote_multipliers()
				build_option_info()
				panel_refresh_interval = STORYTELLER_VOTE_PANEL_REFRESH_INTERVAL
			else
				return FALSE
		message_admins(span_danger("Admin [key_name_admin(usr)] start a vote of [vote_type]!"))
		log_admin("Admin [key_name_admin(usr)] start a vote of [vote_type]!")
		mode = vote_type
		initiator = initiator_key
		started_time = world.time
		var/text = "[capitalize(mode)] vote started by [initiator]."
		if(mode == "storyteller")
			text = initiator
		if(mode == "custom")
			text += "\n[question]"
		log_vote(text)
		var/vp
		if(vote_period)
			vp = vote_period
			custom_vote_period = vote_period
		else
			vp = CONFIG_GET(number/vote_period)
		if(vote_alert.file)
			for(var/mob/M in GLOB.player_list)
				SEND_SOUND(M, vote_alert)
		if(mode == "storyteller")
			save_storyteller_vote_log(null, "active")
		time_remaining = round(vp/10)
		to_world("\n<font color='purple'><b>[text]</b>\nClick <a href='?src=[REF(src)]'>here</a> to place your vote.\nYou have [DisplayTimeText(vp)] to vote.</font>")
		for(var/client/C in GLOB.clients)
			if(!isliving(C.mob))
				show_vote(C)
		next_panel_refresh = world.time + panel_refresh_interval
		return TRUE
	return FALSE

// Helper for sending an active vote to someone who has just logged in
/datum/controller/subsystem/vote/proc/send_vote(client/C)
	if(!mode || !C)
		return
	var/text = "[capitalize(mode)] vote started by [initiator]."
	if(mode == "custom")
		text += "\n[question]"
	var/remaining_time = time_remaining * 10
	to_chat(C, "\n<font color='purple'><b>[text]</b>\nClick <a href='?src=[REF(src)]'>here</a> to place your vote.\nYou have [DisplayTimeText(remaining_time)] to vote.</font>")
	if(!isliving(C.mob))
		show_vote(C)

/datum/controller/subsystem/vote/ui_data(mob/user)
	var/client/C = user.client
	var/list/data = list(
		"mode" = mode,
		"heading" = question || (mode == "storyteller" ? "Gamemode" : capitalize("[mode]")),
		"time_left" = max(time_remaining, 0),
		"is_admin" = !!C?.holder,
		"note" = null,
		"options" = list(),
		"pools" = list(),
		"start" = list(),
	)
	if(!mode)
		data["start"] = get_start_rows(C)
		return data

	var/can_vote = can_client_vote(C)
	data["can_vote"] = can_vote
	data["needs_ready"] = !can_vote && isnewplayer(user)
	var/selected_option = vote_selections[user.ckey]
	data["selected"] = selected_option ? choices.Find(selected_option) : null

	var/list/options = list()
	for(var/i in 1 to length(choices))
		var/option = choices[i]
		var/list/row = list(
			"index" = i,
			"name" = option,
			"votes" = choices[option] || 0,
		)
		if(mode == "storyteller")
			row["cast"] = row["votes"]
			row["votes"] = get_storyteller_effective_votes(option)
			row["mult"] = get_storyteller_vote_mult(get_storyteller_choice_type(option))
			row += option_info[option] || list()
		options += list(row)
	data["options"] = options

	if(mode == "storyteller")
		data["note"] = "Check the (?) for a description of each gamemode. Roundstart hard antags require [HARD_ANTAG_MIN_POP] active pop. To keep rounds varied, votes are scaled per gamemode: the one that just won drops to x[STORYTELLER_WIN_COOLDOWN_PERCENT / 100] and recovers +[STORYTELLER_OVERDUE_STEP_PERCENT]% each round, while gamemodes that keep losing gain +[STORYTELLER_OVERDUE_STEP_PERCENT]% each round (up to x[STORYTELLER_OVERDUE_MAX_PERCENT / 100]). Each option shows its current multiplier and how many votes were actually cast for it."
		var/list/pool_totals = get_storyteller_pool_totals()
		var/list/pools = list()
		for(var/pool_name in list(GAMEMODE_POOL_EXTENDED, GAMEMODE_POOL_GUARANTEED, GAMEMODE_POOL_NOANTAG))
			if(isnull(pool_totals[pool_name]))
				continue
			pools += list(list("name" = pool_name, "votes" = pool_totals[pool_name]))
		data["pools"] = pools
	return data

/datum/controller/subsystem/vote/proc/get_start_rows(client/C)
	var/trialmin = !!C?.holder && check_rights_for(C, R_ADMIN)
	var/list/rows = list(
		start_row("restart", "Restart", CONFIG_GET(flag/allow_vote_restart), trialmin),
		start_row("gamemode", "GameMode", CONFIG_GET(flag/allow_vote_mode), trialmin),
		start_row("map", "Map", CONFIG_GET(flag/allow_vote_map), trialmin),
	)
	if(trialmin)
		rows += list(list("id" = "custom", "name" = "Custom", "allowed" = TRUE, "can_start" = TRUE, "can_toggle" = FALSE))
	return rows

/datum/controller/subsystem/vote/proc/start_row(id, name, allowed, trialmin)
	return list("id" = id, "name" = name, "allowed" = allowed, "can_start" = trialmin || allowed, "can_toggle" = trialmin)

/datum/controller/subsystem/vote/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(!user?.client)
		return
	switch(action)
		if("vote")
			submit_vote(round(text2num("[params["index"]]")))
			ui.send_update()
		if("toggle")
			toggle_vote_type(user, params["type"])
			ui.send_update()
		if("start")
			INVOKE_ASYNC(src, PROC_REF(start_from_panel), user, params["type"])
		if("end_early")
			INVOKE_ASYNC(src, PROC_REF(end_vote_early), user)
		if("cancel")
			INVOKE_ASYNC(src, PROC_REF(cancel_vote), user)

/datum/controller/subsystem/vote/proc/toggle_vote_type(mob/user, vote_type)
	if(!user.client.holder || !check_rights_for(user.client, R_ADMIN))
		return
	switch(vote_type)
		if("restart")
			CONFIG_SET(flag/allow_vote_restart, !CONFIG_GET(flag/allow_vote_restart))
		if("gamemode")
			CONFIG_SET(flag/allow_vote_mode, !CONFIG_GET(flag/allow_vote_mode))
		if("map")
			CONFIG_SET(flag/allow_vote_map, !CONFIG_GET(flag/allow_vote_map))

/datum/controller/subsystem/vote/proc/start_from_panel(mob/user, vote_type)
	if(!(vote_type in list("restart", "gamemode", "map", "custom")))
		return
	var/allowed = FALSE
	switch(vote_type)
		if("restart")
			allowed = CONFIG_GET(flag/allow_vote_restart)
		if("gamemode")
			allowed = CONFIG_GET(flag/allow_vote_mode)
		if("map")
			allowed = CONFIG_GET(flag/allow_vote_map)
	if(!allowed && !user.client.holder)
		return
	initiate_vote(vote_type, user.key)
	show_vote(user.client)

/datum/controller/subsystem/vote/proc/end_vote_early(mob/user)
	if(!user.client.holder || !mode)
		return
	if(alert(user, "End this [mode] vote in 5 seconds?", "End Vote Early", "Yes", "No") != "Yes")
		return
	if(!mode)
		return
	// Shorten the period so the normal fire() countdown resolves the vote 5 seconds from now.
	var/new_period = world.time + 5 SECONDS - started_time
	if(new_period < (custom_vote_period || CONFIG_GET(number/vote_period)))
		custom_vote_period = new_period
		time_remaining = 5
	log_admin("[key_name(user)] ended the [mode] vote early.")
	message_admins("[key_name_admin(user)] ended the [mode] vote early.")
	to_world("\n<font color='purple'><b>The [mode == "storyteller" ? "gamemode" : mode] vote will end in 5 seconds!</b></font>")
	SStgui.update_uis(src)

/datum/controller/subsystem/vote/proc/cancel_vote(mob/user)
	if(!user.client.holder || !mode)
		return
	if(alert(user, "Are you sure you want to cancel this [mode] vote?", "Cancel Vote", "Yes", "No") != "Yes")
		return
	if(!mode)
		return
	if(mode == "storyteller")
		save_storyteller_vote_log(null, "cancelled")
	if(mode == "endround")
		GLOB.round_timer = world.time + ROUND_EXTENSION_TIME // admin cancels an endround, defaults to same as continue playing
	log_admin("[key_name(user)] canceled the [mode] vote.")
	message_admins("[key_name_admin(user)] canceled the [mode] vote.")
	SStgui.close_uis(src)
	reset()

/datum/controller/subsystem/vote/Topic(href, list/href_list, hsrc)
	if(!usr?.client)
		return
	show_vote(usr.client)

/datum/controller/subsystem/vote/proc/remove_action_buttons()
	for(var/v in generated_actions)
		var/datum/action/vote/V = v
		if(!QDELETED(V))
			V.remove_from_client()
			V.Remove(V.owner)
	generated_actions = list()

/mob/verb/vote()
	set category = "OOC"
	set name = "Vote"
	SSvote.show_vote(client)

/datum/action/vote
	name = "Vote!"
	button_icon_state = "vote"

/datum/action/vote/Trigger()
	if(owner)
		owner.vote()
		remove_from_client()
		Remove(owner)

/datum/action/vote/IsAvailable()
	return TRUE

/datum/action/vote/proc/remove_from_client()
	if(!owner)
		return
	if(owner.client)
		owner.client.player_details.player_actions -= src
	else if(owner.ckey)
		var/datum/player_details/P = GLOB.player_details[owner.ckey]
		if(P)
			P.player_actions -= src

#undef LAST_STORYTELLER_VOTE_LOG_FILE
#undef STORYTELLER_VOTE_MULTIPLIER_FILE
#undef STORYTELLER_VOTE_BASE_PERCENT
#undef STORYTELLER_OVERDUE_STEP_PERCENT
#undef STORYTELLER_OVERDUE_MAX_PERCENT
#undef STORYTELLER_WIN_COOLDOWN_PERCENT
#undef DEFAULT_VOTE_PANEL_REFRESH_INTERVAL
#undef STORYTELLER_VOTE_PANEL_REFRESH_INTERVAL
