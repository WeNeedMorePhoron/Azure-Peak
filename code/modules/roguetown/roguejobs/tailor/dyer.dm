GLOBAL_LIST_INIT(pridelist, list("Rainbow" = "#fcfcfc"))
GLOBAL_LIST_EMPTY(used_colors)

// DYE BIN

/obj/machinery/gear_painter
	name = "Dye Station"
	desc = "A station to give your apparel a fresh new color! Recommended to use with white items for best results."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "dyestation"
	density = TRUE
	anchored = TRUE
	var/atom/movable/inserted
	var/list/active_colors = list("color" = "#FFFFFF", "detail" = "#FFFFFF", "altdetail" = "#FFFFFF")
	var/list/preview_containers = list()
	var/list/allowed_types = list(
			/obj/item/clothing,
			/obj/item/rogueweapon,
			/obj/item/storage,
			/obj/item/bedroll,
			/obj/item/flowercrown,
			/obj/item/legwears,
			/obj/item/undies,
			/obj/item/natural/cloth,
			/obj/item/caparison,
			/obj/item/reagent_containers/glass/bottle/clayvase,
			/obj/item/reagent_containers/glass/bottle/clayfancyvase,
			/obj/item/reagent_containers/glass/cup/claycup,
			/obj/item/reagent_containers/glass/bottle/claybottle,
			/obj/item/roguestatue/clay,
			/obj/item/roguestatue/glass,
			/obj/item/natural/clay/porcelain,
			/obj/item/clothing/neck/roguetown/carved/porcelainamulet,
			/obj/item/clothing/ring/porcelain,
			/obj/item/clothing/head/roguetown/circlet/carvedgem/porcelain,
			/obj/item/reagent_containers/glass/cup/carved/porcelainfancy,
			/obj/item/reagent_containers/glass/cup/carved/porcelain,
			/obj/item/reagent_containers/glass/bowl/carved/porcelain,
			/obj/item/kitchen/spoon/carved/porcelain,
			/obj/item/kitchen/fork/carved/porcelain,
			/obj/item/cooking/platter/carved/porcelain,
			/obj/item/reagent_containers/glass/bucket/pot/porcelain,
			/obj/item/reagent_containers/glass/bottle/claytallbaked,
			/obj/item/reagent_containers/glass/bottle/clayfootbaked,
			/obj/item/reagent_containers/glass/bottle/claybamanabaked,
			/obj/item/reagent_containers/glass/bottle/clayamphorabaked,
			/obj/item/reagent_containers/glass/bottle/clayskinnybaked,
			/obj/item/reagent_containers/glass/carafe/porcelain
			)

/obj/machinery/gear_painter/Initialize(mapload)
	..()
	GLOB.used_colors |= COLOR_MAP
	GLOB.used_colors |= GLOB.pridelist

/obj/machinery/gear_painter/Destroy()
	clear_all_previews()
	if(inserted)
		inserted.forceMove(drop_location())
	return ..()

/obj/machinery/gear_painter/attackby(obj/item/I, mob/living/user)
	if(istype(I, /obj/item/rogueweapon) && user.cmode)
		return ..()
	if(inserted)
		to_chat(user, span_warning("Something is already inside!"))
		return ..()
	if(!is_type_in_list(I, allowed_types))
		to_chat(user, span_warning("[I] cannot be dyed!"))
		return ..()
	if(istype(I, /obj/item/rogueweapon) && !I.detail_tag)
		to_chat(user, span_warning("[I] cannot be dyed!"))
		return ..()
	if(!user.transferItemToLoc(I, src))
		to_chat(user, span_warning("[I] is stuck to your hand!"))
		return ..()

	user.visible_message(span_notice("[user] inserts [I] into [src]'s receptable."))

	inserted = I
	refresh_windows()
	ui_interact(user)

/obj/machinery/gear_painter/AllowDrop()
	return FALSE

/obj/machinery/gear_painter/attack_hand(mob/living/user)
	ui_interact(user)

/obj/machinery/gear_painter/proc/pick_from_wheel(mob/user, current_color)
	var/picked = color_pick_sanitized(user, "Choose your dye:", "Dyes", current_color)
	if(!picked)
		return null
	picked = sanitize_hexcolor(picked, 6, TRUE)
	return (picked == "#000000") ? "#FFFFFF" : picked

