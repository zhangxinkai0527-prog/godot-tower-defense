extends Node

signal language_changed(language_code: String)

const LANG_EN := "en"
const LANG_ZH := "zh"

var current_language: String = LANG_EN

var _ui_texts: Dictionary = {
	LANG_EN: {
		"ui.era": "Era:",
		"ui.faith": "Faith",
		"ui.base": "Base",
		"ui.wave": "Wave",
		"ui.status": "Status",
		"ui.help": "LMB place/select | RMB cancel build | WASD move | Wheel zoom",
		"ui.towers": "Faith Towers",
		"ui.selected": "Selected Tower",
		"ui.inspect": "Inspector",
		"ui.inspect_empty": "Click a tower or enemy to inspect it.",
		"ui.no_tower": "No tower selected",
		"ui.settings": "Settings",
		"ui.language": "Language",
		"ui.range": "Range",
		"ui.damage": "Damage",
		"ui.speed": "Speed",
		"ui.cost": "Cost",
		"ui.support": "Support",
		"ui.health": "Health",
		"ui.reward": "Reward",
		"ui.kind_tower": "Tower",
		"ui.kind_enemy": "Enemy",
		"ui.restart": "Restart",
		"ui.wave_stipend": "Wave stipend",
		"ui.prepare_defenses": "Prepare defenses",
		"ui.base_lost": "Base lost",
		"ui.defeat": "Defeat: the base has fallen",
		"ui.victory_status": "Sector secured",
		"ui.victory": "Victory: hostile fleet repelled",
		"ui.wave_incoming": "Wave %d incoming",
		"ui.not_enough": "Not enough faith to build %s",
		"ui.built": "Built %s",
		"ui.no_towers": "No towers available in the current era",
		"ui.too_edge": "Too close to the outer danger zone",
		"ui.too_core": "Too close to the core",
		"ui.too_tower": "Too close to another tower",
		"ui.type_single": "Single-target",
		"ui.type_aoe": "Area damage",
		"ui.type_chain": "Chain lightning",
		"ui.type_growth": "Growth",
		"ui.type_buff": "Buff aura",
		"ui.growth_bonus": "Growth bonus",
		"ui.chains": "Chains",
		"ui.build_preview_hint": "LMB place | RMB cancel",
		"ui.tower_scene_missing": "Tower scene is not assigned",
		"ui.tower_container_missing": "Tower container node is missing"
	},
	LANG_ZH: {
		"ui.era": "\u65f6\u4ee3\uff1a",
		"ui.faith": "\u4fe1\u4ef0",
		"ui.base": "\u57fa\u5730",
		"ui.wave": "\u6ce2\u6b21",
		"ui.status": "\u72b6\u6001",
		"ui.help": "\u5de6\u952e\u653e\u7f6e/\u67e5\u770b | \u53f3\u952e\u53d6\u6d88\u5efa\u9020 | WASD\u79fb\u52a8 | \u6eda\u8f6e\u7f29\u653e",
		"ui.towers": "\u4fe1\u4ef0\u65f6\u4ee3\u9632\u5fa1\u5854",
		"ui.selected": "\u5df2\u9009\u5854",
		"ui.inspect": "\u4fe1\u606f\u9762\u677f",
		"ui.inspect_empty": "\u70b9\u51fb\u9632\u5fa1\u5854\u6216\u654c\u4eba\u67e5\u770b\u8be6\u7ec6\u4fe1\u606f\u3002",
		"ui.no_tower": "\u672a\u9009\u62e9\u9632\u5fa1\u5854",
		"ui.settings": "\u8bbe\u7f6e",
		"ui.language": "\u8bed\u8a00",
		"ui.range": "\u8303\u56f4",
		"ui.damage": "\u4f24\u5bb3",
		"ui.speed": "\u653b\u901f",
		"ui.cost": "\u82b1\u8d39",
		"ui.support": "\u652f\u63f4",
		"ui.health": "\u751f\u547d",
		"ui.reward": "\u5956\u52b1",
		"ui.kind_tower": "\u9632\u5fa1\u5854",
		"ui.kind_enemy": "\u654c\u4eba",
		"ui.restart": "\u91cd\u65b0\u5f00\u59cb",
		"ui.wave_stipend": "\u6ce2\u6b21\u8865\u7ed9",
		"ui.prepare_defenses": "\u51c6\u5907\u8fce\u654c",
		"ui.base_lost": "\u57fa\u5730\u5931\u5b88",
		"ui.defeat": "\u5931\u8d25\uff1a\u57fa\u5730\u88ab\u653b\u7834",
		"ui.victory_status": "\u9632\u7ebf\u7a33\u56fa",
		"ui.victory": "\u80dc\u5229\uff1a\u654c\u65b9\u8230\u961f\u88ab\u51fb\u9000",
		"ui.wave_incoming": "\u7b2c %d \u6ce2\u6765\u88ad",
		"ui.not_enough": "\u4fe1\u4ef0\u4e0d\u8db3\uff0c\u65e0\u6cd5\u5efa\u9020 %s",
		"ui.built": "\u5df2\u5efa\u9020 %s",
		"ui.no_towers": "\u5f53\u524d\u65f6\u4ee3\u6ca1\u6709\u53ef\u5efa\u9020\u7684\u5854",
		"ui.too_edge": "\u8fc7\u4e8e\u9760\u8fd1\u5730\u56fe\u8fb9\u7f18",
		"ui.too_core": "\u8fc7\u4e8e\u9760\u8fd1\u6838\u5fc3",
		"ui.too_tower": "\u8fc7\u4e8e\u9760\u8fd1\u5176\u4ed6\u9632\u5fa1\u5854",
		"ui.type_single": "\u5355\u4f53\u8f93\u51fa",
		"ui.type_aoe": "\u8303\u56f4\u4f24\u5bb3",
		"ui.type_chain": "\u94fe\u72b6\u95ea\u7535",
		"ui.type_growth": "\u6210\u957f\u578b",
		"ui.type_buff": "\u589e\u76ca\u5149\u73af",
		"ui.growth_bonus": "\u6210\u957f\u52a0\u6210",
		"ui.chains": "\u8fde\u9501\u6570",
		"ui.build_preview_hint": "\u5de6\u952e\u653e\u7f6e | \u53f3\u952e\u53d6\u6d88",
		"ui.tower_scene_missing": "\u7f3a\u5c11\u9632\u5fa1\u5854\u573a\u666f\u914d\u7f6e",
		"ui.tower_container_missing": "\u7f3a\u5c11\u9632\u5fa1\u5854\u5bb9\u5668\u8282\u70b9"
	}
}

