extends "res://main.gd"

# BrotatoOnline safety extension.
# 1) The online client can have already-freed / queued pickup nodes left in Main._pool
#    when the host-authoritative upgrade page advances to the shop. Vanilla Main._exit_tree()
#    blindly queue_free()s every pool entry, which can crash on those stale references.
# 2) Online placeholder COOP slots can reference remapped devices whose ui_pause_<device>
#    InputMap action was not created by vanilla InputService in this runtime. Vanilla
#    Main._check_for_pause() calls Input.is_action_just_released() directly and Godot logs
#    an error every physics frame when the action is missing. Guard the lookup first.


# Do not override Main._ready() here. In Godot 3.x script extension inheritance,
# the parent lifecycle callback can be invoked automatically; calling ._ready() from
# an extension can make vanilla Main._ready() run twice. That duplicates EntitySpawner.init(),
# leaves stale players in EntitySpawner._players, and breaks single-player battle entry.



# Host-side consumable drop pre-roll state. This is intentionally separate from
# vanilla _items_spawned_this_wave: vanilla is updated only when the consumable is
# really spawned, while this prediction counter is used to keep early rolls close
# to the original crate probability curve without waiting for a death packet.
var _brotato_online_drop_prediction_wave = -1
var _brotato_online_predicted_item_boxes_this_wave = 0

func _brotato_online_get_current_drop_wave() -> int:
	if RunData == null:
		return -1
	return int(RunData.current_wave)


func _brotato_online_clear_drop_meta(node: Node, reason: String = "") -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.has_meta("bo_shovel_crate_dug"):
		node.remove_meta("bo_shovel_crate_dug")
	if node.has_meta("bo_evolution_kind"):
		node.remove_meta("bo_evolution_kind")
	if node.has_meta("brotato_online_drop_result"):
		node.remove_meta("brotato_online_drop_result")


func _brotato_online_is_drop_result_valid_for_unit(drop_result, net_id: String = "", category: String = "") -> bool:
	if typeof(drop_result) != TYPE_DICTIONARY:
		return false
	var current_wave = _brotato_online_get_current_drop_wave()
	if current_wave >= 0 and int(drop_result.get("wave", -999999)) != current_wave:
		return false
	if net_id != "":
		var existing_net_id = str(drop_result.get("net_id", ""))
		if existing_net_id != "" and existing_net_id != net_id:
			return false
	if category != "" and category != "death_fallback":
		var existing_category = str(drop_result.get("category", ""))
		if existing_category != "" and existing_category != category:
			return false
	return true


func _brotato_online_get_valid_drop_meta(unit: Node, net_id: String = "", category: String = "") -> Dictionary:
	if unit == null or not is_instance_valid(unit):
		return {}
	if not unit.has_meta("brotato_online_drop_result"):
		return {}
	var existing = unit.get_meta("brotato_online_drop_result")
	if _brotato_online_is_drop_result_valid_for_unit(existing, net_id, category):
		return existing
	_brotato_online_clear_drop_meta(unit, "stale_drop_meta")
	return {}


func _brotato_online_get_run_players_data_size() -> int:
	if RunData == null:
		return 0
	var players_data_value = RunData.get("players_data")
	if typeof(players_data_value) == TYPE_ARRAY:
		return players_data_value.size()
	if RunData.has_method("get_player_count"):
		return int(RunData.get_player_count())
	return 0


func _brotato_online_get_authoritative_online_player_count() -> int:
	if not _brotato_online_is_online_session_active():
		return -1
	if CoopService == null:
		return -1
	var coop_count = int(CoopService.connected_players.size())
	if coop_count <= 0:
		return -1
	return int(clamp(coop_count, 1, 4))


func _brotato_online_set_run_player_count_exact(target_count: int, reason: String) -> void:
	if target_count <= 0:
		return
	if not _brotato_online_is_online_session_active():
		return
	if RunData == null or not RunData.has_method("set_player_count"):
		return
	var data_count = _brotato_online_get_run_players_data_size()
	if data_count == target_count:
		return
	RunData.set_player_count(target_count, false)
	if target_count > 1:
		RunData.play_mode = RunData.PlayMode.COOP
		RunData.set_coop_run(true)


func _brotato_online_repair_run_data_player_count_for_spawn(expected_count: int, reason: String) -> void:
	# Only an active online COOP layout is authoritative. Never use spawned
	# players.size() as a fallback, because repeated EntitySpawner.init() or stale
	# player nodes would turn a dirty runtime array into RunData.players_data.
	var authoritative_count = _brotato_online_get_authoritative_online_player_count()
	if authoritative_count <= 0:
		return
	_brotato_online_set_run_player_count_exact(authoritative_count, reason)


func _brotato_online_repair_run_data_player_count_from_coop(reason: String) -> void:
	var authoritative_count = _brotato_online_get_authoritative_online_player_count()
	if authoritative_count <= 0:
		return
	_brotato_online_set_run_player_count_exact(authoritative_count, reason)


func _brotato_online_free_stale_player_runtime_nodes(player: Node, reason: String) -> void:
	if player == null or not is_instance_valid(player):
		return
	var jellyshields = player.get("jellyshields")
	if typeof(jellyshields) == TYPE_ARRAY:
		for jellyshield in jellyshields:
			if jellyshield != null and is_instance_valid(jellyshield) and not jellyshield.is_queued_for_deletion():
				jellyshield.queue_free()
		jellyshields.clear()
	var effect_behaviors = player.get("effect_behaviors")
	if effect_behaviors != null and is_instance_valid(effect_behaviors) and effect_behaviors is Node:
		for child in effect_behaviors.get_children():
			if child != null and is_instance_valid(child) and not child.is_queued_for_deletion():
				effect_behaviors.remove_child(child)
				child.queue_free()


func _brotato_online_trim_spawned_players_to_authoritative_count(players: Array, reason: String) -> Array:
	var authoritative_count = _brotato_online_get_authoritative_online_player_count()
	if authoritative_count <= 0 or players.size() <= authoritative_count:
		return players

	var safe_players = []
	for i in range(players.size()):
		var player = players[i]
		if i < authoritative_count:
			safe_players.append(player)
		else:
			if player != null and is_instance_valid(player):
				_brotato_online_free_stale_player_runtime_nodes(player, reason)
				if not player.is_queued_for_deletion():
					player.queue_free()

	if _entity_spawner != null and is_instance_valid(_entity_spawner):
		_entity_spawner.set("_players", safe_players)
	return safe_players


func _on_EntitySpawner_players_spawned(players: Array) -> void:
	var safe_players = _brotato_online_trim_spawned_players_to_authoritative_count(players, "players_spawned")
	_brotato_online_repair_run_data_player_count_for_spawn(safe_players.size(), "players_spawned")
	._on_EntitySpawner_players_spawned(safe_players)


func _brotato_online_is_online_session_active() -> bool:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return false
	return bool(tree.root.get_meta("brotato_online_session_active", false))

