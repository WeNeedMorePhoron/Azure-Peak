/datum/action/cooldown/spell/kinetic_pulse
	button_icon = 'icons/mob/actions/mage_kinesis.dmi'
	name = "Kinetic Pulse"
	expose_caster_on_deflect = FALSE
	desc = "Gather force around yourself or a fellowship member. After a moment it bursts outward, striking everyone else nearby and knocking them back a step."
	button_icon_state = "gravity_anchor"
	sound = 'sound/magic/gravity.ogg'
	spell_color = GLOW_COLOR_KINESIS
	glow_intensity = GLOW_INTENSITY_MEDIUM
	attunement_school = ASPECT_NAME_KINESIS

	click_to_activate = TRUE
	self_cast_possible = TRUE
	cast_range = 7

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MINOR_AOE

	invocations = list("Pelle!")
	invocation_type = INVOCATION_SHOUT

	charge_required = FALSE
	cooldown_time = 15 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_MEDIUM
	displayed_damage = SPELL_DMG(30)

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

	supports_fellowship_snap = TRUE

	impact_radius = 1
	var/fuse_time = TELEGRAPH_DODGEABLE
	var/redraw_interval = 2
	var/pulse_damage = SPELL_DMG(30)
	var/push_dist = 1

/datum/action/cooldown/spell/kinetic_pulse/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	if(!isliving(cast_on))
		to_chat(H, span_warning("That is not a valid target!"))
		return FALSE
	var/mob/living/anchor = cast_on
	if(anchor != H && !shares_fellowship(H, anchor))
		to_chat(H, span_warning("[anchor] shares no bond with me!"))
		return FALSE
	playsound(get_turf(anchor), 'sound/magic/gravity.ogg', 60, TRUE, soundping = FALSE)
	INVOKE_ASYNC(src, PROC_REF(windup_and_pulse), anchor)
	return TRUE

/datum/action/cooldown/spell/kinetic_pulse/get_impact_turfs(atom/center)
	return get_visible_area_turfs(get_turf(center), impact_radius)

/datum/action/cooldown/spell/kinetic_pulse/proc/windup_and_pulse(mob/living/anchor)
	var/list/indicator = list()
	var/turf/last_turf
	var/elapsed = 0
	while(elapsed < fuse_time)
		if(QDELETED(src) || QDELETED(anchor))
			QDEL_LIST(indicator)
			return
		var/turf/here = get_turf(anchor)
		if(here != last_turf)
			last_turf = here
			QDEL_LIST(indicator)
			for(var/turf/T as anything in get_impact_turfs(here))
				if(!T.density)
					indicator += new /obj/effect/temp_visual/telegraph/kinetic_pulse(T, fuse_time - elapsed)
		sleep(redraw_interval)
		elapsed += redraw_interval
	QDEL_LIST(indicator)
	pulse(anchor)

/datum/action/cooldown/spell/kinetic_pulse/proc/pulse(mob/living/anchor)
	var/mob/living/carbon/human/H = owner
	var/turf/center = get_turf(anchor)
	if(!center)
		return
	playsound(center, 'sound/magic/repulse.ogg', 100, TRUE, soundping = FALSE)
	var/list/targets = list()
	for(var/turf/T as anything in get_impact_turfs(center))
		new /obj/effect/temp_visual/kinetic_blast(T)
		for(var/mob/living/L in T.contents)
			if(L != anchor)
				targets += L
	for(var/mob/living/L as anything in targets)
		if(L.anti_magic_check())
			L.visible_message(span_warning("The arcyne force dissipates around [L]!"))
			playsound(get_turf(L), 'sound/magic/magic_nulled.ogg', 100)
			continue
		if(spell_guard_check(L, TRUE))
			L.visible_message(span_warning("[L] stands firm against the pulse!"))
			continue
		if(istype(H) && ishuman(L))
			if(arcyne_strike(H, L, null, pulse_damage, H.zone_selected, BCLASS_BLUNT, \
				spell_name = name, damage_type = BRUTE, skip_animation = TRUE, \
				SPELL_STRIKE_SCALING) == ARCYNE_STRIKE_WARDED)
				continue
		else
			L.adjustBruteLoss(SPELL_DMG_VS(L, pulse_damage))
			SEND_SIGNAL(L, COMSIG_ATOM_WAS_ATTACKED, H, pulse_damage)
		var/push_dir = get_dir(center, L) || pick(GLOB.cardinals)
		L.safe_throw_at(get_ranged_target_turf(L, push_dir, push_dist), push_dist, 1, H, force = MOVE_FORCE_STRONG)
		to_chat(L, span_userdanger("A pulse of force throws me back!"))
		new /obj/effect/temp_visual/spell_impact(get_turf(L), GLOW_COLOR_KINESIS, SPELL_IMPACT_MEDIUM)

/obj/effect/temp_visual/telegraph/kinetic_pulse
	light_color = GLOW_COLOR_KINESIS
