extends Reference

# Package and wire versions are independent.
const MOD_VERSION = "6.6.6"
const NETWORK_PROTOCOL_VERSION = "6.3.0"
const LAN_PROTOCOL_VERSION = 4
const DISCOVERY_PROTOCOL_VERSION = 2

const HUNGRY_DINOSAUR_SCENE = "res://entities/units/pet/hungry_hungry_dinosaur/hungry_hungry_dinosaur.tscn"
const HUNGRY_DINOSAUR_EFFECT = "res://items/all/04_primal_dread/hungry_hungry_dinosaur/hungry_hungry_dinosaur_effect_0.tres"

# Birth markers have a scene path before the spawner has a live Looter or EvilMob.
const LOOT_ENEMY_SYNC_MODES = {
	"res://entities/units/enemies/crash_zone/basic/looter/looter.tscn": "host_motion",
	"res://entities/units/enemies/abyss/basic/looting_pig/looting_pig.tscn": "host_motion",
	"res://entities/units/enemies/jungle/basic/harpymimus_looter/harpymimus_looter.tscn": "host_motion",
	"res://entities/units/enemies/crash_zone/basic/evil_mob/evil_mob.tscn": "host_target",
	"res://entities/units/enemies/abyss/basic/evil_mob_swimmer/evil_mob_swimmer.tscn": "host_target",
	"res://entities/units/enemies/jungle/basic/evil_mob_jungle/evil_mob_jungle.tscn": "host_target"
}


# The inventory lists copies of this item in the owner's acquisition order.
static func get_dinosaur_effects(player_index: int, from_mutation: bool = false) -> Array:
	var dinosaurs = []
	if player_index < 0 or player_index >= RunData.get_player_count():
		return dinosaurs
	var pets = RunData.get_player_effect(Keys.stat_pets_hash, player_index)
	if typeof(pets) == TYPE_ARRAY:
		for effect in pets:
			if effect is HungryHungryDinosaurEffect and bool(effect.get("added_by_mutation")) == from_mutation and effect.scene != null and effect.scene.resource_path == HUNGRY_DINOSAUR_SCENE:
				dinosaurs.append(effect)
	return dinosaurs


static func get_game_version() -> String:
	return str(ProgressData.VERSION)


static func is_compatible(protocol_version, game_version) -> bool:
	var local_version = get_game_version()
	return local_version != "" and str(protocol_version) == NETWORK_PROTOCOL_VERSION and str(game_version) == local_version


static func display_version(value, unknown: String) -> String:
	return unknown if value == null or str(value).strip_edges() == "" else str(value)


static func format_mismatch(protocol_template: String, game_template: String, peer_protocol, peer_game, unknown: String) -> String:
	if str(peer_protocol) != NETWORK_PROTOCOL_VERSION:
		return protocol_template % [NETWORK_PROTOCOL_VERSION, display_version(peer_protocol, unknown)]
	return game_template % [get_game_version(), display_version(peer_game, unknown)]