func _brotato_online_get_session_manager() -> Node:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return null
	var direct = tree.root.get_node_or_null("ModLoader/six666-BrotatoOnline/BrotatoOnlineSessionManager")
	if direct != null and is_instance_valid(direct):
		return direct
	return _brotato_online_find_node_named(tree.root, "BrotatoOnlineSessionManager", 0)


func _brotato_online_get_battle_replica_manager() -> Node:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return null
	var direct = tree.root.get_node_or_null("ModLoader/six666-BrotatoOnline/BrotatoOnlineBattleReplicaManager")
	if direct != null and is_instance_valid(direct):
		return direct
	return _brotato_online_find_node_named(tree.root, "BrotatoOnlineBattleReplicaManager", 0)

func _brotato_online_get_slot_manager() -> Node:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return null
	var direct = tree.root.get_node_or_null("ModLoader/six666-BrotatoOnline/BrotatoOnlineOnlinePlayerSlotManager")
	if direct != null and is_instance_valid(direct):
		return direct
	return _brotato_online_find_node_named(tree.root, "BrotatoOnlineOnlinePlayerSlotManager", 0)


func _brotato_online_get_local_client_player_index() -> int:
	var slot_manager = _brotato_online_get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_local_mirrored_player_index"):
		return int(slot_manager.get_local_mirrored_player_index())
	return -1


func _brotato_online_get_player_index_from_node(p_player: Node, fallback: int = -1) -> int:
	if p_player == null or not is_instance_valid(p_player):
		return fallback
	var value = p_player.get("player_index")
	if value == null:
		return fallback
	return int(value)


func _brotato_online_is_owned_client_player(p_player: Node) -> bool:
	var local_index = _brotato_online_get_local_client_player_index()
	var player_index = _brotato_online_get_player_index_from_node(p_player, -1)
	if local_index < 0 or player_index < 0:
		# If ownership cannot be resolved, keep the old behavior instead of hiding a real local death.
		return true
	return player_index == local_index


func _brotato_online_send_client_player_death(p_player: Node, reason: String) -> void:
	if not _brotato_online_is_online_client():
		return
	var replica = _brotato_online_get_battle_replica_manager()
	if replica != null and replica.has_method("send_owned_player_terminal_state"):
		replica.send_owned_player_terminal_state(p_player, reason)


func _brotato_online_find_node_named(node: Node, target_name: String, depth: int) -> Node:
	if node == null or not is_instance_valid(node) or depth > 6:
		return null
	if node.name == target_name:
		return node
	for child in node.get_children():
		if not (child is Node):
			continue
		var found = _brotato_online_find_node_named(child, target_name, depth + 1)
		if found != null:
			return found
	return null


func _brotato_online_is_online_client() -> bool:
	if not _brotato_online_is_online_session_active():
		return false
	var steam = _brotato_online_get_session_manager()
	if steam != null and steam.has_method("is_game_host"):
		return not bool(steam.is_game_host())
	return false


func _brotato_online_get_effect_behaviors_container(node: Node) -> Node:
	if node == null or not is_instance_valid(node):
		return null
	var direct = node.get("effect_behaviors")
	if direct != null and is_instance_valid(direct) and direct is Node:
		return direct
	var by_name = node.get_node_or_null("EffectBehaviors")
	if by_name != null and is_instance_valid(by_name):
		return by_name
	return null


func _brotato_online_should_sanitize_pool_node(node: Node) -> bool:
	if not _brotato_online_is_online_client():
		return false
	if node == null or not is_instance_valid(node):
		return false
	if not node.has_meta("brotato_online_host_entity"):
		return false
	if not bool(node.get_meta("brotato_online_host_entity")):
		return false
	var category = ""
	if node.has_meta("brotato_online_category"):
		category = str(node.get_meta("brotato_online_category"))
	return category == "" or category == "enemy" or category == "boss" or category == "neutral"


func _brotato_online_sanitize_pool_node(node: Node, reason: String) -> void:
	if not _brotato_online_should_sanitize_pool_node(node):
		return
	var container = _brotato_online_get_effect_behaviors_container(node)
	if container == null:
		return
	var children = container.get_children()
	if children.empty():
		return
	for child in children:
		if child == null or not is_instance_valid(child):
			continue
		container.remove_child(child)
		child.queue_free()


func _brotato_online_is_shop_scene_path(path: String) -> bool:
	if path == "":
		return false
	if RunData != null and RunData.has_method("get_shop_scene_path"):
		var shop_path = str(RunData.get_shop_scene_path())
		if shop_path != "" and path == shop_path:
			return true
	return path.to_lower().find("shop") != -1


func _brotato_online_should_block_local_wave_timeout() -> bool:
	if not _brotato_online_is_online_client():
		return false
	var replica = _brotato_online_get_battle_replica_manager()
	if replica != null and replica.has_method("should_block_local_wave_timeout_until_host_active"):
		return bool(replica.should_block_local_wave_timeout_until_host_active())
	return false


func _brotato_online_restart_wave_timer_while_waiting_for_host(reason: String) -> void:
	var timer = _wave_timer
	if timer == null or not is_instance_valid(timer):
		timer = get_node_or_null("WaveTimer")
	if timer != null and is_instance_valid(timer) and timer is Timer:
		timer.start(1.0)


func _on_WaveTimer_timeout() -> void:
	# Online clients must not let their local vanilla Timer complete the wave before
	# at least one clearly-active Host snapshot has been accepted for this battle.
	if _brotato_online_should_block_local_wave_timeout():
		_brotato_online_restart_wave_timer_while_waiting_for_host("wait_host_active_snapshot")
		return

	# Root end-wave barrier: stop combat producers first and let already-queued
	# animation/timer/physics callbacks drain before vanilla starts queue_free().
	if _brotato_online_is_online_client():
		var replica = _brotato_online_get_battle_replica_manager()
		if replica != null and replica.has_method("intercept_client_wave_timeout"):
			if bool(replica.intercept_client_wave_timeout("main_wave_timer_timeout")):
				return
	._on_WaveTimer_timeout()


func _change_scene(path: String) -> void:
	# Online clients must not advance from the post-wave upgrade flow into Shop by
	# their own local Main coroutine. With 3+ players, one client can have an empty or
	# stale local _upgrades_to_process queue and emit options_processed before the
	# Host has finished every player's progression. The Host's menu_scene_state is the
	# authoritative shop transition and will call SceneTree.change_scene() directly.
	if _brotato_online_is_online_client() and _brotato_online_is_shop_scene_path(path):
		return

	._change_scene(path)

func _brotato_online_pool_or_free_client_pickup(node: Node, pool_id: int, reason: String) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.has_method("reset"):
		node.reset()
	else:
		node.hide()
		node.set_physics_process(false)
	if "already_picked_up" in node:
		node.already_picked_up = true
	if "attracted_by" in node:
		node.attracted_by = null
	if _pool != null and typeof(_pool) == TYPE_DICTIONARY and _pool.has(pool_id) and node.get_parent() != null:
		add_node_to_pool(node, pool_id)
	elif not node.is_queued_for_deletion():
		node.queue_free()


