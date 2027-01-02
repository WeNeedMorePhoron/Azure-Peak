

/*
 * Book
 */
/obj/item/book
	name = "book"
	icon = 'icons/obj/library.dmi'
	icon_state ="book"
	desc = ""
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_NORMAL			//upped to three because books are, y'know, pretty big. (and you could hide them inside each other recursively forever)
	attack_verb = list("bashed", "whacked", "educated")
	resistance_flags = FLAMMABLE
	drop_sound = 'sound/blank.ogg'
	pickup_sound =	'sound/blank.ogg'
	var/dat				//Actual page content
	var/due_date = 0	//Game time in 1/10th seconds
	var/author			//Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	var/unique = 0		//0 - Normal book, 1 - Should not be treated as normal book, unable to be copied, unable to be modified
	var/title			//The real name of the book.
	var/window_size = null // Specific window size for the book, i.e: "1920x1080", Size x Width

	var/list/pages = list()
	var/bookfile
	var/textper = 100
	var/our_font = "Rosemary Roman"
	var/override_find_book = FALSE
	grid_width = 32
	grid_height = 64

//Destroyer of knowledge - for storytellers
/obj/item/book/fire_act()
	record_round_statistic(STATS_BOOKS_BURNED)
	..()


/obj/item/book/attack_self(mob/user)
	if(!user.can_read(src))
		return
	if(!user.client || !user.hud_used)
		return
	if(!user.hud_used.reads)
		return
	read(user)


/obj/item/book/examine(mob/user)
	. = ..()
	. += "<a href='?src=[REF(src)];read=1'>Read</a>"

/obj/item/book/Topic(href, href_list)
	..()

	if(!usr)
		return

	var/literate = usr.is_literate()
	if(!usr.canUseTopic(src, BE_CLOSE, literate))
		return

	if(href_list["read"])
		read(usr)

/obj/item/book/proc/read(mob/user)
	if(!user.client || !user.hud_used)
		return
	if(!user.hud_used.reads)
		return
	if(!user.can_read(src))
		add_sleep_experience(user, /datum/skill/misc/reading, 4)
		return
	if(!in_range(user, src))
		return
	if(!length(pages) && !override_find_book)
		pages = SSlibrarian.get_book(bookfile)
	if(!length(pages))
		to_chat(user, span_warning("This book is completely blank."))
		return
	ui_interact(user)

/obj/item/book/ui_status(mob/user, datum/ui_state/state)
	if(!in_range(src, user))
		return UI_CLOSE
	return user.shared_ui_interaction(src)

/obj/item/book/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BookSheet", name)
		ui.open()

/obj/item/book/ui_static_data(mob/user)
	var/list/read_pages = list()
	for(var/page in pages)
		read_pages += user.read_langs(page)
	return list(
		"title" = name,
		"pages" = read_pages,
	)

/obj/item/book/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action == "turn")
		playsound(src, 'sound/items/book_page.ogg', 100, TRUE, -1)
