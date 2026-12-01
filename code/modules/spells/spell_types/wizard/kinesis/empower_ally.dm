/datum/action/cooldown/spell/empower_ally
	button_icon = 'icons/mob/actions/classuniquespells/spellblade.dmi'
	name = "Empowered Strike"
	desc = "Drive force into an ally's next strike. It cannot be parried or dodged. Cannot be cast on yourself."
	button_icon_state = "empower_weapon"
	sound = 'sound/magic/antimagic.ogg'
	spell_color = GLOW_COLOR_KINESIS
	glow_intensity = GLOW_INTENSITY_LOW
	attunement_school = ASPECT_NAME_KINESIS

	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = FALSE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_UTILITY_BUFF

	invocations = list("Impelle!")
	invocation_type = INVOCATION_SHOUT

	charge_required = FALSE
	cooldown_time = 20 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_NONE

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

	supports_fellowship_snap = TRUE

/datum/action/cooldown/spell/empower_ally/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/caster = owner
	if(!istype(caster))
		return FALSE
	if(!ishuman(cast_on) || cast_on == caster)
		to_chat(caster, span_warning("That is not a valid target!"))
		return FALSE
	var/mob/living/carbon/human/target = cast_on
	if(target.has_status_effect(/datum/status_effect/buff/empowered_strike))
		to_chat(caster, span_warning("[target]'s next strike is already empowered!"))
		return FALSE
	target.apply_status_effect(/datum/status_effect/buff/empowered_strike)
	to_chat(target, span_notice("Force gathers behind my next strike."))
	to_chat(caster, span_notice("I drive force into [target]'s next strike."))
	return TRUE