func _brotato_online_discard_client_end_wave_pickups(reason: String) -> void:
	if not _brotato_online_is_online_client():
		return
	if typeof(_active_golds) == TYPE_ARRAY and not _active_golds.empty():
		var golds = _active_golds.duplicate()
		_active_golds.clear()
		for gold in golds:
			_brotato_online_pool_or_free_client_pickup(gold, _gold_pool_id, reason)
	if typeof(_consumables) == TYPE_ARRAY and not _consumables.empty():
		var consumables = _consumables.duplicate()
		_consumables.clear()
		for consumable in consumables:
			_brotato_online_pool_or_free_client_pickup(consumable, _consumable_pool_id, reason)


func clean_up_room() -> void:
	if _brotato_online_is_online_session_active():
		if _brotato_online_is_game_host() and "primal_dread" in ProgressData.active_update_data:
			if _bo_closed:
				return
			_bo_closed = true
		_bo_flush()
	if _brotato_online_is_online_client():
		var replica = _brotato_online_get_battle_replica_manager()
		if replica != null and replica.has_method("intercept_client_room_cleanup"):
			# This also covers the failure path: Main._on_player_died() calls clean_up_room()
			# directly when the last local player dies, bypassing WaveTimer timeout.
			if bool(replica.intercept_client_room_cleanup("main_clean_up_room")):
				return

		# The Host already owns bonus-gold/material and item-box queues. This remains
		# immediately before vanilla cleanup, after the lifecycle barrier has committed.
		_brotato_online_discard_client_end_wave_pickups("client_clean_up_room_pre")
	.clean_up_room()


func on_gold_picked_up(gold: Node, player_index: int) -> void:
	if _brotato_online_is_online_client() and bool(_cleaning_up):
		_active_golds.erase(gold)
		_brotato_online_pool_or_free_client_pickup(gold, _gold_pool_id, "client_cleanup_gold_signal")
		return
	.on_gold_picked_up(gold, player_index)


func on_consumable_picked_up(consumable: Node, player_index: int) -> void:
	if _brotato_online_is_online_session_active() and _bo_player_dead(player_index) and not consumable.already_picked_up:
		var data = consumable.consumable_data
		if data != null and (BO_SPECIALS.has(str(data.my_id)) or data.my_id_hash == Keys.consumable_fruit_hash or data.my_id_hash == Keys.consumable_poisoned_fruit_hash):
			if consumable.has_meta("bo_pickup"):
				var dropped_id = str(consumable.get_meta("bo_pickup"))
				_bo_removed[dropped_id] = true
				_bo_ground.erase(dropped_id)
				consumable.remove_meta("bo_pickup")
			despawn_consumable(consumable)
			return
	if consumable.has_meta("bo_pickup") and _brotato_online_is_online_session_active():
		if consumable.already_picked_up:
			return
		var id = str(consumable.get_meta("bo_pickup"))
		consumable.remove_meta("bo_pickup")
		_bo_ground.erase(id)
		if id.begins_with("dig:") or (not _cleaning_up and not _bo_owns_pickup_slot(player_index)) or (_cleaning_up and _brotato_online_is_online_client()):
			_bo_removed[id] = true
			despawn_consumable(consumable)
			return
		var kind = str(consumable.consumable_data.my_id)
		var full_hp = _players[player_index].current_stats.health >= _players[player_index].max_stats.health
		.on_consumable_picked_up(consumable, player_index)
		_bo_record_pickup(id, kind, player_index, full_hp)
		return
	if _brotato_online_is_online_client() and bool(_cleaning_up):
		_consumables.erase(consumable)
		_brotato_online_pool_or_free_client_pickup(consumable, _consumable_pool_id, "client_cleanup_consumable_signal")
		return
	.on_consumable_picked_up(consumable, player_index)


func _on_player_died(p_player, _args) -> void:
	if not _brotato_online_is_online_client():
		var preserve_checkpoint = _brotato_online_is_online_session_active() and _brotato_online_is_game_host() and bool(ProgressData.settings.retry_wave) and ProgressData.has_method("begin_online_retry_save_guard")
		if preserve_checkpoint:
			ProgressData.begin_online_retry_save_guard()
		._on_player_died(p_player, _args)
		if preserve_checkpoint:
			ProgressData.end_online_retry_save_guard()
		return

	# Client-side battle failure must not reset the local saved run. The Host owns the
	# authoritative retry/end-run flow. Vanilla Main._on_player_died() calls
	# ProgressData.reset_and_save_new_run_state() after clean_up_room(); on the client
	# this can erase run_v3 while Host battle packets are still in flight.
	if p_player == null or not is_instance_valid(p_player):
		return

	# On an online client, only the locally owned player is allowed to drive the
	# local failure / RetryWave flow. Remote proxy deaths are rendered from Host
	# snapshots; letting them enter vanilla Main._on_player_died() can clean up the
	# room locally and make the retry wave jump straight to shop.
	if not _brotato_online_is_owned_client_player(p_player):
		return

	# Main._on_player_died() immediately enters the local fail/cleanup path on the client.
	# Send the authoritative owned-player death before cleanup suspends battle replication.
	_brotato_online_send_client_player_death(p_player, "main_on_player_died")

	if _args != null:
		if _args.from is BulletHell:
			_args.is_bullet_hell = true
		else:
			_args.is_bullet_hell = false
		if p_player.get("player_index") != null and RunData != null and RunData.get("_players_die_args") != null:
			RunData._players_die_args[p_player.player_index] = _args

	var player_index = int(p_player.get("player_index")) if p_player.get("player_index") != null else -1
	if player_index >= 0 and typeof(_players_ui) == TYPE_ARRAY and player_index < _players_ui.size():
		var player_ui = _players_ui[player_index]
		if player_ui != null:
			if player_ui.player_life_bar != null:
				player_ui.player_life_bar.hide()
			if RunData != null and bool(RunData.get("is_coop_run")) and player_ui.life_bar != null:
				player_ui.life_bar.set_value(100)
				player_ui.life_bar.progress_color = Color.white
				player_ui.life_bar.hide_with_flash()

	var highlight = p_player.get("highlight")
	if highlight != null and is_instance_valid(highlight) and highlight is CanvasItem:
		highlight.hide()

	SoundManager.play(Utils.get_rand_element(run_lost_sounds), -5, 0, true)

	var live_players = _get_live_players()
	if not live_players.empty():
		return

	clean_up_room()





func _brotato_online_is_game_host() -> bool:
	if not _brotato_online_is_online_session_active():
		return false
	var steam = _brotato_online_get_session_manager()
	if steam != null and steam.has_method("is_game_host"):
		return bool(steam.is_game_host())
	return false


func _brotato_online_reset_drop_prediction_if_needed(reason: String = "") -> void:
	var wave = -1
	if RunData != null:
		wave = int(RunData.current_wave)
	if _brotato_online_drop_prediction_wave == wave:
		return
	_brotato_online_drop_prediction_wave = wave
	_brotato_online_predicted_item_boxes_this_wave = 0




