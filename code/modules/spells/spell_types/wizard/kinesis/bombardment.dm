/datum/action/cooldown/spell/bombardment
	button_icon = 'icons/mob/actions/mage_kinesis.dmi'
	name = "Bombardment"
	expose_caster_on_deflect = FALSE
	desc = "Rain breaches down across a wide area. Each strikes a 3x3 area after a moment and leaves those struck Vulnerable. No one is struck more than once."
	button_icon_state = "crush"
	sound = 'sound/magic/repulse.ogg'
	spell_color = GLOW_COLOR_KINESIS
	glow_intensity = GLOW_INTENSITY_VERY_HIGH
	attunement_school = ASPECT_NAME_KINESIS

	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_ULTIMATE

	invocations = list("Effringe Omnia!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_HEAVY
	charge_swingdelay_type = SWINGDELAY_PENALTY
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_HEAVY
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 60 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_impact_intensity = SPELL_IMPACT_HIGH
	displayed_damage = SPELL_DMG(80)

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

	impact_radius = 4
	var/area_radius = 3
	var/beam_radius = 1
	var/beam_count = 16
	var/beam_fuse = 1.5 SECONDS
	var/beam_damage = SPELL_DMG(80)
	var/vulnerable_duration = 2 SECONDS

/datum/action/cooldown/spell/bombardment/cast(atom/cast_on)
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

	var/list/candidates = list()
	for(var/turf/T as anything in get_visible_area_turfs(center, area_radius))
		if(!T.density)
			candidates += T
	if(!length(candidates))
		return FALSE

	center.visible_message(span_boldwarning("Force gathers in the air above!"))
	playsound(center, 'sound/magic/gravity.ogg', 80, TRUE, soundping = FALSE)

	var/list/struck = list()
	var/list/pool = candidates.Copy()
	var/delay = 0
	for(var/i in 1 to beam_count)
		if(!length(pool))
			pool = candidates.Copy()
		addtimer(CALLBACK(src, PROC_REF(drop_beam), pick_n_take(pool), struck), delay)
		delay += rand(2, 4)
	return TRUE

/datum/action/cooldown/spell/bombardment/proc/drop_beam(turf/beam_center, list/struck)
	if(QDELETED(src) || QDELETED(owner))
		return
	for(var/turf/T as anything in get_visible_area_turfs(beam_center, beam_radius))
		if(!T.density)
			new /obj/effect/temp_visual/telegraph/breach(T, beam_fuse)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(breach_detonate), beam_center, owner, beam_radius, beam_damage, vulnerable_duration, src, name, struck), beam_fuse)
