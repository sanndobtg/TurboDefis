extends RefCounted

func test_catalog_valid() -> bool:
	var powers := PowerCatalog.all()
	var ids := {}
	var combos := {}
	for p in powers:
		ids[p.get_id()] = true
		combos[p.get_combo()] = true
		if p.get_combo().length() != 4:
			return false
		for i in 4:
			if not PowerCatalog.ALLOWED_LETTERS.contains(p.get_combo()[i]):
				return false
	return powers.size() == 4 and ids.size() == 4 and combos.size() == 4


func test_find() -> bool:
	var gel := PowerCatalog.find("gel")
	return gel != null and gel.get_combo() == "GFGF" and PowerCatalog.find("inconnu") == null


func test_table_ids_titles_combos() -> bool:
	var expected := {
		"fusee": ["FUSÉE", "FFGG"], "super_bond": ["SUPER BOND", "VVBB"],
		"seisme": ["SÉISME", "CXCX"], "gel": ["GEL", "GFGF"],
	}
	for id in expected:
		var p := PowerCatalog.find(id)
		if p == null or p.get_title() != expected[id][0] or p.get_combo() != expected[id][1]:
			return false
	return true


func test_two_distinct_letters_and_cooldown() -> bool:
	for p in PowerCatalog.all():
		var letters := {}
		for c in p.get_combo():
			letters[c] = true
		if letters.size() != 2 or p.get_cooldown() <= 0.0:
			return false
	return true


func test_find_edge_cases() -> bool:
	return PowerCatalog.find("") == null and PowerCatalog.find("GEL") == null \
		and PowerCatalog.find("fusee").get_id() == "fusee"