func _brotato_online_get_prop(source, prop: String, fallback = null):
	if source == null:
		return fallback
	var source_type = typeof(source)
	if source_type == TYPE_DICTIONARY:
		return source.get(prop, fallback)
	if source_type == TYPE_OBJECT:
		var value = source.get(prop)
		if value == null:
			return fallback
		return value
	return fallback


func _brotato_online_get_prop_bool(source, prop: String, fallback: bool = false) -> bool:
	return bool(_brotato_online_get_prop(source, prop, fallback))


func _brotato_online_get_prop_float(source, prop: String, fallback: float = 0.0) -> float:
	return float(_brotato_online_get_prop(source, prop, fallback))


func _brotato_online_get_prop_int(source, prop: String, fallback: int = 0) -> int:
	return int(_brotato_online_get_prop(source, prop, fallback))


func _brotato_online_get_total_luck_for_drops() -> float:
	var luck = 0.0
	if RunData == null:
		return luck
	for player_index in RunData.get_player_count():
		luck += Utils.get_stat(Keys.stat_luck_hash, player_index) / 100.0
	return luck


func _brotato_online_is_forced_item_box_roll(unit: Node) -> bool:
	if unit == null or not is_instance_valid(unit):
		return false
	var stats = unit.get("stats")
	if stats == null:
		return false
	return _brotato_online_get_prop_bool(stats, "always_drop_consumables", false) and _brotato_online_get_prop_float(stats, "item_drop_chance", 0.0) >= 1.0 and RunData.current_wave <= RunData.nb_of_waves


func _brotato_online_calculate_preroll_item_chance(unit: Node, forced_box_roll: bool) -> float:
	var stats = unit.get("stats")
	if stats == null:
		return 0.0
	var luck = _brotato_online_get_total_luck_for_drops()
	var item_chance: float = (_brotato_online_get_prop_float(stats, "item_drop_chance", 0.0) * (1.0 + luck)) / (1.0 + float(_brotato_online_predicted_item_boxes_this_wave))
	var total_chance_change: float = RunData.sum_all_player_effects(Keys.crate_chance_hash) / 100.0
	item_chance = item_chance + item_chance * total_chance_change
	if forced_box_roll:
		item_chance = 1.0
	return item_chance


func _brotato_online_preroll_consumable_without_tracking(unit: Node, item_chance: float) -> Dictionary:
	var result = {"consumable": null, "from_enemy_fruit_effect": false}
	if unit == null or not is_instance_valid(unit):
		return result
	var stats = unit.get("stats")
	if stats == null:
		return result

	var luck = _brotato_online_get_total_luck_for_drops()
	var consumable_drop_chance = min(1.0, _brotato_online_get_prop_float(stats, "base_drop_chance", 0.0) * (1.0 + luck))
	if RunData.current_wave > RunData.nb_of_waves:
		consumable_drop_chance /= (1.0 + RunData.get_endless_factor())

	if DebugService.always_drop_crates:
		consumable_drop_chance = 1.0
		item_chance = 1.0

	var consumable_to_drop = null
	if Utils.get_chance_success(consumable_drop_chance) or _brotato_online_get_prop_bool(stats, "always_drop_consumables", false):
		var consumable_tier: int = Utils.randi_range(_brotato_online_get_prop_int(stats, "min_consumable_tier", 0), _brotato_online_get_prop_int(stats, "max_consumable_tier", 0))
		if Utils.get_chance_success(item_chance):
			if unit is Boss and RunData.current_wave <= RunData.nb_of_waves:
				consumable_tier = Tier.LEGENDARY
			else:
				consumable_tier = Tier.UNCOMMON
		consumable_to_drop = ItemService.get_consumable_for_tier(consumable_tier)
	elif Utils.get_chance_success(RunData.sum_all_player_effects(Keys.enemy_fruit_drops_hash) / 100.0):
		consumable_to_drop = ItemService.get_consumable_for_tier(Tier.COMMON)
		result["from_enemy_fruit_effect"] = true

	result["consumable"] = consumable_to_drop
	return result


func _brotato_online_is_item_box_consumable(consumable_data) -> bool:
	if consumable_data == null:
		return false
	var id_hash = 0
	if consumable_data.get("my_id_hash") != null:
		id_hash = int(consumable_data.my_id_hash)
	return id_hash == int(Keys.consumable_item_box_hash) or id_hash == int(Keys.consumable_legendary_item_box_hash)


func _brotato_online_kind_for_consumable(consumable_data) -> String:
	if consumable_data == null:
		return "none"
	var id_hash = 0
	if consumable_data.get("my_id_hash") != null:
		id_hash = int(consumable_data.my_id_hash)
	if id_hash == int(Keys.consumable_legendary_item_box_hash):
		return "legendary_item_box"
	if id_hash == int(Keys.consumable_item_box_hash):
		return "item_box"
	if id_hash == int(Keys.consumable_poisoned_fruit_hash):
		return "poisoned_fruit"
	if id_hash == int(Keys.consumable_fruit_hash):
		return "fruit"
	return "consumable"


func _brotato_online_serialize_consumable_drop(consumable_data, from_enemy_fruit_effect: bool, forced_box_roll: bool, prediction_counted: bool, unit: Node) -> Dictionary:
	var wave = 0
	if RunData != null:
		wave = int(RunData.current_wave)
	var result = {
		"has_drop": consumable_data != null,
		"wave": wave,
		"id_hash": 0,
		"my_id": "",
		"resource_path": "",
		"kind": "none",
		"is_box": false,
		"forced_box_roll": forced_box_roll,
		"prediction_counted": prediction_counted,
		"from_enemy_fruit_effect": from_enemy_fruit_effect,
		"drop_area": 0.0,
		"drop_rand_x": 0.5,
		"drop_rand_y": 0.5
	}
	if consumable_data == null:
		return result
	if consumable_data.get("my_id_hash") != null:
		result["id_hash"] = int(consumable_data.my_id_hash)
	if consumable_data.get("my_id") != null:
		result["my_id"] = str(consumable_data.my_id)
	if consumable_data is Resource:
		result["resource_path"] = str(consumable_data.resource_path)
	result["kind"] = _brotato_online_kind_for_consumable(consumable_data)
	result["is_box"] = _brotato_online_is_item_box_consumable(consumable_data)
	var stats = null
	if unit != null and is_instance_valid(unit):
		stats = unit.get("stats")
	var gold_spread = 0.0
	if stats != null:
		gold_spread = _brotato_online_get_prop_float(stats, "gold_spread", 0.0)
	result["drop_area"] = rand_range(50.0, 100.0 + gold_spread)
	result["drop_rand_x"] = randf()
	result["drop_rand_y"] = randf()
	return result