/obj/machinery/gear_painter/proc/pick_from_presets(mob/user)
	var/list/colors_to_pick = list()
	if(GLOB.lordprimary)
		colors_to_pick["Primary Keep Color"] = GLOB.lordprimary
	if(GLOB.lordsecondary)
		colors_to_pick["Secondary Keep Color"] = GLOB.lordsecondary
	colors_to_pick += GLOB.used_colors.Copy()
	var/picked = tgui_input_list(user, "Choose your dye:", "Dyes", colors_to_pick)
	if(!picked)
		return null
	return colors_to_pick[picked]

/obj/machinery/gear_painter/proc/pick_dye(mob/user, channel, use_wheel)
	var/picked = use_wheel ? pick_from_wheel(user, active_colors[channel]) : pick_from_presets(user)
	if(!picked || QDELETED(src))
		return
	active_colors[channel] = picked
	refresh_windows()

/obj/machinery/gear_painter/proc/channel_available(channel)
	var/obj/item/inserted_item = inserted
	if(!inserted_item)
		return FALSE
	switch(channel)
		if("color")
			return !istype(inserted_item, /obj/item/rogueweapon)
		if("detail")
			return !!inserted_item.detail_color
		if("altdetail")
			return !!inserted_item.altdetail_color
	return FALSE

/obj/machinery/gear_painter/proc/paint_channel(channel, clear = FALSE)
	var/obj/item/inserted_item = inserted
	var/new_color = clear ? "#FFFFFF" : active_colors[channel]
	switch(channel)
		if("color")
			if(clear)
				inserted_item.remove_atom_colour(FIXED_COLOUR_PRIORITY)
			else
				inserted_item.add_atom_colour(new_color, FIXED_COLOUR_PRIORITY)
		if("detail")
			inserted_item.detail_color = new_color
		if("altdetail")
			inserted_item.altdetail_color = new_color
	inserted_item.update_icon()
	if(channel == "color")
		if(!clear && inserted_item.glaze_bonus_pct > 0 && !inserted_item.glazed)
			inserted_item.glazed = TRUE
	else if(inserted_item.look_icon_state)
		inserted_item.refresh_detail_overlay()
	playsound(src, "bubbles", 50, 1)

/obj/machinery/gear_painter/ui_interact(mob/user, datum/tgui/ui)
	if(!is_operational())
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DyeStation", name)
		ui.open()

/obj/machinery/gear_painter/ui_data(mob/user)
	return list(
		"item" = inserted?.name,
		"previews" = get_previews(user),
		"channels" = list(
			channel_data("color", "Color"),
			channel_data("detail", "Detail Color"),
			channel_data("altdetail", "Alt. Detail Color"),
		),
	)

/obj/machinery/gear_painter/proc/channel_data(channel, label)
	return list(
		"id" = channel,
		"name" = label,
		"color" = active_colors[channel],
		"available" = channel_available(channel),
	)

/obj/machinery/gear_painter/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action == "eject")
		if(!inserted)
			return
		inserted.forceMove(drop_location())
		inserted = null
		refresh_windows()
		return
	var/channel = params["channel"]
	if(!channel_available(channel))
		return
	switch(action)
		if("wheel")
			INVOKE_ASYNC(src, PROC_REF(pick_dye), ui.user, channel, TRUE)
		if("preset")
			INVOKE_ASYNC(src, PROC_REF(pick_dye), ui.user, channel, FALSE)
		if("apply")
			paint_channel(channel)
			return TRUE
		if("clear")
			paint_channel(channel, clear = TRUE)
			return TRUE

/obj/machinery/gear_painter/ui_close(mob/user)
	. = ..()
	clear_previews(user)
	for(var/mob/viewer as anything in preview_containers)
		if(QDELETED(viewer) || !viewer.client)
			clear_previews(viewer)

/obj/machinery/gear_painter/proc/refresh_windows()
	clear_all_previews()
	SStgui.update_uis(src)

/obj/machinery/gear_painter/proc/clear_all_previews()
	for(var/mob/viewer as anything in preview_containers)
		clear_previews(viewer)

/obj/machinery/gear_painter/proc/clear_previews(mob/viewer)
	for(var/atom/movable/screen/container as anything in preview_containers[viewer])
		viewer?.remove_appearance(container)
		qdel(container)
	preview_containers -= viewer