var _entity_texts: Dictionary = {
	LANG_EN: {
		"tower.oracle_tower.name": "Oracle Tower",
		"tower.oracle_tower.desc": "Focused single-target fire for reliable frontline damage.",
		"tower.censer_array.name": "Censer Array",
		"tower.censer_array.desc": "Burns every enemy inside its sacred field each attack cycle.",
		"tower.judgment_lattice.name": "Judgment Lattice",
		"tower.judgment_lattice.desc": "Arc lightning chains through multiple invaders.",
		"tower.ascension_spire.name": "Ascension Spire",
		"tower.ascension_spire.desc": "Grows stronger whenever it lands a killing blow.",
		"tower.choir_beacon.name": "Choir Beacon",
		"tower.choir_beacon.desc": "Empowers nearby towers with sacred attack speed and damage.",
		"enemy.heretic_scout.name": "Heretic Scout",
		"enemy.heretic_scout.desc": "Fast raider that bursts forward in sudden sprints.",
		"enemy.shield_cruiser.name": "Shield Cruiser",
		"enemy.shield_cruiser.desc": "Armored ship with heavy plating that reduces incoming damage.",
		"enemy.void_priest.name": "Void Priest",
		"enemy.void_priest.desc": "Support vessel that heals and hastes nearby allies."
	},
	LANG_ZH: {
		"tower.oracle_tower.name": "\u795e\u8c15\u5854",
		"tower.oracle_tower.desc": "\u7a33\u5b9a\u7684\u5355\u4f53\u8f93\u51fa\u5854\uff0c\u9002\u5408\u6301\u7eed\u70b9\u6740\u524d\u7ebf\u76ee\u6807\u3002",
		"tower.censer_array.name": "\u5723\u7089\u9635\u5217",
		"tower.censer_array.desc": "\u6bcf\u6b21\u53d1\u52a8\u65f6\u90fd\u4f1a\u5bf9\u6574\u4e2a\u653b\u51fb\u8303\u56f4\u5185\u7684\u6240\u6709\u654c\u4eba\u9020\u6210\u4f24\u5bb3\u3002",
		"tower.judgment_lattice.name": "\u5ba1\u5224\u6676\u683c",
		"tower.judgment_lattice.desc": "\u91ca\u653e\u94fe\u72b6\u95ea\u7535\uff0c\u5728\u591a\u4e2a\u654c\u4eba\u95f4\u8df3\u8dc3\u3002",
		"tower.ascension_spire.name": "\u5347\u683c\u5c16\u5854",
		"tower.ascension_spire.desc": "\u6bcf\u6b21\u8865\u5200\u51fb\u6740\u540e\u90fd\u4f1a\u6c38\u4e45\u63d0\u5347\u81ea\u8eab\u57fa\u7840\u4f24\u5bb3\u3002",
		"tower.choir_beacon.name": "\u5723\u548c\u706f\u5854",
		"tower.choir_beacon.desc": "\u4e3a\u9644\u8fd1\u9632\u5fa1\u5854\u63d0\u4f9b\u4f24\u5bb3\u4e0e\u653b\u901f\u589e\u76ca\u3002",
		"enemy.heretic_scout.name": "\u5f02\u7aef\u5c0f\u8230",
		"enemy.heretic_scout.desc": "\u9ad8\u901f\u9a9a\u6270\u5355\u4f4d\uff0c\u4f1a\u5468\u671f\u6027\u7206\u53d1\u51b2\u523a\u3002",
		"enemy.shield_cruiser.name": "\u62a4\u76fe\u5de1\u822a\u8230",
		"enemy.shield_cruiser.desc": "\u88c5\u7532\u539a\u91cd\uff0c\u80fd\u660e\u663e\u964d\u4f4e\u6240\u53d7\u4f24\u5bb3\u3002",
		"enemy.void_priest.name": "\u865a\u7a7a\u796d\u53f8\u8230",
		"enemy.void_priest.desc": "\u652f\u63f4\u578b\u654c\u4eba\uff0c\u4f1a\u4e3a\u9644\u8fd1\u53cb\u519b\u6062\u590d\u751f\u547d\u5e76\u52a0\u901f\u3002"
	}
}


func set_language(language_code: String) -> void:
	if language_code != LANG_EN and language_code != LANG_ZH:
		return
	if current_language == language_code:
		return
	current_language = language_code
	language_changed.emit(current_language)


func tr_text(key: String, args: Array = []) -> String:
	var table: Dictionary = _ui_texts.get(current_language, {})
	var raw_value: String = str(table.get(key, key))
	if args.is_empty():
		return raw_value
	return raw_value % args


func get_entity_name(kind: String, entity_id: String, fallback: String) -> String:
	var key: String = "%s.%s.name" % [kind, entity_id]
	var table: Dictionary = _entity_texts.get(current_language, {})
	return str(table.get(key, fallback))


func get_entity_desc(kind: String, entity_id: String, fallback: String) -> String:
	var key: String = "%s.%s.desc" % [kind, entity_id]
	var table: Dictionary = _entity_texts.get(current_language, {})
	return str(table.get(key, fallback))