func brotato_online_preroll_drop_for_unit(unit: Node, net_id: String = "", category: String = "") -> Dictionary:
	if unit == null or not is_instance_valid(unit):
		return {}
	var existing_drop = _brotato_online_get_valid_drop_meta(unit, net_id, category)
	if not existing_drop.empty():
		return existing_drop
	if not _brotato_online_is_online_session_active() or not _brotato_online_is_game_host():
		return {}
	var stats = unit.get("stats")
	if stats == null:
		return {}
	if unit.get("can_drop_loot") != null and not bool(unit.get("can_drop_loot")):
		return {}
	if not _brotato_online_get_prop_bool(stats, "can_drop_consumables", false):
		return {}

	_brotato_online_reset_drop_prediction_if_needed("preroll")
	var forced_box_roll = _brotato_online_is_forced_item_box_roll(unit)
	var item_chance = _brotato_online_calculate_preroll_item_chance(unit, forced_box_roll)
	var rolled = _brotato_online_preroll_consumable_without_tracking(unit, item_chance)
	var consumable_data = rolled.get("consumable", null)
	var is_box = _brotato_online_is_item_box_consumable(consumable_data)
	var prediction_counted = false
	# User-requested rule: forced boxes are pre-rolled and synced, but they do not
	# enter the prediction counter until the Host really kills/drops that source.
	if is_box and not forced_box_roll:
		_brotato_online_predicted_item_boxes_this_wave += 1
		prediction_counted = true
	var result = _brotato_online_serialize_consumable_drop(consumable_data, bool(rolled.get("from_enemy_fruit_effect", false)), forced_box_roll, prediction_counted, unit)
	result["dig_roll"] = randf()
	if unit is Enemy and _bo_evolution_active():
		var dlc = ItemService.get_dlc_data_by_id("primal_dread")
		if dlc != null:
			var reward = ""
			if unit._is_mutant:
				if dlc.get_mutation_fruit_to_drop() != null:
					reward = "mutation"
			elif unit._is_meca:
				if dlc.get_meca_parts_to_drop() != null:
					reward = "parts"
			elif Utils.get_chance_success(dlc.evolution_fruit_base_chance * DebugService.evolution_consumables_drop_mult):
				reward = "evolution"
			if reward != "":
				result["special"] = reward
				result["drop_id"] = net_id if net_id != "" else "fallback_" + str(unit.get_instance_id()) + "_" + str(OS.get_ticks_usec())
				_bo_known[result.drop_id] = reward
	if net_id != "":
		result["net_id"] = net_id
	if category != "":
		result["category"] = category
	unit.set_meta("brotato_online_drop_result", result.duplicate(true))
	return result


func _brotato_online_resolve_consumable_from_drop_result(drop_result: Dictionary):
	if typeof(drop_result) != TYPE_DICTIONARY or not bool(drop_result.get("has_drop", false)):
		return null
	var resource_path = str(drop_result.get("resource_path", ""))
	var consumable_data = null
	if resource_path != "":
		var loaded = load(resource_path)
		if loaded != null:
			consumable_data = loaded
	if consumable_data == null:
		var id_hash = int(drop_result.get("id_hash", 0))
		if id_hash != 0:
			consumable_data = ItemService.get_element(ItemService.consumables, id_hash)
	if consumable_data == null:
		var my_id = str(drop_result.get("my_id", ""))
		if my_id != "" and ItemService.has_method("get_element_safe"):
			consumable_data = ItemService.get_element_safe(ItemService.consumables, my_id)
	if consumable_data == null:
		match str(drop_result.get("kind", "")):
			"legendary_item_box":
				consumable_data = ItemService.get_element(ItemService.consumables, int(Keys.consumable_legendary_item_box_hash))
			"item_box":
				consumable_data = ItemService.get_element(ItemService.consumables, int(Keys.consumable_item_box_hash))
			"fruit":
				consumable_data = ItemService.get_element(ItemService.consumables, int(Keys.consumable_fruit_hash))
			"poisoned_fruit":
				consumable_data = ItemService.get_element(ItemService.consumables, int(Keys.consumable_poisoned_fruit_hash))
	if consumable_data == null:
		return null
	var copy = consumable_data.duplicate()
	# Since 1.2.0.3 consumable skins belong to the active background, not ZoneData.
	var background: Resource = RunData.current_background
	if background != null:
		var texture = background.get_zone_consumable_sprite(copy)
		if texture != null:
			copy.icon = texture
	return copy


func _brotato_online_apply_deferred_drop_side_effects(drop_result: Dictionary) -> void:
	if typeof(drop_result) != TYPE_DICTIONARY:
		return
	if bool(drop_result.get("from_enemy_fruit_effect", false)):
		for player_index in RunData.get_player_count():
			RunData.add_tracked_value(player_index, Keys.item_fruit_basket_hash, 1)


func _brotato_online_get_prerolled_push_destination(pos: Vector2, drop_result: Dictionary) -> Vector2:
	var area = float(drop_result.get("drop_area", 0.0))
	if area <= 0.0:
		return ZoneService.get_rand_pos_in_area(pos, 50.0, 0)
	var edge = 0
	var min_x = ZoneService.current_zone_min_position.x + edge + area / 2.0
	var max_x = ZoneService.current_zone_max_position.x - edge - area / 2.0
	var min_y = ZoneService.current_zone_min_position.y + edge + area / 2.0
	var max_y = ZoneService.current_zone_max_position.y - edge - area / 2.0
	var clamped_pos = Vector2(clamp(pos.x, min_x, max_x), clamp(pos.y, min_y, max_y))
	var rx = clamp(float(drop_result.get("drop_rand_x", 0.5)), 0.0, 1.0)
	var ry = clamp(float(drop_result.get("drop_rand_y", 0.5)), 0.0, 1.0)
	return Vector2((clamped_pos.x - area / 2.0) + rx * area, (clamped_pos.y - area / 2.0) + ry * area)