/obj/machinery/gear_painter/proc/preview_layer(file, state, layer_color)
	var/mutable_appearance/layer = mutable_appearance(file, state)
	layer.dir = SOUTH
	layer.appearance_flags = RESET_COLOR
	if(layer_color)
		layer.color = layer_color
	return layer

/obj/machinery/gear_painter/proc/preview_stack()
	var/mutable_appearance/stack = mutable_appearance()
	stack.dir = SOUTH
	return stack

/obj/machinery/gear_painter/proc/get_previews(mob/user)
	. = list()
	if(!inserted)
		return
	if(!preview_containers[user])
		var/list/containers = list()
		for(var/mutable_appearance/preview as anything in build_previews(inserted))
			var/atom/movable/screen/container = user.send_appearance(preview, duration = 0)
			if(container)
				containers += container
		preview_containers[user] = containers
	for(var/atom/movable/screen/container as anything in preview_containers[user])
		. += "\ref[container]"

/obj/machinery/gear_painter/proc/build_previews(obj/item/preview_item)
	var/is_weapon = istype(preview_item, /obj/item/rogueweapon)
	var/activecolor = active_colors["color"]
	var/activecolor_detail = active_colors["detail"]
	var/activecolor_altdetail = active_colors["altdetail"]
	var/has_detail = preview_item.detail_tag && preview_item.detail_color
	var/has_altdetail = preview_item.altdetail_tag && preview_item.altdetail_color

	var/mutable_appearance/item_preview = preview_stack()
	item_preview.overlays += preview_layer(preview_item.icon, preview_item.icon_state, is_weapon ? null : activecolor)
	if(has_detail)
		item_preview.overlays += preview_layer(preview_item.icon, "[preview_item.icon_state][preview_item.detail_tag]", activecolor_detail)
	if(has_altdetail)
		item_preview.overlays += preview_layer(preview_item.icon, "[preview_item.icon_state][preview_item.altdetail_tag]", activecolor_altdetail)

	. = list(item_preview)

	if(!istype(preview_item, /obj/item/clothing))
		return
	var/obj/item/clothing/clothing_item = preview_item
	var/mob_icon_to_use = clothing_item.mob_overlay_icon
	if(!mob_icon_to_use)
		return

	var/worn_state = clothing_item.icon_state
	var/mutable_appearance/worn_preview = preview_stack()
	worn_preview.overlays += preview_layer(mob_icon_to_use, worn_state, activecolor)
	if(has_detail)
		worn_preview.overlays += preview_layer(mob_icon_to_use, "[worn_state][preview_item.detail_tag]", activecolor_detail)
	if(has_altdetail)
		worn_preview.overlays += preview_layer(mob_icon_to_use, "[worn_state][preview_item.altdetail_tag]", activecolor_altdetail)

	var/sleeved = clothing_item.sleeved
	if(sleeved && icon_exists(sleeved, worn_state))
		if(icon_exists(sleeved, "r_[worn_state]"))
			worn_preview.overlays += preview_layer(sleeved, "r_[worn_state]", activecolor)
		if(icon_exists(sleeved, "l_[worn_state]"))
			worn_preview.overlays += preview_layer(sleeved, "l_[worn_state]", activecolor)
		if(has_detail && clothing_item.sleeved_detail)
			if(icon_exists(sleeved, "r_[worn_state][preview_item.detail_tag]"))
				worn_preview.overlays += preview_layer(sleeved, "r_[worn_state][preview_item.detail_tag]", activecolor_detail)
			if(icon_exists(sleeved, "l_[worn_state][preview_item.detail_tag]"))
				worn_preview.overlays += preview_layer(sleeved, "l_[worn_state][preview_item.detail_tag]", activecolor_detail)

	. += worn_preview

// PAINTBRUSH

/obj/item/dye_brush
	icon = 'icons/roguetown/items/misc.dmi'
	name = "dye brush"
	desc = "A sizable brush made of the finest mane-hairs. Thick dye adheres to it well."
	icon_state = "dbrush"
	w_class = WEIGHT_CLASS_SMALL
	dropshrink = 0.7
	grid_width = 32
	grid_height = 32

	var/dye = null

/obj/item/dye_brush/update_icon()
	if(dye)
		var/mutable_appearance/M = mutable_appearance('icons/roguetown/items/misc.dmi', "dbrush_colour")
		M.color = dye
		M.alpha = 150
		add_overlay(M)
	else
		cut_overlays()

