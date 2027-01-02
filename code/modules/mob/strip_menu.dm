/datum/strip_menu
	var/atom/movable/owner

/datum/strip_menu/New(atom/movable/owner)
	. = ..()
	src.owner = owner
	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_deleted))

/datum/strip_menu/Destroy(force)
	SStgui.close_uis(src)
	owner = null
	return ..()

/datum/strip_menu/proc/on_owner_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/strip_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "StripMenu", owner.name)
		ui.open()

/datum/strip_menu/ui_state(mob/user)
	return GLOB.tgui_always_state

/datum/strip_menu/ui_status(mob/user, datum/ui_state/state)
	if(QDELETED(owner))
		return UI_CLOSE
	if(!in_reach(user))
		return get_dist(user, owner) <= 3 ? UI_DISABLED : UI_CLOSE
	if(user.incapacitated())
		return UI_UPDATE
	return UI_INTERACTIVE

/datum/strip_menu/ui_close(mob/user)
	. = ..()
	if(!QDELETED(src))
		qdel(src)

/datum/strip_menu/ui_data(mob/user)
	return list(
		"loot" = get_loot_options(),
		"groups" = get_slot_groups(),
	)

/datum/strip_menu/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	INVOKE_ASYNC(src, PROC_REF(run_action), ui.user, action, params)

/datum/strip_menu/proc/run_action(mob/user, action, list/params)
	handle_action(user, action, params)
	if(!QDELETED(src))
		SStgui.update_uis(src)

/datum/strip_menu/proc/in_reach(mob/user)
	return user.Adjacent(owner)

/datum/strip_menu/proc/get_loot_options()
	return list()

/datum/strip_menu/proc/get_slot_groups()
	return list()

/datum/strip_menu/proc/handle_action(mob/user, action, list/params)
	return

/datum/strip_menu/proc/slot_row(label, obj/item/worn, slot, obscured = FALSE, hand = null, action = "item")
	return list(
		"label" = label,
		"item" = (!obscured && worn && !(worn.item_flags & ABSTRACT)) ? worn.name : null,
		"obscured" = obscured,
		"action" = action,
		"slot" = slot,
		"hand" = hand,
	)

/mob/proc/open_strip_menu(atom/movable/target, menu_type)
	for(var/datum/tgui/open_ui as anything in tgui_open_uis)
		var/datum/strip_menu/open_menu = open_ui.src_object
		if(istype(open_menu) && open_menu.owner == target)
			open_menu.ui_interact(src, open_ui)
			return
	var/datum/strip_menu/menu = new menu_type(target)
	menu.ui_interact(src)
	if(!length(menu.open_uis))
		qdel(menu)

/datum/strip_menu/human

/datum/strip_menu/human/get_loot_options()
	. = list()
	var/mob/living/carbon/human/target = owner
	if(!target.is_unclaimed_corpse())
		return
	var/has_fabric = FALSE
	var/has_smelt = FALSE
	for(var/obj/item/carried in (target.get_equipped_items(TRUE) + target.held_items))
		if(carried.item_flags & ABSTRACT)
			continue
		if(carried.is_salvageable())
			has_fabric = TRUE
		if(carried.is_smeltable())
			has_smelt = TRUE
		if(has_fabric && has_smelt)
			break
	. += list(list("label" = "Loot Everything", "filter" = LOOT_FILTER_ALL))
	if(has_fabric)
		. += list(list("label" = "Loot Fabric", "filter" = LOOT_FILTER_FABRIC))
	if(has_smelt)
		. += list(list("label" = "Loot Smeltable", "filter" = LOOT_FILTER_SMELT))