func spawn_consumables(unit: Unit) -> void:
	if not _brotato_online_is_online_session_active():
		.spawn_consumables(unit)
		return

	var drop_result = _brotato_online_get_valid_drop_meta(unit)

	if drop_result.empty() and _brotato_online_is_game_host():
		drop_result = brotato_online_preroll_drop_for_unit(unit, "", "death_fallback")

	# Online clients must not run their own random drop path. Missing metadata means
	# the Host birth event has not arrived or this source was never authoritative.
	if drop_result.empty() or unit.has_meta("bo_shovel_crate_dug"):
		return
	var consumable_to_spawn = null
	if "crate_dig_chance" in unit and unit.crate_dig_chance > 0 and not unit.stats.always_drop_consumables and float(drop_result.get("dig_roll", 1.0)) < unit.crate_dig_chance:
		consumable_to_spawn = ItemService.get_consumable_for_tier(Tier.UNCOMMON)
		if consumable_to_spawn != null:
			unit.set_meta("bo_shovel_crate_dug", true)
			var shovel = unit.get("crate_dig_weapon")
			if is_instance_valid(shovel):
				shovel.emit_signal("tracked_value_updated", 1)
		drop_result = drop_result.duplicate()
		drop_result["from_enemy_fruit_effect"] = false
	elif bool(drop_result.get("has_drop", false)):
		consumable_to_spawn = _brotato_online_resolve_consumable_from_drop_result(drop_result)
	if consumable_to_spawn == null:
		return

	_brotato_online_reset_drop_prediction_if_needed("spawn")
	_brotato_online_apply_deferred_drop_side_effects(drop_result)

	var pos = unit.global_position
	if _brotato_online_is_item_box_consumable(consumable_to_spawn):
		_items_spawned_this_wave += 1
		if _brotato_online_is_game_host() and bool(drop_result.get("forced_box_roll", false)) and not bool(drop_result.get("prediction_counted", false)):
			_brotato_online_predicted_item_boxes_this_wave += 1
			drop_result["prediction_counted"] = true
			if unit != null and is_instance_valid(unit):
				unit.set_meta("brotato_online_drop_result", drop_result.duplicate(true))

	var consumable: Consumable = get_node_from_pool(_consumable_pool_id, _consumables_container)
	if consumable == null:
		consumable = consumable_scene.instance()
		_consumables_container.call_deferred("add_child", consumable)
		var _error = consumable.connect("picked_up", self, "on_consumable_picked_up")
		yield(consumable, "ready")

	consumable.already_picked_up = false
	consumable.consumable_data = consumable_to_spawn
	consumable.set_texture(consumable_to_spawn.icon)
	var push_back_destination: Vector2 = _brotato_online_get_prerolled_push_destination(pos, drop_result)
	consumable.drop(pos, 0, push_back_destination)
	_consumables.push_back(consumable)


func get_node_from_pool(id: int, parent: Node) -> Node:
	# Vanilla immediately calls parent.add_child(node) when a pooled node is available.
	# During client end-wave cleanup EnemyProjectiles may already be queued/freed while
	# an animation method track is finishing a shot. Never pass that dead parent to vanilla.
	if _brotato_online_is_online_client() and (parent == null or not is_instance_valid(parent) or parent.is_queued_for_deletion()):
		return null

	var node = .get_node_from_pool(id, parent)
	if node != null and is_instance_valid(node):
		_brotato_online_clear_drop_meta(node, "pool_pop")
		_brotato_online_sanitize_pool_node(node, "pool_pop")
	return node


func add_enemy_projectile(instance: Projectile) -> void:
	if _brotato_online_is_online_client():
		# Companion guard for get_node_from_pool(): if the pool was empty, vanilla enemy
		# shooting code instantiates a projectile and calls this method next. The container
		# can already be gone at that point, so discard the late projectile instead of
		# calling add_child() on a freed EnemyProjectiles node.
		if instance == null or not is_instance_valid(instance):
			return
		if _enemy_projectiles == null or not is_instance_valid(_enemy_projectiles) or _enemy_projectiles.is_queued_for_deletion():
			instance.call_deferred("queue_free")
			return
	.add_enemy_projectile(instance)


func add_node_to_pool(node: Node, id: int) -> void:
	if is_instance_valid(node) and node.has_meta("bo_pickup"):
		_bo_ground.erase(str(node.get_meta("bo_pickup")))
		node.remove_meta("bo_pickup")
	_brotato_online_clear_drop_meta(node, "pool_add")
	_brotato_online_sanitize_pool_node(node, "pool_add")
	.add_node_to_pool(node, id)


func _exit_tree() -> void:
	if _crosshair_cursor_active:
		_set_crosshair_cursor(false)
	if not _brotato_online_is_online_session_active():
		._exit_tree()
		return

	var skipped_pool_entries = _brotato_online_prepare_pool_for_vanilla_exit()
	._exit_tree()
	_brotato_online_clear_pool_arrays_after_exit()
	_brotato_online_restore_skipped_pool_entries(skipped_pool_entries)


func _brotato_online_prepare_pool_for_vanilla_exit() -> Dictionary:
	var skipped_entries = {}
	if _pool == null:
		return skipped_entries
	for key in _pool.keys():
		var pool = _pool[key]
		if typeof(pool) != TYPE_ARRAY:
			skipped_entries[key] = pool
			_pool.erase(key)
			continue
		for index in range(pool.size() - 1, -1, -1):
			var node = pool[index]
			if not is_instance_valid(node) or (node is Node and node.is_queued_for_deletion()):
				pool.remove(index)
	return skipped_entries


func _brotato_online_clear_pool_arrays_after_exit() -> void:
	if _pool == null:
		return
	for key in _pool.keys():
		var pool = _pool[key]
		if typeof(pool) == TYPE_ARRAY:
			pool.clear()


func _brotato_online_restore_skipped_pool_entries(skipped_entries: Dictionary) -> void:
	if _pool == null:
		return
	for key in skipped_entries.keys():
		_pool[key] = skipped_entries[key]


func _check_for_pause() -> void:
	# Normal input maps use the original Main implementation. The fallback only runs
	# while online teardown leaves a missing action or a temporary -1 device mapping.
	if _brotato_online_can_use_vanilla_pause_check():
		._check_for_pause()
		return

	if _skip_pause_check:
		_skip_pause_check = false
		return

	var player_index = _brotato_online_get_safe_pause_request_player()
	if player_index >= 0:
		_pause_menu.pause(player_index)


func _brotato_online_can_use_vanilla_pause_check() -> bool:
	if _skip_pause_check:
		return true
	if not RunData.is_coop_run:
		return InputMap.has_action("ui_pause")
	if RunData.is_streamplay_run:
		return _brotato_online_has_pause_action_for_player(0)
	for player_index in RunData.get_player_count():
		if not _brotato_online_has_pause_action_for_player(player_index):
			return false
	return true


func _brotato_online_has_pause_action_for_player(player_index: int) -> bool:
	var remapped_device = CoopService.get_remapped_player_device(player_index)
	if remapped_device < 0:
		return false
	return InputMap.has_action("ui_pause_%s" % remapped_device)


func _brotato_online_get_safe_pause_request_player() -> int:
	if not RunData.is_coop_run:
		return 0 if _brotato_online_is_action_just_released_safe("ui_pause") else -1
	if RunData.is_streamplay_run:
		return 0 if _brotato_online_is_player_pause_released_safe(0) else -1
	for player_index in RunData.get_player_count():
		if _brotato_online_is_player_pause_released_safe(player_index):
			return player_index
	return -1


func _brotato_online_is_player_pause_released_safe(player_index: int) -> bool:
	var remapped_device = CoopService.get_remapped_player_device(player_index)
	if remapped_device < 0:
		return false
	return _brotato_online_is_action_just_released_safe("ui_pause_%s" % remapped_device)


func _brotato_online_is_action_just_released_safe(action_name: String) -> bool:
	if action_name == "" or not InputMap.has_action(action_name):
		return false
	return Input.is_action_just_released(action_name)


# Online pointer is drawn in screen space by OnlineMousePointer, including menus.
func _handle_manual_aim_visuals() -> void:
	if not RunData.is_coop_run or not _brotato_online_is_online_session_active():
		._handle_manual_aim_visuals()
		return
	if _crosshair_cursor_active:
		_set_crosshair_cursor(false)
	_crosshair.hide()