/obj/item/dye_brush/examine(mob/user)
	. = ..()

	if(dye)
		. += span_notice("It is currently lathering <font color=[dye]>paint</font>.")
	else
		. += span_notice("Use in active hand to pick a paint.")

/obj/item/dye_brush/attack_self(mob/user)
	..()

	if(dye)
		to_chat(user, span_warning("[src] is already carrying <font color=[dye]>dye</font>. I need to wash it."))
		return

	var/choice_mode = alert(user, "Input Choice", "Brush Dye", "Color Wheel", "Color Preset")
	if(choice_mode == "Color Preset")
		var/list/presets = COLOR_MAP
		presets += GLOB.pridelist

		var/picked = tgui_input_list(user, "Choose your dye:", "Dyes", null|presets)
		if(!picked)
			return

		dye = presets[picked]
	else
		var/hexdye = sanitize_hexcolor(color_pick_sanitized(user, "Choose your dye:", "Dyes", dye), 6, TRUE)
		if(hexdye == "#000000")
			return
		dye = hexdye

	update_icon()

/obj/item/dye_brush/pre_attack(atom/A, mob/living/user, params)
	if(..())
		return TRUE
	var/obj/item/target = A
	if(!istype(target) || target.glazed || !target.icon)
		return FALSE

	var/static/list/glaze_finishes = list(
		"Clear glaze" = "glazed",
		"Kintsugi glaze" = "shattergold",
		"Lakkarian glaze" = "naled"
	)

	var/list/choices = list()
	for(var/finish in glaze_finishes)
		if(icon_exists(target.icon, "[target.icon_state]_[glaze_finishes[finish]]"))
			choices += finish
	if(!length(choices))
		return FALSE

	if(target.reagents && target.reagents.total_volume)
		to_chat(user, span_notice("I can't glaze [target] while it has liquid in it."))
		return TRUE

	var/choice = choices[1]
	if(length(choices) > 1)
		choice = tgui_input_list(user, "Which finish shall I glaze [target] with?", "Glazing", choices)
	if(!choice)
		return TRUE

	if(QDELETED(target) || target.glazed || !in_range(target, user))
		return TRUE

	if(!do_after(user, 3 SECONDS, target = target))
		return TRUE
	if(target.glazed)
		return TRUE

	target.glazed = TRUE
	target.glaze_suffix = glaze_finishes[choice]
	target.glaze_bonus_flat = rand(5, 15)
	target.icon_state = "[target.icon_state]_[target.glaze_suffix]"
	target.update_icon()
	playsound(loc, "sound/foley/scrubbing[pick(1,2)].ogg", 60, TRUE)
	user.visible_message(span_notice("[user] glazes [target]."), \
		span_notice("I glaze [target] with [LOWER_TEXT(choice)]."))
	return TRUE

/obj/item/dye_brush/attack_turf(turf/T, mob/living/user)
	if(!iswallturf(T))
		return
	if(!dye)
		to_chat(user, span_warning("[src] has no dye!"))
		return
	if(T.color)
		to_chat(user, span_warning("[T] is already painted by a <font color=[T.color]>dye</font>!"))
		return

	if(!do_after(user, 6 SECONDS, TRUE, T))
		return
	user.visible_message(span_notice("[user] finishes <font color=[dye]>painting</font> [T]."), \
		span_notice("I finish <font color=[dye]>painting</font> [T].")
	)
	playsound(loc,"sound/foley/scrubbing[pick(1,2)].ogg", 60, TRUE)
	T.color = dye

	..()

/obj/item/dye_brush/attack_obj(obj/O, mob/living/user)
	if(!isstructure(O))
		return
	if(!dye)
		to_chat(user, span_warning("[src] has no dye!"))
		return
	if(O.color)
		to_chat(user, span_warning("[O] is already painted by a <font color=[O.color]>dye</font>!"))
		return

	if(!do_after(user, 3 SECONDS, TRUE, O))
		return
	user.visible_message(span_notice("[user] finishes <font color=[dye]>painting</font> [O]."), \
		span_notice("I finish <font color=[dye]>painting</font> [O].")
	)
	playsound(loc,"sound/foley/scrubbing[pick(1,2)].ogg", 60, TRUE)
	O.color = dye

	..()

/obj/item/dye_brush/wash_act(clean)
	if(!dye)
		return
	dye = null
	update_icon()