/datum/strip_menu/human/get_slot_groups()
	var/mob/living/carbon/human/target = owner
	var/list/obscured = target.check_obscured_slots()
	var/list/groups = list()

	var/list/restraints = list()
	if(target.handcuffed)
		restraints += list(slot_row("Arms", target.handcuffed, SLOT_HANDCUFFED))
	if(target.legcuffed)
		restraints += list(slot_row("Legs", target.legcuffed, SLOT_LEGCUFFED))
	if(length(restraints))
		groups += list(restraints)

	var/list/hands = list()
	for(var/i in 1 to length(target.held_items))
		hands += list(slot_row(target.get_held_index_name(i), target.get_item_for_held_index(i), SLOT_HANDS, hand = i))
	groups += list(hands)

	groups += list(list(
		slot_row("Head", target.head, SLOT_HEAD, (SLOT_HEAD in obscured)),
		slot_row("Mask", target.wear_mask, SLOT_WEAR_MASK, (SLOT_WEAR_MASK in obscured)),
		slot_row("Mouth", target.mouth, SLOT_MOUTH, (SLOT_MOUTH in obscured)),
		slot_row("Neck", target.wear_neck, SLOT_NECK, (SLOT_NECK in obscured)),
	))
	groups += list(list(
		slot_row("Cloak", target.cloak, SLOT_CLOAK, (SLOT_CLOAK in obscured)),
		slot_row("Back", target.backr, SLOT_BACK_R, (SLOT_BACK_R in obscured)),
		slot_row("Back", target.backl, SLOT_BACK_L, (SLOT_BACK_L in obscured)),
	))
	groups += list(list(
		slot_row("Armor", target.wear_armor, SLOT_ARMOR, (SLOT_ARMOR in obscured)),
		slot_row("Shirt", target.wear_shirt, SLOT_SHIRT, (SLOT_SHIRT in obscured)),
		slot_row("Gloves", target.gloves, SLOT_GLOVES, (SLOT_GLOVES in obscured)),
		slot_row("Ring", target.wear_ring, SLOT_RING, (SLOT_RING in obscured)),
		slot_row("Wrists", target.wear_wrists, SLOT_WRISTS, (SLOT_WRISTS in obscured)),
	))
	groups += list(list(
		slot_row("Belt", target.belt, SLOT_BELT, (SLOT_BELT in obscured)),
		slot_row("Hip", target.beltr, SLOT_BELT_R, (SLOT_BELT_R in obscured)),
		slot_row("Hip", target.beltl, SLOT_BELT_L, (SLOT_BELT_L in obscured)),
	))
	groups += list(list(
		slot_row("Trousers", target.wear_pants, SLOT_PANTS, (SLOT_PANTS in obscured)),
		slot_row("Boots", target.shoes, SLOT_SHOES, (SLOT_SHOES in obscured)),
	))