const BO_SPECIALS = {
	"meca_consumable_fruit": "evolution", "mutant_consumable_fruit": "evolution",
	"mutation_consumable_fruit": "mutation", "meca_parts_consumable": "parts"
}
var _bo_evolution_synced = {}
var _bo_known = {}
var _bo_ground = {}
var _bo_removed = {}
var _bo_received = {}
var _bo_outbox = []
var _bo_flush_scheduled = false
var _bo_closed = false
var _bo_digs = []

# 1.2.0.6 moved dig sites below the other gameplay elements into their own layer.
func _bo_dig_site_container() -> Node:
	var container = get_node_or_null("%DigSites")
	return container if container != null else _gpe_container

func bo_terrain() -> Dictionary:
	var container = _bo_dig_site_container()
	if not is_instance_valid(_gpe_spawner) or not is_instance_valid(container):
		return {}
	var rows = []
	for site in container.get_children():
		if site is DigSite:
			rows.append([int(site.position.x), int(site.position.y), stepify(site.get_progress_ratio(), 0.01), site.dug_up])
	return {"holes": _gpe_spawner.online_hole_layout, "digs": rows}

func bo_apply_terrain(state: Dictionary) -> void:
	var container = _bo_dig_site_container()
	if state.empty() or not is_instance_valid(container) or not is_instance_valid(_gpe_spawner) or _cleaning_up:
		return
	_gpe_spawner.apply_online_hole_layout(str(state.get("holes", "")))
	var rows = state.get("digs", [])
	if typeof(rows) != TYPE_ARRAY:
		return
	for i in rows.size():
		var row = rows[i]
		if typeof(row) != TYPE_ARRAY or row.size() != 4:
			return
		var created = i == _bo_digs.size()
		if created:
			var site = preload("res://entities/gpe/dig_site/dig_site.tscn").instance()
			site.position = Vector2(row[0], row[1])
			container.add_child(site)
			site.set_physics_process(false)
			site._area.disconnect("body_entered", site, "_on_body_entered")
			site._area.disconnect("body_exited", site, "_on_body_exited")
			site._area.set_deferred("monitoring", false)
			_bo_digs.append(site)
		var site = _bo_digs[i]
		if not created and not site.dug_up and bool(row[3]):
			ProgressData.increment_stat("dig_sites_dug_up")
			ChallengeService.try_complete_challenge(ChallengeService.chal_dig_site_hash, ProgressData.data.dig_sites_dug_up)
			# Visual replica. Only the Host's real crate enters progression.
			_bo_spawn_pickup("dig:" + str(i), site._get_crate(), site.global_position, site.global_position)
		site.dug_up = bool(row[3])
		site.progress = clamp(float(row[2]), 0.0, 1.0) * site.dig_time
		site.update()

func _bo_evolution_active() -> bool:
	if ProgressData.has_method("is_evolution_active"):
		return bool(ProgressData.call("is_evolution_active"))
	return "primal_dread" in ProgressData.active_update_data


func spawn_evolution_fruit(unit: Unit, args: Entity.DieArgs) -> void:
	if not _brotato_online_is_online_session_active():
		.spawn_evolution_fruit(unit, args)
		return
	if not _bo_evolution_active():
		return
	var roll = _brotato_online_get_valid_drop_meta(unit)
	if roll.get("special", "") != "evolution":
		return
	var player_index = args.killed_by_player_index if args.killed_by_player_index >= 0 else 0
	if player_index >= RunData.get_player_count():
		return
	var dlc = ItemService.get_dlc_data_by_id("primal_dread")
	if dlc == null:
		return
	var evolution = RunData.get_player_effect(Keys.stat_evolution_hash, player_index)
	var data
	if RunData.is_meca_only(player_index):
		data = dlc.meca_fruit
	elif RunData.is_mutant_only(player_index):
		data = dlc.mutant_fruit
	elif not RunData.is_dual_evolution(player_index) and abs(evolution) > ItemService.EVOLUTION_CAMP_LOCK_THRESHOLD:
		data = dlc.meca_fruit if evolution > 0 else dlc.mutant_fruit
	else:
		# Only the unrestricted branch may follow another player's fruit choice.
		var kind = str(unit.get_meta("bo_evolution_kind")) if unit.has_meta("bo_evolution_kind") else ""
		if kind == "meca_consumable_fruit":
			data = dlc.meca_fruit
		elif kind == "mutant_consumable_fruit":
			data = dlc.mutant_fruit
		else:
			data = Utils.get_rand_element([dlc.meca_fruit, dlc.mutant_fruit])
	_bo_drop(unit, roll, data)

func spawn_mutation_fruit(unit: Unit) -> void:
	if not _brotato_online_is_online_session_active():
		.spawn_mutation_fruit(unit)
		return
	if not _bo_evolution_active():
		return
	var roll = _brotato_online_get_valid_drop_meta(unit)
	if roll.get("special", "") == "mutation":
		_bo_drop(unit, roll, ItemService.get_dlc_data_by_id("primal_dread").mutation_fruit)

func spawn_meca_parts(unit: Unit) -> void:
	if not _brotato_online_is_online_session_active():
		.spawn_meca_parts(unit)
		return
	if not _bo_evolution_active():
		return
	var roll = _brotato_online_get_valid_drop_meta(unit)
	if roll.get("special", "") == "parts":
		_bo_drop(unit, roll, ItemService.get_dlc_data_by_id("primal_dread").meca_parts_consumable)

func _bo_drop(unit, roll, data) -> void:
	var id = str(roll.get("drop_id", ""))
	if id == "" or data == null or _bo_closed or _bo_removed.has(id) or _bo_ground.has(id):
		return
	_bo_known[id] = roll.special
	var pos = unit.global_position
	var dest = ZoneService.get_rand_pos_in_area(pos, rand_range(50, 100 + unit.stats.gold_spread), 0)
	_bo_spawn_pickup(id, data.duplicate(), dest, pos)

func _bo_spawn_pickup(id: String, data, dest: Vector2, pos: Vector2) -> void:
	var node = get_node_from_pool(_consumable_pool_id, _consumables_container)
	if node == null:
		node = consumable_scene.instance()
		_consumables_container.call_deferred("add_child", node)
		node.connect("picked_up", self, "on_consumable_picked_up")
		yield(node, "ready")
	if _bo_removed.has(id) or _cleaning_up:
		add_node_to_pool(node, _consumable_pool_id)
		return
	node.set_meta("bo_pickup", id)
	node.already_picked_up = false
	node.consumable_data = data
	node.set_texture(data.icon)
	node.drop(dest, 0, pos)
	_consumables.push_back(node)
	_bo_ground[id] = node
	_bo_sync_evolution_drop(id, str(data.my_id))

