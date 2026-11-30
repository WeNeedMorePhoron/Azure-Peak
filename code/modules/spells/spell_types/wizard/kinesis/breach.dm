/datum/action/cooldown/spell/breach
	button_icon = 'icons/mob/actions/mage_kinesis.dmi'
	name = "Breach"
	expose_caster_on_deflect = FALSE
	desc = "Surrounds a 3x3 area with kinetic force. After a moment, force bursts up from the ground, striking at everyone and leaving them Vulnerable."
	button_icon_state = "crush"
	sound = 'sound/magic/repulse.ogg'
	spell_color = GLOW_COLOR_KINESIS
	glow_intensity = GLOW_INTENSITY_MEDIUM
	attunement_school = ASPECT_NAME_KINESIS

	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MAJOR_AOE

	invocations = list("Effringe!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_POKE
	charge_swingdelay_type = SWINGDELAY_PENALTY
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 8 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_MEDIUM
	displayed_damage = SPELL_DMG(80)

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

	impact_radius = 1
	var/fuse_time = 1.5 SECONDS
	var/breach_damage = SPELL_DMG(80)
	var/breach_intdamage_factor = 2
	var/vulnerable_duration = 3 SECONDS

/datum/action/cooldown/spell/breach/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE

	var/turf/center = get_turf(cast_on)
	if(!center)
		return FALSE

	if(!(center in get_hear(cast_range, get_turf(H))))
		to_chat(H, span_warning("I can't cast where I can't see!"))
		return FALSE

	for(var/turf/T as anything in get_impact_turfs(center))
		if(T.density)
			continue
		new /obj/effect/temp_visual/telegraph/breach(T, fuse_time)
	playsound(center, 'sound/magic/gravity.ogg', 60, TRUE, soundping = FALSE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(breach_detonate), center, H, impact_radius, breach_damage, breach_intdamage_factor, vulnerable_duration, src, name), fuse_time)
	return TRUE

/datum/action/cooldown/spell/breach/get_impact_turfs(atom/center)
	return get_visible_area_turfs(get_turf(center), impact_radius)

/proc/breach_detonate(turf/epicenter, mob/living/carbon/human/caster, radius, damage, intdamage_factor, vulnerable_duration, datum/action/cooldown/spell/guard_source, spell_name)
	if(!epicenter)
		return
	playsound(epicenter, 'sound/magic/repulse.ogg', 100, TRUE, soundping = FALSE)
	for(var/turf/T as anything in get_visible_area_turfs(epicenter, radius))
		new /obj/effect/temp_visual/kinetic_blast(T)
		for(var/mob/living/L in T.contents)
			if(L.anti_magic_check())
				L.visible_message(span_warning("The arcyne force dissipates around [L]!"))
				playsound(T, 'sound/magic/magic_nulled.ogg', 100)
				continue
			if(guard_source && !QDELETED(guard_source) && guard_source.spell_guard_check(L, TRUE))
				L.visible_message(span_warning("[L] stands firm against the breach!"))
				continue
			if(istype(caster) && !QDELETED(caster) && ishuman(L))
				if(arcyne_strike(caster, L, null, damage, caster.zone_selected, BCLASS_BLUNT, \
					spell_name = spell_name, damage_type = BRUTE, skip_animation = TRUE, \
					intdamage_factor = intdamage_factor, SPELL_STRIKE_SCALING) == ARCYNE_STRIKE_WARDED)
					continue
			else
				L.adjustBruteLoss(SPELL_DMG_VS(L, damage))
				SEND_SIGNAL(L, COMSIG_ATOM_WAS_ATTACKED, caster, damage)
			L.apply_status_effect(/datum/status_effect/debuff/vulnerable, vulnerable_duration)
			to_chat(L, span_userdanger("Force bursts up beneath me!"))
			new /obj/effect/temp_visual/spell_impact(get_turf(L), GLOW_COLOR_KINESIS, SPELL_IMPACT_MEDIUM)

/obj/effect/temp_visual/telegraph/breach
	light_color = GLOW_COLOR_KINESIS
	fade_in = TRUE