#ifdef MATURESERVER
	if(get_location_accessible(target, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
		var/list/underwear_row = slot_row("Underwear", target.underwear, null, action = "underwear")
		var/list/legwear_row = slot_row("Legwear", target.legwear_socks, null, action = "legwear")
		if(underwear_row["item"])
			underwear_row["item"] = "Remove"
		if(legwear_row["item"])
			legwear_row["item"] = "Remove"
		groups += list(list(underwear_row, legwear_row))
#endif
	return groups

/datum/strip_menu/human/handle_action(mob/user, action, list/params)
	var/mob/living/carbon/human/target = owner
	if(!user.canUseTopic(target, BE_CLOSE, NO_DEXTERITY))
		return
	switch(action)
		if("loot")
			var/loot_filter = params["filter"]
			if(!(loot_filter in list(LOOT_FILTER_ALL, LOOT_FILTER_FABRIC, LOOT_FILTER_SMELT)))
				return
			user.stripPanelUnequipAll(target, loot_filter)
		if("item")
			handle_slot(user, target, params["slot"], params["hand"])
		if("underwear")
			target.strip_underwear(user)
		if("legwear")
			target.strip_legwear(user)

/datum/strip_menu/human/proc/handle_slot(mob/user, mob/living/carbon/human/target, slot, hand)
	var/static/list/strippable_slots = list(
		SLOT_HANDCUFFED, SLOT_LEGCUFFED, SLOT_HANDS,
		SLOT_HEAD, SLOT_WEAR_MASK, SLOT_MOUTH, SLOT_NECK,
		SLOT_CLOAK, SLOT_BACK_R, SLOT_BACK_L,
		SLOT_ARMOR, SLOT_SHIRT, SLOT_GLOVES, SLOT_RING, SLOT_WRISTS,
		SLOT_BELT, SLOT_BELT_R, SLOT_BELT_L,
		SLOT_PANTS, SLOT_SHOES,
	)
	if(!(slot in strippable_slots))
		return
	if(slot in target.check_obscured_slots(TRUE))
		to_chat(user, span_warning("I can't reach that! Something is covering it."))
		return
	var/obj/item/worn
	var/where = slot
	if(slot == SLOT_HANDS)
		if(!isnum(hand) || hand < 1 || hand > length(target.held_items))
			return
		worn = target.get_item_for_held_index(hand)
		where = list(slot, hand)
	else
		worn = target.get_item_by_slot(slot)
	if(!worn)
		if(slot != SLOT_HANDCUFFED && slot != SLOT_LEGCUFFED)
			user.stripPanelEquip(worn, target, where)
		return
	if(!(worn.item_flags & ABSTRACT))
		user.stripPanelUnequip(worn, target, where)

/mob/living/carbon/human/proc/can_strip_underwear(mob/user)
	if(NO_UNDERWEAR in dna.species.species_traits)
		return FALSE
	if(!get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
		to_chat(user, span_warning("I can't reach that! Something is covering it."))
		return FALSE
	return TRUE

/mob/living/carbon/human/proc/strip_underwear(mob/user)
	if(!can_strip_underwear(user) || !underwear)
		return
	var/obj/item/undies/worn = underwear
	user.visible_message(span_warning("[user] starts taking off [src]'s [worn.name]."), span_warning("I start taking off [src]'s [worn.name]..."))
	if(!do_after(user, 5 SECONDS, needhand = TRUE, target = src) || underwear != worn)
		return
	var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
	chest.remove_bodypart_feature(worn.undies_feature)
	underwear = null
	worn.forceMove(get_turf(src))
	if(iscarbon(user))
		user.put_in_hands(worn)

/mob/living/carbon/human/proc/strip_legwear(mob/user)
	if(!can_strip_underwear(user) || !legwear_socks)
		return
	var/obj/item/legwears/worn = legwear_socks
	user.visible_message(span_warning("[user] starts taking off [src]'s [worn.name]."), span_warning("I start taking off [src]'s [worn.name]..."))
	if(!do_after(user, 5 SECONDS, needhand = TRUE, target = src) || legwear_socks != worn)
		return
	var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
	chest.remove_bodypart_feature(worn.legwears_feature)
	legwear_socks = null
	worn.forceMove(get_turf(src))
	if(iscarbon(user))
		user.put_in_hands(worn)

/datum/strip_menu/corgi

/datum/strip_menu/corgi/get_slot_groups()
	var/mob/living/simple_animal/pet/dog/corgi/target = owner
	return list(list(
		slot_row("Head", target.inventory_head, BODY_ZONE_HEAD),
		slot_row("Back", target.inventory_back, "back"),
	))

/datum/strip_menu/corgi/handle_action(mob/user, action, list/params)
	var/mob/living/simple_animal/pet/dog/corgi/target = owner
	if(action != "item" || !user.canUseTopic(target, BE_CLOSE, FALSE, NO_TK))
		return
	if(istype(target, /mob/living/simple_animal/pet/dog/corgi/puppy))
		to_chat(user, span_warning("I can't fit this on [target]!"))
		return
	switch(params["slot"])
		if(BODY_ZONE_HEAD)
			if(target.inventory_head)
				target.take_worn_item(user, BODY_ZONE_HEAD)
			else
				target.place_on_head(user.get_active_held_item(), user)
		if("back")
			if(target.inventory_back)
				target.take_worn_item(user, "back")
			else
				target.place_on_back(user.get_active_held_item(), user)

/datum/strip_menu/dullahan_head

/datum/strip_menu/dullahan_head/in_reach(mob/user)
	return user.is_holding(owner) || get_turf(owner) == get_turf(user)

/datum/strip_menu/dullahan_head/get_slot_groups()
	var/obj/item/bodypart/head/dullahan/target = owner
	var/obj/item/head_item = target.head_items["[SLOT_HEAD]"]
	var/hidden_slots = NONE
	if(head_item)
		hidden_slots |= head_item.flags_inv
		if(target.transparent_protection)
			hidden_slots |= head_item.transparent_protection
	return list(list(
		slot_row("Head", head_item, "[SLOT_HEAD]"),
		slot_row("Mask", target.head_items["[SLOT_WEAR_MASK]"], "[SLOT_WEAR_MASK]", !!(hidden_slots & HIDEMASK)),
	))

/datum/strip_menu/dullahan_head/handle_action(mob/user, action, list/params)
	var/obj/item/bodypart/head/dullahan/target = owner
	var/slot = params["slot"]
	if(action != "item" || !in_reach(user) || !(slot in list("[SLOT_HEAD]", "[SLOT_WEAR_MASK]")))
		return
	var/obj/item/worn = target.head_items[slot]
	if(!worn)
		target.dropped_equip(slot, user)
	else if(!(worn.item_flags & ABSTRACT))
		target.dropped_unequip(slot, user)