# Notify only after the fruit exists; received choices never spawn or kill anything.
func _bo_sync_evolution_drop(id: String, kind: String) -> void:
	if BO_SPECIALS.get(kind, "") != "evolution" or id.begins_with("fallback_") or _bo_closed:
		return
	if _bo_evolution_synced.has(id):
		return
	_bo_evolution_synced[id] = true
	var msg = _bo_packet("evolution_drop")
	msg["drop_id"] = id
	msg["kind"] = kind
	var session = _brotato_online_get_session_manager()
	if _brotato_online_is_game_host():
		session.broadcast_message(msg)
	else:
		session.send_battle_message_to_host(msg, true)

func _bo_receive_evolution_drop(msg: Dictionary, sender: int, peer: String) -> void:
	if _bo_closed or _cleaning_up:
		return
	var id = str(msg.get("drop_id", ""))
	var kind = str(msg.get("kind", ""))
	if id == "" or id.begins_with("fallback_") or BO_SPECIALS.get(kind, "") != "evolution":
		return
	if sender >= 0 and _bo_known.get(id, "") != "evolution":
		return
	if _bo_evolution_synced.has(id):
		return
	_bo_evolution_synced[id] = true
	if is_instance_valid(_entity_spawner):
		for enemy in _entity_spawner.get_all_enemies():
			if not is_instance_valid(enemy) or enemy.dead or enemy.is_queued_for_deletion():
				continue
			var roll = _brotato_online_get_valid_drop_meta(enemy)
			if str(roll.get("drop_id", "")) == id and roll.get("special", "") == "evolution":
				enemy.set_meta("bo_evolution_kind", kind)
				break
	# Relay even if the Host already killed this enemy: another peer may still have it.
	if sender >= 0:
		var relay = _bo_packet("evolution_drop")
		relay["drop_id"] = id
		relay["kind"] = kind
		_brotato_online_get_session_manager().broadcast_message(relay, peer)

func _bo_record_pickup(id: String, kind: String, idx: int, full_hp: bool) -> void:
	_bo_removed[id] = true
	var key = str(idx) + ":" + id
	if _bo_received.has(key):
		return
	_bo_received[key] = true
	_bo_outbox.append([id, kind, idx, full_hp, _cleaning_up and _brotato_online_is_game_host()])
	if _bo_outbox.size() >= 32:
		_bo_flush()
	elif not _bo_flush_scheduled:
		_bo_flush_scheduled = true
		get_tree().create_timer(0.08).connect("timeout", self, "_bo_scheduled_flush", [], CONNECT_ONESHOT)

func _on_EndWaveTimer_timeout() -> void:
	if _brotato_online_is_online_session_active():
		_bo_flush()
	._on_EndWaveTimer_timeout()


func _bo_packet(action: String) -> Dictionary:
	return {"msg_type": "dlc_pickups", "action": action, "wave": RunData.current_wave}

func _bo_scheduled_flush() -> void:
	_bo_flush_scheduled = false
	_bo_flush()

func _bo_flush() -> void:
	if _bo_outbox.empty():
		return
	var session = _brotato_online_get_session_manager()
	var msg = _bo_packet("items")
	while not _bo_outbox.empty():
		var n = min(32, _bo_outbox.size())
		msg["items"] = _bo_outbox.slice(0, n - 1)
		if _brotato_online_is_game_host():
			session.broadcast_message(msg)
		else:
			session.send_battle_message_to_host(msg, true)
		for _i in n:
			_bo_outbox.pop_front()

func bo_receive_pickups(msg: Dictionary, sender: int, peer: String) -> void:
	if not _bo_evolution_active():
		return
	if msg.get("action", "") == "evolution_drop":
		_bo_receive_evolution_drop(msg, sender, peer)
		return
	var session = _brotato_online_get_session_manager()
	if msg.get("action", "") != "items":
		return
	var rows = msg.get("items", [])
	if typeof(rows) != TYPE_ARRAY or rows.size() > 32:
		return
	var accepted = []
	for row in rows:
		if typeof(row) != TYPE_ARRAY or row.size() != 5:
			continue
		var idx = int(row[2])
		var id = str(row[0])
		var kind = str(row[1])
		if idx < 0 or idx >= RunData.get_player_count() or not BO_SPECIALS.has(kind):
			continue
		if sender >= 0 and (bool(row[4]) or idx != sender or _bo_known.get(id, "") != BO_SPECIALS[kind]):
			continue
		var key = str(idx) + ":" + id
		if _bo_received.has(key):
			continue
		_bo_received[key] = true
		_bo_removed[id] = true
		var ground = _bo_ground.get(id)
		if is_instance_valid(ground) and str(ground.get_meta("bo_pickup") if ground.has_meta("bo_pickup") else "") == id:
			ground.remove_meta("bo_pickup")
			despawn_consumable(ground)
		_bo_ground.erase(id)
		if _bo_player_dead(idx):
			continue
		if sender >= 0 or bool(row[4]) or not _bo_owns_pickup_slot(idx):
			_bo_apply_remote_reward(kind, idx, bool(row[3]))
		accepted.append(row)
	if sender >= 0 and not accepted.empty():
		var relay = _bo_packet("items")
		relay["items"] = accepted
		session.broadcast_message(relay, peer)

func _bo_apply_remote_reward(kind: String, idx: int, full_hp: bool) -> void:
	var data = ItemService.get_element_safe(ItemService.consumables, kind)
	if data == null:
		var dlc = ItemService.get_dlc_data_by_id("primal_dread")
		if dlc == null:
			return
		match kind:
			"meca_consumable_fruit": data = dlc.meca_fruit
			"mutant_consumable_fruit": data = dlc.mutant_fruit
			"mutation_consumable_fruit": data = dlc.mutation_fruit
			"meca_parts_consumable": data = dlc.meca_parts_consumable
	if data == null:
		return
	# Mirror durable results, never run remote collisions, explosions or hit claims twice.
	var pd = RunData.players_data[idx]
	pd.consumables_picked_up_this_run += 1
	if kind == "mutation_consumable_fruit" and not RunData.is_meca_only(idx):
		pd.pending_mutations += 1
	if full_hp:
		var effects = RunData.get_player_effect(Keys.consumable_stats_while_max_hash, idx)
		for i in effects.size():
			var e = effects[i]
			if e.size() > 2:
				var caps = RunData.max_consumable_stats_gained_this_wave[idx]
				if i >= caps.size() or caps[i][2] >= e[2]:
					continue
				caps[i][2] += e[1]
			RunData.add_stat(e[0], e[1], idx)
			if e[0] == Keys.stat_max_hp_hash:
				RunData.add_tracked_value(idx, Keys.item_extra_stomach_hash, e[1])
	RunData.apply_item_effects(data, idx)

func _bo_owns_pickup_slot(idx: int) -> bool:
	if _brotato_online_is_online_client():
		return idx == _brotato_online_get_local_client_player_index()
	var slots = _brotato_online_get_slot_manager()
	return slots != null and slots.get_local_player_indices().has(idx)

func _bo_player_dead(idx: int) -> bool:
	return idx >= 0 and idx < _players.size() and is_instance_valid(_players[idx]) and _players[idx].dead
