extends Node

const Protocol = preload("res://mods-unpacked/six666-BrotatoOnline/scripts/protocol.gd")


const BROTATO_APP_ID = 1942280
const MAX_LOBBY_MEMBERS = 4
# Brotato 1.2 SpawnRequest/content changes require the same game and wire protocol.
const NETWORK_PROTOCOL_VERSION = Protocol.NETWORK_PROTOCOL_VERSION
const DEFAULT_LAN_PORT = 27462
const LAN_DISCOVERY_PORT = 27463
const LAN_PROTOCOL_VERSION = Protocol.LAN_PROTOCOL_VERSION
# Optional pre-join host mod metadata. This is deliberately independent from
# the gameplay wire version; its own payload format remains unchanged.
const HOST_MODS_FORMAT_VERSION = "1"
const HOST_MODS_LOBBY_CHUNK_CHARS = 1000
const HOST_MODS_LOBBY_MAX_PARTS = 24
const BLOCKLIST_FORMAT_VERSION = "1"
const BLOCKLIST_LOBBY_CHUNK_CHARS = 1000
const BLOCKLIST_LOBBY_MAX_PARTS = 24
const META_PUBLIC_LOBBY_ENABLED = "brotato_online_public_lobby_enabled"
const ROOM_NAME_MAX_LENGTH = 32
const DEFAULT_ROOM_NAME = "Brotato Online"
const QUICK_CHAT_CUSTOM_TEXT_LIMIT = 20
const FEATURE_PLAYER_LIST_KEY = "player_list_enabled"

# GodotSteam exposes these lobby types as integer enums. Keep explicit fallbacks
# because the Brotato build used by the mod does not expose constants uniformly.
const LOBBY_TYPE_FRIENDS_ONLY_FALLBACK = 1
const LOBBY_TYPE_PUBLIC_FALLBACK = 2
const LOBBY_CONNECT_PREFIX = "+connect_lobby "
const LOBBY_JOIN_SUCCESS_RESPONSE = 1
const LOBBY_JOIN_TIMEOUT_MSEC = 12000
const P2P_CHANNEL_MENU = 0
const P2P_CHANNEL_BATTLE = 1
const P2P_CHANNEL_LOBBY_BROWSER = 2
const P2P_POLL_LIMIT_PER_FRAME = 32
const P2P_BATTLE_POLL_LIMIT_PER_FRAME = 64
# Decouple Steam/network polling from render FPS. At very high uncapped FPS the
# old per-frame polling spent several milliseconds repeatedly entering GDScript
# and GodotSteam even when no packets or state changes existed.
const STEAM_CALLBACK_INTERVAL_USEC = 8333 # ~120 Hz
const P2P_BATTLE_POLL_INTERVAL_USEC = 8333 # ~120 Hz
const P2P_MENU_POLL_INTERVAL_USEC = 40000 # 25 Hz
const MENU_ACTION_POLL_INTERVAL_USEC = 50000 # 20 Hz
const MENU_PHASE_SELECTION_POLL_INTERVAL_USEC = 125000 # 8 Hz
const SELECTION_BROADCAST_INTERVAL_MSEC = 250
const MENU_SCENE_BROADCAST_INTERVAL_MSEC = 250
const CLIENT_MENU_INPUT_POLL_INTERVAL_MSEC = 50
const STEAM_NETWORKING_SEND_UNRELIABLE_NO_DELAY = 5
const STEAM_NETWORKING_SEND_RELIABLE = 8
const FORCE_ALL_STEAM_MESSAGES_RELIABLE = false
# SteamNetworkingMessages reliable packets can fail around large payload limits.
# Keep each chunk well below 64KB after the JSON/base64 wrapper is added.
const P2P_JSON_CHUNK_TRIGGER_BYTES = 400 * 1024
const P2P_JSON_CHUNK_RAW_BYTES = 44000
# LAN uses Godot 3.x NetworkedMultiplayerENet. Pre-chunk large state payloads,
# but keep chunks reasonably large to avoid excessive application-level packet
# count. 32 KB raw expands to roughly 43 KB after base64 plus the JSON wrapper.
const LAN_P2P_JSON_CHUNK_RAW_BYTES = 32000
const P2P_JSON_CHUNK_SENDS_PER_FRAME = 1
# When SteamNetworkingMessages refuses a reliable chunk because the send buffer is
# full, keep the packet at the head of the queue and retry after a few frames.
const P2P_JSON_CHUNK_RETRY_DELAY_MSEC = 100
const P2P_JSON_CHUNK_MAX_RETRY_DELAY_MSEC = 1000
const P2P_JSON_CHUNK_TTL_MSEC = 15000
# Latest-state packets are useful only while fresh. They normally bypass the application
# retry queue entirely; this short TTL is a safety net for oversized/chunked state packets.
const P2P_LATEST_STATE_QUEUE_TTL_MSEC = 750
# Retry after 2s, then 4s, then cap at one hello every 8s until a valid Host reply arrives.
const CLIENT_HELLO_RETRY_DELAYS_MSEC = [2000, 4000, 8000]
const CLIENT_SETUP_DUPLICATE_SUPPRESS_MSEC = 5000
const BATTLE_SNAPSHOT_SEND_INTERVAL_MSEC = 120
# Diagnostic switch: do not forward broad death claims/reports or broadcast death_event packets.
const ENABLE_DEATH_REPORT_MESSAGES = false
# Narrow exceptions: allow boss/elite death claims and Vorpal/one-shot boss damage
# claims without re-enabling general entity death sync, which could freeze battles.
# In Brotato, elites and bosses both arrive as category == "boss".
const ENABLE_BOSS_ELITE_DEATH_REPORT_MESSAGES = true
const ENABLE_BOSS_ONE_SHOT_REPORT_MESSAGES = true
const ENABLE_DEATH_EVENT_MESSAGES = false
const GAME_START_COMMIT_LEAD_MSEC = 1200
const CLIENT_GAME_START_EARLY_MSEC = 250
const CLIENT_STALE_MENU_GUARD_MSEC = 10000
const GAME_START_ACK_TIMEOUT_MSEC = 1200
const GAME_START_MAX_WAIT_MSEC = 2200
const GAME_START_READY_TIMEOUT_MSEC = 4500
# Start recovery after the normal scene-ready window plus the observed round trip.
const GAME_START_RECOVERY_MAX_INTERVAL_MSEC = 12000
# A scene that did not finish creating its players can be reloaded at most twice.
const CLIENT_GAME_SCENE_READY_RECOVERY_MSEC = 8000
const CLIENT_GAME_SCENE_MAX_RECOVERY_RELOADS = 2
const HOST_BATTLE_CATCHUP_RETRY_INTERVAL_MSEC = 750
const CLIENT_BATTLE_SNAPSHOT_LOG_INTERVAL_MSEC = 5000
const CLIENT_BATTLE_SNAPSHOT_LOG_FIRST_COUNT = 1
const AUTO_CREATE_LOBBY_ON_OFFICIAL_COOP_CONTINUE = true
const OFFICIAL_COOP_CONTINUE_AUTO_LOBBY_DELAY_MSEC = 300
const HOST_SELECTION_REQUEST_REPLY_MIN_INTERVAL_MSEC = 300
const HOST_SELECTION_REQUEST_SETUP_MIN_INTERVAL_MSEC = 2000
const BROWSER_PING_REPLY_MIN_INTERVAL_MSEC = 100
const RETRY_WAVE_STATE_BROADCAST_INTERVAL_MSEC = 400
const RETRY_WAVE_AUTO_RETRY_MSEC = 15000
const RETRY_WAVE_CHOICE_RESEND_MSEC = 1000
const BATTLE_TERMINAL_STATE_RESEND_MSEC = 500
const BATTLE_START_GENERATION_FENCE_MSEC = 12000
const HOST_RETRY_TERMINAL_SUPPRESS_MSEC = 8000
const HOST_RETRY_BATTLE_SEND_WARMUP_MSEC = 900
const HOST_RETRY_BATTLE_SEND_MAX_WAIT_MSEC = 5000
const HOST_RETRY_FIRST_SNAPSHOT_BLOCK_LOG_MSEC = 500
# First normal battle_snapshot after any synced battle start must come from a live
# battle frame.  Host can briefly have a stale/pre-start WaveTimer at 0 on wave 1.
const HOST_FIRST_BATTLE_SNAPSHOT_MIN_TIME_LEFT_SEC = 1.0

# Network lag diagnostics.  Routine low-cost polling is silent.  Logs are emitted
# only for slow packet handling, send-buffer/backlog pressure, large packets/chunks,
# or repeated medium-cost polling inside a short window.
const BO_NET_DIAG_ENABLED = true
const BO_NET_DIAG_SINGLE_COST_USEC = 10000
const BO_NET_DIAG_BURST_COST_USEC = 3000
const BO_NET_DIAG_BURST_TOTAL_USEC = 20000
const BO_NET_DIAG_BURST_COUNT = 5
const BO_NET_DIAG_BURST_WINDOW_MSEC = 2000
const BO_NET_DIAG_LARGE_PACKET_BYTES = 65536
const BO_NET_DIAG_LARGE_BATCH_BYTES = 131072
const BO_NET_DIAG_PENDING_QUEUE_WARN = 4
const BO_NET_DIAG_PENDING_AGE_WARN_MSEC = 500

var _steam = null
var _steam_ready = false
var _steam_transport = null
var _lan_transport = null
var _lan_discovery = null
var _session_active = false
var _session_id = ""
var _connection_by_peer_key = {}
var _peer_key_by_connection = {}
var _connections = {} # player_index -> {transport, peer, peer_key}
var _session_remote_peer_keys = [] # Includes disconnected in-run slots.
var _kicked_departing_peer_keys = {} # Only the current lobby membership; cleared on leave/rejoin.
var _rejected_peer_keys = {}
var _pending_lan_join = false
var _lan_game_port = DEFAULT_LAN_PORT
var _host_mod_list_payload_cache = ""
var _host_mod_list_cache_ready = false
var _lobby_id = 0
# SessionManager is the sole lobby-metadata writer. Keep the last successfully
# published value per field so periodic session polling does not emit redundant
# lobby_data_update callbacks.
var _lobby_metadata_cache_lobby_id = 0
var _lobby_metadata_cache = {}
var _lobby_joinable_cache_valid = false
var _lobby_joinable_cache = false
var _is_lobby_owner = false
var _online_role = "none" # "none" / "host" / "client". Game authority never follows Steam owner migration.
var _game_host_steam_id = ""
# Unexpected Host loss during battle/shop needs a stronger teardown than a normal
# lobby leave. Freeze the live run before replica entities are freed, then return
# the client to the title screen. This guard prevents duplicate Steam/LAN signals
# from starting the teardown twice.
var _client_host_disconnect_teardown_active = false
# Set only when an unexpected Host loss forces an active run back to the title
# screen. The notice is created after the new title scene is ready, so it cannot
# be destroyed together with the frozen battle/shop scene.
var _host_disconnect_notice_pending = false
var _online_run_slots_locked = false
var _self_steam_id = ""
var _lan_identity_challenges = {} # transport lookup -> challenged run_id
var _members = []
var _open_invite_overlay_after_create = false
var _last_key_time = 0
# Steam may deliver a join request while Brotato is still running its boot-time
# data/language initialization. Keep that request separate from the normal join
# state until the vanilla main menu has appeared once.
var _startup_main_menu_ready = false
var _startup_pending_join_lobby_id = 0
var _pending_join_lobby_id = 0
var _client_join_requested_lobby_id = 0
var _client_join_request_started_msec = 0
var _join_failure_dialog = null
var _join_failure_dialog_parent = null
var _checked_launch_args = false
var _last_selection_broadcast_msec = 0
var _last_broadcast_selection_key = ""
var _last_client_menu_input_poll_msec = 0
var _last_steam_callback_poll_usec = 0
var _last_p2p_battle_poll_usec = 0
var _last_p2p_menu_poll_usec = 0
var _last_menu_action_poll_usec = 0
var _last_menu_phase_selection_poll_usec = 0
var _cached_in_game_scene = false
var _cached_in_normal_shop_scene = false
var _accepted_p2p_sessions = {}
var _pending_received_menu_focus_by_sender = {}
var _pending_received_menu_focus_order = []
var _online_flow_started = false
var _online_flow_left_since_msec = 0
var _host_known_remote_ids = []
var _client_hello_id = ""
var _client_hello_retry_active = false
var _client_resume_assignment_pending = false
var _client_hello_retry_delay_index = 0
var _client_hello_next_retry_msec = 0
var _sent_character_setup_key_by_steam_id = {}
var _sent_weapon_setup_key_by_steam_id = {}
var _sent_scene_transition_key_by_steam_id = {}
var _full_item_list_scene_sync_required_by_steam_id = {}
var _host_scene_transition_payload_cache_key = ""
var _host_scene_transition_payload_cache_msec = 0
var _host_scene_transition_payload_cache_state = {}
var _pending_p2p_chunk_sends = []
var _incoming_p2p_chunks = {}
var _p2p_chunk_seq = 0
var _seen_client_hello_by_steam_id = {}
var _player_list_enabled_by_peer_key = {}
var _client_seen_host_setup_key_by_sender = {}
var _client_seen_host_setup_msec_by_sender = {}
var _last_selection_request_reply_msec_by_steam_id = {}
var _last_selection_request_setup_msec_by_steam_id = {}
var _browser_ping_last_reply_msec_by_steam_id = {}
var _last_host_phase_poll_msec = 0
var _last_battle_snapshot_send_msec = 0
var _last_battle_snapshot_sent_tick_by_steam_id = {}
var _last_battle_reliable_sent_key_by_steam_id = {}
var _client_battle_snapshot_rx_count = 0
var _last_client_battle_snapshot_rx_log_msec = 0
var _last_client_battle_snapshot_rx_tick = -1
var _host_difficulty_intercept_selection_id = 0
var _pending_host_game_start = {}
var _pending_host_game_start_id = 0
var _host_game_start_ack_by_steam_id = {}
var _host_game_start_ready_by_steam_id = {}
var _host_unconfirmed_game_start_by_peer = {}
var _host_game_start_recovery_sent_msec = {}
var _host_game_start_recovery_attempts_by_peer = {}
var _host_pending_battle_catchup_by_peer = {}
var _pending_client_game_start_commit = {}
var _pending_client_game_start_apply_msec = 0
var _pending_client_game_start_deferred_commit = {}
var _pending_client_game_start_deferred_call_queued = false
var _client_game_start_status_requested = 0
var _client_game_start_prepare_msec = 0
var _last_client_game_start_commit_id = 0
var _client_ignore_stale_menu_until_msec = 0
var _client_last_game_scene_apply_msec = 0
var _pending_client_game_scene_ready_start_id = 0
var _sent_client_game_scene_ready_start_id = 0
var _client_game_start_commit_for_scene_recovery = {}
var _client_game_scene_ready_wait_since_msec = 0
var _client_game_scene_recovery_reload_count = 0
var _client_game_scene_recovery_exhausted_logged = false
var _local_run_page_action_seq = 0
var _lobby_toggle_button = null
var _lobby_toggle_panel = null
var _awaiting_steam_versions = 0
var _lobby_toggle_pending_create = false
var _lobby_toggle_close_after_create = false
var _lobby_toggle_signal_guard = false
var _last_lobby_create_failed_result = 0
var _last_lobby_toggle_ui_poll_msec = 0
var _main_menu_online_button = null
var _main_menu_online_button_parent = null
var _main_menu_online_start_pending = false
var _main_menu_online_start_deadline_msec = 0
var _last_main_menu_online_ui_poll_msec = 0
var _character_invite_button = null
var _character_invite_button_parent = null
var _character_lobby_status_label = null
var _last_character_invite_button_ui_poll_msec = 0
var _continue_invite_button = null
var _continue_invite_button_parent = null
var _continue_lobby_status_label = null
var _last_continue_invite_button_ui_poll_msec = 0
var _joining_overlay = null
var _joining_overlay_parent = null
var _joining_overlay_label = null
var _joining_overlay_active = false
var _last_joining_overlay_ui_poll_msec = 0
var _join_presence_cleared_at_boot = false
var _official_continue_auto_lobby_armed = false
var _official_continue_auto_lobby_first_seen_msec = 0
var _official_continue_auto_lobby_done_for_scene_id = 0
var _retry_wave_intercept_scene_id = 0
var _retry_wave_intercept_node_id = 0
var _retry_wave_intercept_button_id = 0
var _retry_wave_intercept_cancel_button_id = 0
var _retry_wave_intercept_ok_button_id = 0
var _retry_wave_ready_by_steam_id = {}
var _retry_wave_ready_context_key = ""
var _retry_wave_local_waiting_context_key = ""
var _retry_wave_last_state_broadcast_msec = 0
var _retry_wave_starting_context_key = ""
var _retry_wave_last_started_context_key = ""
var _retry_wave_host_context_key = ""
var _retry_wave_ending_context_key = ""
var _retry_wave_auto_context_key = ""
var _retry_wave_auto_deadline_msec = 0
var _retry_wave_client_state = {}
var _retry_wave_last_choice_send_msec = 0
var _retry_wave_pending_end_context_key = ""
var _retry_wave_end_applied_context_key = ""
var _client_retry_wave_setting_override_active = false
var _client_retry_wave_setting_before_override = false
var _end_run_intercept_scene_id = 0
var _end_run_intercept_restart_button_id = 0
var _end_run_intercept_new_run_button_id = 0
var _end_run_intercept_exit_button_id = 0
var _last_battle_terminal_state_key_by_steam_id = {}
var _last_battle_terminal_state_msec_by_steam_id = {}
var _host_current_battle_start_id = 0
var _host_current_battle_start_kind = ""
var _host_current_retry_context_key = ""
var _host_battle_start_fence_until_msec = 0
var _host_retry_terminal_suppress_until_msec = 0
var _host_retry_terminal_suppress_scene_id = 0
var _host_retry_battle_send_min_until_msec = 0
var _host_retry_battle_send_deadline_msec = 0
var _host_retry_battle_send_old_scene_id = 0
var _host_retry_battle_send_started_msec = 0
var _host_retry_battle_send_fresh_after_msec = 0
var _host_retry_battle_send_require_fresh_snapshot = false
var _host_retry_first_snapshot_pending_start_id = 0
var _host_retry_first_snapshot_accepted_start_id = 0
var _host_retry_battle_send_last_block_log_msec = 0
var _client_expected_battle_start_id = 0
var _client_expected_battle_start_kind = ""
var _client_expected_retry_context_key = ""
var _client_battle_start_fence_until_msec = 0
var _client_active_battle_start_id = 0
var _client_active_battle_start_kind = ""
var _client_active_retry_context_key = ""
var _pending_client_game_scene_ready_requires_new_scene = false
var _pending_client_game_scene_ready_old_scene_id = 0
var _online_session_generation = 0
var _last_online_character_selection_restage_scene_id = 0
var _bo_net_diag_cost_stats_by_scope = {}
var _bo_net_diag_last_state_key_by_tag = {}
var _bo_net_diag_last_state_msec_by_tag = {}


func _bo_net_diag_log(tag: String, msg: String) -> void:
	if not BO_NET_DIAG_ENABLED:
		return
	print("[BO_LAG][NET][" + tag + "] " + msg)



func _bo_net_diag_cost(scope: String, start_usec: int, extra: String = "") -> void:
	if not BO_NET_DIAG_ENABLED:
		return
	var cost = OS.get_ticks_usec() - start_usec
	var now = OS.get_ticks_msec()
	if cost >= BO_NET_DIAG_SINGLE_COST_USEC:
		_bo_net_diag_log("SLOW", "scope=" + scope + " us=" + str(cost) + " " + extra)
		return
	if cost < BO_NET_DIAG_BURST_COST_USEC:
		return
	var stats = _bo_net_diag_cost_stats_by_scope.get(scope, {})
	if typeof(stats) != TYPE_DICTIONARY or stats.empty() or now - int(stats.get("start_msec", now)) > BO_NET_DIAG_BURST_WINDOW_MSEC:
		stats = {"start_msec": now, "count": 0, "total_usec": 0, "max_usec": 0, "last_log_msec": 0}
	stats["count"] = int(stats.get("count", 0)) + 1
	stats["total_usec"] = int(stats.get("total_usec", 0)) + cost
	stats["max_usec"] = max(int(stats.get("max_usec", 0)), cost)
	_bo_net_diag_cost_stats_by_scope[scope] = stats
	var should_log = int(stats.get("count", 0)) >= BO_NET_DIAG_BURST_COUNT or int(stats.get("total_usec", 0)) >= BO_NET_DIAG_BURST_TOTAL_USEC
	if not should_log:
		return
	if now - int(stats.get("last_log_msec", 0)) < BO_NET_DIAG_BURST_WINDOW_MSEC:
		return
	stats["last_log_msec"] = now
	_bo_net_diag_cost_stats_by_scope[scope] = stats
	_bo_net_diag_log("BURST", "scope=" + scope + " count=" + str(stats.get("count", 0)) + " total_us=" + str(stats.get("total_usec", 0)) + " max_us=" + str(stats.get("max_usec", 0)) + " window_ms=" + str(now - int(stats.get("start_msec", now))) + " " + extra)


func _bo_net_diag_state_change(tag: String, key: String, msg: String, min_interval_msec: int = BO_NET_DIAG_BURST_WINDOW_MSEC) -> void:
	if not BO_NET_DIAG_ENABLED:
		return
	var now = OS.get_ticks_msec()
	var last_key = str(_bo_net_diag_last_state_key_by_tag.get(tag, ""))
	var last_msec = int(_bo_net_diag_last_state_msec_by_tag.get(tag, 0))
	if key == last_key and now - last_msec < min_interval_msec:
		return
	_bo_net_diag_last_state_key_by_tag[tag] = key
	_bo_net_diag_last_state_msec_by_tag[tag] = now
	_bo_net_diag_log(tag, msg)


func _bo_net_diag_message_summary(message: Dictionary) -> String:
	if typeof(message) != TYPE_DICTIONARY:
		return "msg=null"
	var msg_type = str(message.get("msg_type", ""))
	var parts = ["type=" + msg_type]
	if message.has("screen"):
		parts.append("screen=" + str(message.get("screen", "")))
	if message.has("action_type"):
		parts.append("action=" + str(message.get("action_type", "")))
	if message.has("tick"):
		parts.append("tick=" + str(message.get("tick", 0)))
	elif message.has("t"):
		parts.append("tick=" + str(message.get("t", 0)))
	if message.has("battle_start_id") or message.has("bs"):
		parts.append("bs=" + str(_extract_battle_start_id(message)))
	if message.has("compact"):
		parts.append("compact=" + str(message.get("compact", false)))
	return " ".join(parts)


func _bo_net_diag_log_large_or_queued_send(target_steam_id: String, msg_type: String, payload_size: int, channel: int, reliable: bool, reason: String, pending_count: int = -1) -> void:
	if not BO_NET_DIAG_ENABLED:
		return
	if payload_size < BO_NET_DIAG_LARGE_PACKET_BYTES and pending_count < BO_NET_DIAG_PENDING_QUEUE_WARN and reason != "send_failed":
		return
	var key = reason + ":" + msg_type + ":" + str(channel) + ":" + str(payload_size) + ":" + str(pending_count)
	_bo_net_diag_state_change("SEND", key, "reason=" + reason + " type=" + msg_type + " bytes=" + str(payload_size) + " channel=" + str(channel) + " reliable=" + str(reliable) + " pending=" + str(pending_count) + " target=" + target_steam_id, 1000)


func _connect_ui_language_signal() -> void:
	if ProgressData == null:
		return
	if not ProgressData.has_signal("language_changed"):
		return
	if not ProgressData.is_connected("language_changed", self, "_on_ui_language_changed"):
		ProgressData.connect("language_changed", self, "_on_ui_language_changed")


func _on_ui_language_changed() -> void:
	_update_lobby_toggle_button_state()
	_update_main_menu_online_button_state()
	_update_character_invite_button_state()
	_update_continue_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()


func _ui_text(key: String) -> String:
	var translation_key = "BROTATO_ONLINE_STEAM_" + key.to_upper()
	var parent = get_parent()
	if parent != null:
		var i18n = parent.get_node_or_null("BrotatoOnlineI18n")
		if i18n != null and i18n.has_method("get_text"):
			return str(i18n.call("get_text", translation_key))
	return translation_key


func get_protocol_mismatch_text(message: Dictionary, include_lan: bool = false) -> String:
	var unknown = _ui_text("version_unknown")
	var peer_lan = message.get("protocol_version", null)
	if include_lan and int(message.get("protocol_version", 0)) != LAN_PROTOCOL_VERSION:
		return _ui_text("lan_version_details") % [str(LAN_PROTOCOL_VERSION), Protocol.display_version(peer_lan, unknown)]
	return Protocol.format_mismatch(_ui_text("join_failed_protocol_mismatch"), _ui_text("game_version_mismatch"), message.get("mod_version", ""), message.get("game_version", ""), unknown)


func _disable_custom_button_auto_translation(button: Node) -> void:
	if button != null and button.has_method("set_message_translation"):
		button.set_message_translation(false)


func _ready() -> void:
	pause_mode = Node.PAUSE_MODE_PROCESS
	set_process(true)
	set_process_input(true)
	_connect_ui_language_signal()
	call_deferred("_bind_transports")
	call_deferred("_check_launch_join_args")
	_update_online_session_runtime_flag()


func _bind_transports() -> void:
	var parent = get_parent()
	if parent == null:
		return
	_steam_transport = parent.get_node_or_null("BrotatoOnlineSteamTransport")
	_lan_transport = parent.get_node_or_null("BrotatoOnlineLanTransport")
	_lan_discovery = parent.get_node_or_null("BrotatoOnlineLanDiscovery")
	if _steam_transport != null:
		_steam = _steam_transport.get_steam()
		_steam_ready = _steam_transport.is_available()
		_connect_steam_transport_signals()
	else:
		_setup_steam()
		_connect_steam_signals()
	if _lan_transport != null:
		_connect_transport_signal(_lan_transport, "peer_connected", "_on_transport_peer_connected")
		_connect_transport_signal(_lan_transport, "peer_disconnected", "_on_transport_peer_disconnected")
		_connect_transport_signal(_lan_transport, "packet_received", "_on_transport_packet_received")
		_connect_transport_signal(_lan_transport, "connection_failed", "_on_transport_connection_failed")
	_bind_slot_manager_signals()
	_clear_stale_join_presence_at_boot()


func _bind_slot_manager_signals() -> void:
	var slot_manager = _get_slot_manager()
	if slot_manager == null:
		return
	if slot_manager.has_signal("host_local_topology_changed") and not slot_manager.is_connected("host_local_topology_changed", self, "_on_host_local_topology_changed"):
		var _slot_signal_err = slot_manager.connect("host_local_topology_changed", self, "_on_host_local_topology_changed")


func _on_host_local_topology_changed(_local_player_indices: Array) -> void:
	if not _session_active or not _is_game_host() or _should_freeze_online_run_slots():
		return
	if not _is_host_at_character_selection_for_lobby():
		return

	# Vanilla has already appended the Host-local slot. Existing remote player_index
	# values stay untouched; only invalidate menu/setup dedup state and rebroadcast
	# the authoritative topology.
	for peer_key_value in _connection_by_peer_key.keys():
		_refresh_player_connection(str(peer_key_value))
	_last_broadcast_selection_key = ""
	_sent_character_setup_key_by_steam_id.clear()
	_sent_weapon_setup_key_by_steam_id.clear()
	_sync_host_local_join_listening_state()
	_publish_session_metadata()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()
	_schedule_prime_and_broadcast_after_remote_join()


func _sync_host_local_join_listening_state() -> void:
	if not _session_active or not _is_game_host() or _should_freeze_online_run_slots():
		return
	if not _is_host_at_character_selection_for_lobby():
		return
	# Vanilla local join should remain available while the online room still has a
	# game-player slot. Disable it at 4/4 so a pending/remote-reserved slot cannot
	# race with a newly-added Host local player.
	CoopService.listening_for_inputs = get_session_member_count() < MAX_LOBBY_MEMBERS


func _connect_steam_transport_signals() -> void:
	for pair in [
		["lobby_created", "_on_lobby_created"],
		["lobby_joined", "_on_lobby_joined"],
		["lobby_chat_update", "_on_lobby_chat_update"],
		["lobby_data_update", "_on_lobby_data_update"],
		["lobby_join_requested", "_on_lobby_join_requested"],
		["rich_presence_join_requested", "_on_rich_presence_join_requested"],
		["join_game_requested", "_on_join_game_requested"],
		["network_messages_session_request", "_on_network_messages_session_request"],
		["network_messages_session_failed", "_on_network_messages_session_failed"]
	]:
		_connect_transport_signal(_steam_transport, pair[0], pair[1])


func _connect_transport_signal(transport: Node, signal_name: String, method_name: String) -> void:
	if transport != null and transport.has_signal(signal_name) and not transport.is_connected(signal_name, self, method_name):
		transport.connect(signal_name, self, method_name)


func join_lan(address: String, port: int = DEFAULT_LAN_PORT) -> void:
	address = address.strip_edges()
	if address == "" or port <= 0 or port > 65535:
		_show_join_failure(_ui_text("join_failed_invalid"))
		return
	if _session_active:
		leave_lobby()
	_reset_transient_online_state_for_new_session("join_lan")
	_online_flow_started = false
	_online_flow_left_since_msec = 0
	_pending_lan_join = true
	_online_role = "client"
	_client_join_request_started_msec = OS.get_ticks_msec()
	if _lan_transport == null or int(_lan_transport.start_client(address, port)) != OK:
		_pending_lan_join = false
		_online_role = "none"
		_show_join_failure(_ui_text("join_failed_lan_unavailable"))
	_update_online_session_runtime_flag()


func _on_transport_peer_connected(transport: Node, peer) -> void:
	if transport != _lan_transport:
		return
	if _is_game_host() and _session_active:
		var identity = _get_identity_manager()
		if identity == null:
			transport.close_peer(peer)
			return
		var run_id = identity.run_id_for_handshake()
		_challenge_lan_identity(peer, run_id)
	else:
		# A LAN client becomes active only after the host's welcome supplies the
		# shared session id and its assigned opaque peer key.
		_peer_key_by_connection[_connection_lookup_key(transport, peer)] = "__pending_host__"


func _on_transport_peer_disconnected(transport: Node, peer) -> void:
	var lookup_key = _connection_lookup_key(transport, peer)
	_lan_identity_challenges.erase(lookup_key)
	var peer_key = str(_peer_key_by_connection.get(lookup_key, ""))
	_peer_key_by_connection.erase(lookup_key)
	var connection = _connection_by_peer_key.get(peer_key, {})
	if peer_key != "" and peer_key != "__pending_host__" and connection.get("transport", null) == transport and connection.get("peer", null) == peer:
		_connection_by_peer_key.erase(peer_key)
		_seen_client_hello_by_steam_id.erase(peer_key)
		_remove_player_connection(peer_key)
		_drop_pending_p2p_sends_for_target(peer_key)
	if not _is_game_host() and transport == _lan_transport and _session_active:
		_handle_client_host_disconnect("lan_peer_disconnected")
	elif _is_game_host():
		_publish_session_metadata()


func _on_transport_connection_failed(transport: Node, reason) -> void:
	if transport == _lan_transport and _pending_lan_join:
		_pending_lan_join = false
		_online_role = "none"
		_client_join_request_started_msec = 0
		_update_online_session_runtime_flag()
		_show_join_failure(_ui_text("join_failed_lan_unavailable") + " (" + str(reason) + ")")


func _on_transport_packet_received(transport: Node, peer, data: PoolByteArray, channel: int) -> void:
	if data.empty():
		return
	var parsed = parse_json(data.get_string_from_utf8())
	if typeof(parsed) == TYPE_DICTIONARY:
		var transport_msg_type = str(parsed.get("msg_type", ""))
		if transport_msg_type == "transport_identity_request" or transport_msg_type == "transport_identity":
			_handle_transport_identity(transport, peer, parsed)
			return
		if transport_msg_type == "transport_welcome":
			_handle_transport_welcome(transport, peer, parsed)
			return
		if transport_msg_type == "transport_session_id":
			_handle_transport_session_id(transport, parsed)
			return
	var lookup_key = _connection_lookup_key(transport, peer)
	var peer_key = str(_peer_key_by_connection.get(lookup_key, ""))
	# A claimed sender must belong to this exact transport connection. A different
	# ENet peer cannot use another player's sender field to acquire their character.
	if transport == _lan_transport and typeof(parsed) == TYPE_DICTIONARY:
		var declared_peer_key = str(parsed.get("sender_steam_id", ""))
		var declared_connection = _connection_by_peer_key.get(declared_peer_key, {})
		if declared_peer_key != "" and declared_peer_key != "0" and typeof(declared_connection) == TYPE_DICTIONARY and declared_connection.get("transport", null) == transport and declared_connection.get("peer", null) == peer:
			peer_key = declared_peer_key
			_peer_key_by_connection[lookup_key] = declared_peer_key
	if peer_key == "" or peer_key == "__pending_host__":
		return
	_handle_raw_p2p_packet({"sender": peer_key, "bytes": data, "channel": channel})


func _handle_transport_identity(transport: Node, peer, message: Dictionary) -> void:
	if transport != _lan_transport:
		return
	var identity = _get_identity_manager()
	if identity == null:
		return
	var msg_type = str(message.get("msg_type", ""))
	if msg_type == "transport_identity_request":
		if _is_game_host() or not (_pending_lan_join or (_session_active and _online_role == "client")):
			return
		if int(message.get("protocol_version", 0)) != LAN_PROTOCOL_VERSION or not Protocol.is_compatible(message.get("mod_version", ""), message.get("game_version", "")):
			_fail_lan_handshake(transport, "join_failed_protocol_mismatch", message)
			return
		var credential = identity.client_identity_for_run(str(message.get("run_id", "")))
		if credential.empty():
			_fail_lan_handshake(transport, "identity_failed")
			return
		credential["msg_type"] = "transport_identity"
		credential["run_id"] = str(message.run_id)
		credential["protocol_version"] = LAN_PROTOCOL_VERSION
		credential["mod_version"] = NETWORK_PROTOCOL_VERSION
		credential["game_version"] = Protocol.get_game_version()
		transport.send_packet(peer, to_json(credential).to_utf8(), P2P_CHANNEL_MENU, true)
		return
	if not _is_game_host() or not _session_active:
		return
	var lookup_key = _connection_lookup_key(transport, peer)
	if not _lan_identity_challenges.has(lookup_key):
		return
	var challenge = _lan_identity_challenges[lookup_key]
	if str(message.get("run_id", "")) != str(challenge.run_id):
		return # A delayed response to the previous run cannot replace credentials.
	var peer_key = "lan:" + str(message.get("installation_id", ""))
	var existing = _connection_by_peer_key.get(peer_key, {})
	var authenticated_existing = str(challenge.get("existing_owner", "")) == peer_key and existing.get("transport", null) == transport and existing.get("peer", null) == peer
	var accepted = int(message.get("protocol_version", 0)) == LAN_PROTOCOL_VERSION and Protocol.is_compatible(message.get("mod_version", ""), message.get("game_version", ""))
	accepted = accepted and identity.accept_lan_identity(str(message.get("installation_id", "")), str(message.get("resume_token", "")), authenticated_existing)
	var reason = "identity_failed"
	if accepted:
		accepted = _register_remote_connection(peer_key, transport, peer)
		reason = _remote_connection_rejection_reason(peer_key, transport, peer) if not accepted else ""
	var welcome = {"msg_type": "transport_welcome", "accepted": accepted, "identity_refresh": authenticated_existing, "protocol_version": LAN_PROTOCOL_VERSION, "mod_version": NETWORK_PROTOCOL_VERSION, "game_version": Protocol.get_game_version(), "session_id": _get_wire_session_id(), "assigned_peer_key": peer_key if accepted else "", "host_peer_key": _self_steam_id, "member_count": get_session_member_count(), "member_limit": MAX_LOBBY_MEMBERS, "state": get_lobby_state(), "resume_assignment_pending": _is_in_official_coop_resume_scene(), "reason": "" if accepted else reason}
	# Tokens remain private to the initial LAN handshake. Do not log or broadcast.
	transport.send_packet(peer, to_json(welcome).to_utf8(), P2P_CHANNEL_MENU, true)
	if not accepted:
		# ENet must deliver the reliable refusal before disconnecting, otherwise
		# clients only see a transport loss and repeatedly reconnect without a reason.
		transport.close_peer(peer, false)
	else:
		_sync_host_coop_slots_from_lobby()
		_publish_session_metadata()


func _challenge_lan_identity(peer, run_id: String) -> void:
	var lookup = _connection_lookup_key(_lan_transport, peer)
	_lan_identity_challenges[lookup] = {"run_id": run_id, "peer": peer, "existing_owner": str(_peer_key_by_connection.get(lookup, ""))}
	# Earlier clients reject this welcome's wire version before reading the
	# not-yet-assigned connection fields.
	_lan_transport.send_packet(peer, to_json({"msg_type": "transport_welcome", "accepted": true, "identity_required": true, "protocol_version": LAN_PROTOCOL_VERSION, "mod_version": NETWORK_PROTOCOL_VERSION, "game_version": Protocol.get_game_version()}).to_utf8(), P2P_CHANNEL_MENU, true)
	_lan_transport.send_packet(peer, to_json({"msg_type": "transport_identity_request", "run_id": run_id, "protocol_version": LAN_PROTOCOL_VERSION, "mod_version": NETWORK_PROTOCOL_VERSION, "game_version": Protocol.get_game_version()}).to_utf8(), P2P_CHANNEL_MENU, true)


func refresh_lan_identities_for_run(run_id: String) -> void:
	if not _session_active or not _is_game_host() or _lan_transport == null:
		return
	var peers = []
	for connection in _connection_by_peer_key.values():
		if connection.get("transport", null) == _lan_transport and not peers.has(connection.peer):
			peers.append(connection.peer)
	for challenge in _lan_identity_challenges.values():
		if not peers.has(challenge.peer):
			peers.append(challenge.peer)
	for peer in peers:
		_challenge_lan_identity(peer, run_id)


func _handle_transport_welcome(transport: Node, peer, welcome: Dictionary) -> void:
	if transport != _lan_transport or _is_game_host():
		return
	if int(welcome.get("protocol_version", 0)) != LAN_PROTOCOL_VERSION or not Protocol.is_compatible(welcome.get("mod_version", ""), welcome.get("game_version", "")):
		_fail_lan_handshake(transport, "join_failed_protocol_mismatch", welcome)
		return
	if not bool(welcome.get("accepted", false)):
		var reason = str(welcome.get("reason", "room_full"))
		var error_key = "join_failed_room_full"
		if reason in ["identity_failed", "duplicate_identity", "resume_reassignment_required"]:
			error_key = reason
		_fail_lan_handshake(transport, error_key)
		return
	if bool(welcome.get("identity_required", false)):
		return # Only the later, authenticated welcome completes the join.
	if bool(welcome.get("identity_refresh", false)) and _session_active and _online_role == "client" and str(welcome.get("assigned_peer_key", "")) == _self_steam_id and str(welcome.get("session_id", "")) == _session_id and str(welcome.get("host_peer_key", "")) == _game_host_steam_id:
		return # Rotating a run credential must not restart the joined client's flow.
	if str(welcome.get("session_id", "")) == "" or str(welcome.get("assigned_peer_key", "")) == "" or str(welcome.get("host_peer_key", "")) == "":
		_fail_lan_handshake(transport, "identity_failed")
		return
	_session_id = str(welcome.get("session_id", ""))
	_self_steam_id = str(welcome.get("assigned_peer_key", ""))
	_game_host_steam_id = str(welcome.get("host_peer_key", ""))
	_session_active = true
	_pending_lan_join = false
	_online_role = "client"
	_client_resume_assignment_pending = bool(welcome.get("resume_assignment_pending", false))
	# transport_welcome only confirms that the LAN transport handshake finished.
	# The client may still be on the title/public-lobby scene while waiting for the
	# Host's character/weapon/menu_scene_state. Starting the online-flow lifecycle
	# here makes _poll_online_flow_lifecycle() treat that waiting scene as "left the
	# run" and call leave_lobby() after 1.2 seconds. Match the Steam path: only mark
	# the flow started when a real Host setup/scene message is received.
	_online_flow_started = false
	_online_flow_left_since_msec = 0
	_client_join_request_started_msec = 0
	var lookup_key = _connection_lookup_key(transport, peer)
	_peer_key_by_connection[lookup_key] = _game_host_steam_id
	_connection_by_peer_key[_game_host_steam_id] = {"transport": transport, "peer": peer, "peer_key": _game_host_steam_id}
	_update_online_session_runtime_flag()
	_start_client_hello_retry()
	_send_client_hello_to_host()


func _fail_lan_handshake(transport: Node, error_key: String, version_message: Dictionary = {}) -> void:
	if _session_active:
		leave_lobby()
	else:
		_pending_lan_join = false
		_online_role = "none"
		_client_join_request_started_msec = 0
		_peer_key_by_connection.clear()
		transport.stop()
		_update_online_session_runtime_flag()
	_show_join_failure(get_protocol_mismatch_text(version_message, true) if error_key == "join_failed_protocol_mismatch" else _ui_text(error_key))


func _handle_transport_session_id(transport: Node, message: Dictionary) -> void:
	if transport != _lan_transport or _is_game_host():
		return
	if int(message.get("protocol_version", 0)) != LAN_PROTOCOL_VERSION:
		return
	if not Protocol.is_compatible(message.get("mod_version", ""), message.get("game_version", "")):
		return
	var next_session_id = str(message.get("session_id", ""))
	if next_session_id == "":
		return
	_session_id = next_session_id


func _broadcast_transport_session_id() -> void:
	if not _is_game_host() or _lan_transport == null:
		return
	var wire_session_id = _get_wire_session_id()
	if wire_session_id == "":
		return
	var payload = to_json({
		"msg_type": "transport_session_id",
		"protocol_version": LAN_PROTOCOL_VERSION,
		"mod_version": NETWORK_PROTOCOL_VERSION,
		"game_version": Protocol.get_game_version(),
		"session_id": wire_session_id
	}).to_utf8()
	for peer_key in _connection_by_peer_key.keys():
		var connection = _connection_by_peer_key.get(peer_key, {})
		if typeof(connection) != TYPE_DICTIONARY or connection.empty():
			continue
		if connection.get("transport", null) != _lan_transport:
			continue
		_lan_transport.send_packet(connection.get("peer", null), payload, P2P_CHANNEL_MENU, true)


func _valid_steam_member_id(key: String) -> bool:
	return key.is_valid_integer() and int(key) > 0


func _remote_connection_rejection_reason(peer_key: String, transport: Node, peer) -> String:
	if transport == _steam_transport and not _valid_steam_member_id(peer_key):
		return "invalid_identity"
	if _kicked_departing_peer_keys.has(peer_key):
		return "room_full"
	if peer_key == "" or peer_key == _self_steam_id:
		return "duplicate_identity"
	if _connection_by_peer_key.has(peer_key):
		var existing = _connection_by_peer_key[peer_key]
		if existing.get("transport", null) != transport or existing.get("peer", null) != peer:
			return "duplicate_identity"
		return ""
	var identity = _get_identity_manager()
	if identity != null and not identity.can_admit_peer(peer_key):
		return "resume_reassignment_required"
	if not _session_remote_peer_keys.has(peer_key) and (_should_freeze_online_run_slots() or get_session_member_count() >= MAX_LOBBY_MEMBERS):
		return "room_full"
	return ""


func _register_remote_connection(peer_key: String, transport: Node, peer) -> bool:
	var reason = _remote_connection_rejection_reason(peer_key, transport, peer)
	if reason != "":
		# Reject a second connection without poisoning the live owner's admission.
		if reason == "duplicate_identity":
			return false
		_rejected_peer_keys[peer_key] = true
		if reason == "room_full" and transport != null and transport != _lan_transport and transport.has_method("close_peer"):
			transport.close_peer(peer)
		return false
	_rejected_peer_keys.erase(peer_key)
	# Only the same stable owner can reconnect to a reserved slot. Never consume
	# the first disconnected player's slot for an unrelated/new connection.
	if not _session_remote_peer_keys.has(peer_key):
		_session_remote_peer_keys.append(peer_key)

	_connection_by_peer_key[peer_key] = {"transport": transport, "peer": peer, "peer_key": peer_key}
	_peer_key_by_connection[_connection_lookup_key(transport, peer)] = peer_key
	_remember_host_remote_id(peer_key)
	_refresh_player_connection(peer_key)
	return true


func refresh_resume_candidates() -> void:
	if _session_active and _is_game_host():
		# Includes members rejected before the host opened reassignment, even if
		# the Steam member list has not changed since their initial admission.
		_refresh_lobby_members()


func _get_identity_manager():
	return get_parent().get_node_or_null("BrotatoOnlinePlayerIdentityManager")


func commit_resume_peer_order(layout: Array) -> void:
	var ordered = []
	for slot in layout:
		var key = str(slot.get("peer_key", ""))
		if key != "":
			ordered.append(key)
	# Unassigned waiting connections leave before the authoritative shop is sent.
	for key in _connection_by_peer_key.keys():
		if not ordered.has(str(key)):
			var connection = _connection_by_peer_key[key]
			_drop_pending_p2p_sends_for_target(str(key))
			_peer_key_by_connection.erase(_connection_lookup_key(connection.transport, connection.peer))
			_connection_by_peer_key.erase(key)
			if connection.transport.has_method("close_peer"):
				connection.transport.close_peer(connection.peer)
	_session_remote_peer_keys = ordered
	_host_known_remote_ids = ordered.duplicate()
	_connections.clear()
	for key in ordered:
		_refresh_player_connection(str(key))
	_last_broadcast_selection_key = ""
	_sent_scene_transition_key_by_steam_id.clear()
	_publish_session_metadata()


func _connection_lookup_key(transport: Node, peer) -> String:
	return str(transport.get_instance_id()) + ":" + str(peer)


func _refresh_player_connection(peer_key: String) -> void:
	var slot_manager = _get_slot_manager()
	if slot_manager == null or not slot_manager.has_method("get_player_index_for_steam_id"):
		return
	var player_index = int(slot_manager.get_player_index_for_steam_id(peer_key))
	if player_index >= 0 and _connection_by_peer_key.has(peer_key):
		_connections[player_index] = _connection_by_peer_key[peer_key]


func _remove_player_connection(peer_key: String) -> void:
	for player_index in _connections.keys():
		var connection = _connections[player_index]
		if typeof(connection) == TYPE_DICTIONARY and str(connection.get("peer_key", "")) == peer_key:
			_connections.erase(player_index)


func _rebind_remote_slot(old_peer_key: String, new_peer_key: String) -> void:
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("rebind_remote_peer_key"):
		slot_manager.rebind_remote_peer_key(old_peer_key, new_peer_key)


func send_to_player(player_index: int, data: PoolByteArray, channel: int = P2P_CHANNEL_MENU, reliable: bool = true) -> bool:
	if not _connections.has(player_index):
		return false
	var connection = _connections[player_index]
	return bool(connection.transport.send_packet(connection.peer, data, channel, reliable))


func get_player_index_for_peer(peer_key: String) -> int:
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_player_index_for_steam_id"):
		return int(slot_manager.get_player_index_for_steam_id(peer_key))
	return -1


func send_message_to_host(message: Dictionary, reliable: bool = true) -> bool:
	if not _session_active or _is_game_host():
		return false
	return _send_p2p_json(_get_game_host_steam_id(), message, reliable)


func broadcast_message(message: Dictionary, except_peer_key: String = "", reliable: bool = true) -> bool:
	if not _session_active or not _is_game_host():
		return false
	var sent_any = false
	for peer_key_value in _get_remote_ids_for_host_sync():
		var peer_key = str(peer_key_value)
		if peer_key == "" or peer_key == except_peer_key:
			continue
		sent_any = _send_p2p_json(peer_key, message, reliable) or sent_any
	return sent_any


func get_session_member_count() -> int:
	# Public/lobby capacity is game-player capacity, not machine/Steam-member count.
	# A Host can own several local players while every remote peer still owns one.
	if _session_active and _is_game_host():
		var identity = _get_identity_manager()
		if identity != null and identity.is_resume_pending():
			return int(max(1, _get_host_local_player_count_for_capacity())) + _connection_by_peer_key.size()
		return int(max(1, _get_host_local_player_count_for_capacity())) + int(_session_remote_peer_keys.size())
	if _session_active:
		return int(max(max(1, int(CoopService.connected_players.size())), int(_members.size())))
	return int(max(1, int(_members.size())))


func _get_host_local_player_count_for_capacity() -> int:
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_host_local_player_count"):
		return int(slot_manager.get_host_local_player_count())

	# Fallback for an unusually early call before OnlinePlayerSlotManager is ready.
	var remote_count = 0
	if slot_manager != null and slot_manager.has_method("is_remote_player_index"):
		for i in range(CoopService.connected_players.size()):
			if bool(slot_manager.is_remote_player_index(i)):
				remote_count += 1
	return int(max(1, int(CoopService.connected_players.size()) - remote_count))


func get_lobby_state() -> String:
	if _is_host_at_character_selection_for_lobby() or _is_in_official_coop_resume_scene():
		return "character_selection"
	if _is_in_shop_scene():
		return "shop"
	if _is_in_game_scene():
		return "battle"
	return "menu"


func get_host_mod_list_payload() -> String:
	# The loaded mod set is stable after startup, so build this only when a lobby
	# actually needs to publish it. We intentionally inspect ModLoader's live child
	# nodes instead of scanning every unpacked folder, which would include disabled
	# or otherwise unloaded packages.
	if _host_mod_list_cache_ready:
		return _host_mod_list_payload_cache

	var mods = []
	var tree = get_tree()
	var loader_root = null
	if tree != null and tree.root != null:
		loader_root = tree.root.get_node_or_null("ModLoader")
	if loader_root != null:
		for child in loader_root.get_children():
			if child == null or not is_instance_valid(child):
				continue
			var mod_id = str(child.name).strip_edges()
			if mod_id == "":
				continue
			var manifest_path = ModLoaderMod.get_unpacked_dir().plus_file(mod_id).plus_file("manifest.json")
			var manifest_file = File.new()
			if not manifest_file.file_exists(manifest_path):
				continue
			if manifest_file.open(manifest_path, File.READ) != OK:
				continue
			var parsed_manifest = parse_json(manifest_file.get_as_text())
			manifest_file.close()
			if typeof(parsed_manifest) != TYPE_DICTIONARY:
				continue

			var display_name = str(parsed_manifest.get("name", mod_id)).strip_edges()
			if display_name == "":
				display_name = mod_id
			mods.append({
				"id": mod_id,
				"name": display_name,
				"version": str(parsed_manifest.get("version_number", "")).strip_edges()
			})

	_host_mod_list_payload_cache = to_json(mods)
	_host_mod_list_cache_ready = true
	return _host_mod_list_payload_cache


func _publish_host_mod_lobby_data() -> void:
	if _steam == null or _lobby_id == 0 or not _steam_has_method("setLobbyData"):
		return
	var payload = get_host_mod_list_payload()
	var part_count = max(1, int(ceil(float(payload.length()) / float(HOST_MODS_LOBBY_CHUNK_CHARS))))
	_set_lobby_metadata_if_changed("host_mods_format", HOST_MODS_FORMAT_VERSION)
	if part_count > HOST_MODS_LOBBY_MAX_PARTS:
		# Do not publish malformed/truncated JSON. This edge case remains purely
		# informational and must never affect whether the room can be joined.
		_set_lobby_metadata_if_changed("host_mods_parts", "0")
		_set_lobby_metadata_if_changed("host_mods_too_large", "1")
		return

	_set_lobby_metadata_if_changed("host_mods_parts", str(part_count))
	_set_lobby_metadata_if_changed("host_mods_too_large", "0")
	for i in range(part_count):
		var offset = i * HOST_MODS_LOBBY_CHUNK_CHARS
		var chunk = payload.substr(offset, HOST_MODS_LOBBY_CHUNK_CHARS)
		_set_lobby_metadata_if_changed("host_mods_" + str(i), chunk)


func refresh_public_blocklist_metadata() -> void:
	# Changing the list never touches live connections. It only refreshes optional
	# lobby metadata used by future public-lobby browser results.
	if not _is_game_host():
		return
	_publish_public_blocklist_lobby_data()


func _get_mod_settings_manager():
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineModSettingsManager")


func _publish_public_blocklist_lobby_data() -> void:
	if _steam == null or _lobby_id == 0 or not _steam_has_method("setLobbyData"):
		return
	var settings_manager = _get_mod_settings_manager()
	var tokens = []
	if settings_manager != null and settings_manager.has_method("get_blocked_steam_ids") and settings_manager.has_method("make_public_block_token"):
		for blocked_id in settings_manager.call("get_blocked_steam_ids"):
			var token = str(settings_manager.call("make_public_block_token", _self_steam_id, str(blocked_id)))
			if token != "":
				tokens.append(token)
	var payload = ",".join(tokens)
	var part_count = 0
	if payload != "":
		part_count = int(ceil(float(payload.length()) / float(BLOCKLIST_LOBBY_CHUNK_CHARS)))
	_set_lobby_metadata_if_changed("blocklist_format", BLOCKLIST_FORMAT_VERSION)
	if part_count > BLOCKLIST_LOBBY_MAX_PARTS:
		# The settings manager caps the list below this in normal use. If metadata
		# still overflows, publish no reciprocal filter rather than truncated data.
		_set_lobby_metadata_if_changed("blocklist_parts", "0")
		return
	_set_lobby_metadata_if_changed("blocklist_parts", str(part_count))
	for i in range(part_count):
		var offset = i * BLOCKLIST_LOBBY_CHUNK_CHARS
		_set_lobby_metadata_if_changed("blocklist_" + str(i), payload.substr(offset, BLOCKLIST_LOBBY_CHUNK_CHARS))


func _reset_lobby_metadata_cache() -> void:
	_lobby_metadata_cache_lobby_id = 0
	_lobby_metadata_cache.clear()
	_lobby_joinable_cache_valid = false
	_lobby_joinable_cache = false


func _prepare_lobby_metadata_cache() -> void:
	if _lobby_metadata_cache_lobby_id == _lobby_id:
		return
	_reset_lobby_metadata_cache()
	_lobby_metadata_cache_lobby_id = _lobby_id


func _set_lobby_metadata_if_changed(key: String, value: String) -> void:
	if _steam == null or _lobby_id == 0 or not _steam_has_method("setLobbyData"):
		return
	_prepare_lobby_metadata_cache()
	if _lobby_metadata_cache.has(key) and str(_lobby_metadata_cache.get(key, "")) == value:
		return
	var result = _steam.setLobbyData(_lobby_id, key, value)
	if typeof(result) != TYPE_BOOL or bool(result):
		_lobby_metadata_cache[key] = value


func _set_lobby_joinable_if_changed(joinable: bool) -> void:
	if _steam == null or _lobby_id == 0 or not _steam_has_method("setLobbyJoinable"):
		return
	_prepare_lobby_metadata_cache()
	if _lobby_joinable_cache_valid and _lobby_joinable_cache == joinable:
		return
	var result = _steam.setLobbyJoinable(_lobby_id, joinable)
	if typeof(result) != TYPE_BOOL or bool(result):
		_lobby_joinable_cache = joinable
		_lobby_joinable_cache_valid = true


func _get_room_name_for_lobby() -> String:
	var parent = get_parent()
	if parent != null:
		var settings_manager = parent.get_node_or_null("BrotatoOnlineModSettingsManager")
		if settings_manager != null and settings_manager.has_method("get_room_name"):
			var configured_name = _sanitize_lobby_room_name(str(settings_manager.call("get_room_name")))
			if configured_name != "":
				return configured_name

	if _steam != null and _steam_has_method("getPersonaName"):
		var persona_name = _sanitize_lobby_room_name(str(_steam.getPersonaName()))
		if persona_name != "":
			return persona_name
	return DEFAULT_ROOM_NAME


func _sanitize_lobby_room_name(text: String) -> String:
	var normalized = text.replace("\r", " ").replace("\n", " ").strip_edges()
	if normalized.length() > ROOM_NAME_MAX_LENGTH:
		normalized = normalized.substr(0, ROOM_NAME_MAX_LENGTH)
	return normalized


func get_lan_discovery_info() -> Dictionary:
	if not _session_active or not _is_game_host() or _lan_transport == null or not _lan_transport.is_hosting():
		return {}
	var host_name = _self_steam_id
	if _steam != null and _steam_has_method("getPersonaName"):
		host_name = str(_steam.getPersonaName()).strip_edges()
	if host_name == "" or host_name.begins_with("lan:"):
		host_name = "Player"
	var host_mods_payload = get_host_mod_list_payload()
	var host_mods_too_large = host_mods_payload.length() > HOST_MODS_LOBBY_CHUNK_CHARS * HOST_MODS_LOBBY_MAX_PARTS
	if host_mods_too_large:
		host_mods_payload = ""
	return {
		"host_name": host_name,
		"room_name": _get_room_name_for_lobby(),
		"game_port": _lan_game_port,
		"member_count": get_session_member_count(),
		"member_limit": MAX_LOBBY_MEMBERS,
		"state": get_lobby_state(),
		"mod_version": NETWORK_PROTOCOL_VERSION,
		"game_version": Protocol.get_game_version(),
		# Optional host-mod details have an independent payload format.
		"host_mods_format": HOST_MODS_FORMAT_VERSION,
		"host_mods_payload": host_mods_payload,
		"host_mods_too_large": host_mods_too_large,
		"joinable": get_session_member_count() < MAX_LOBBY_MEMBERS and (_is_host_at_character_selection_for_lobby() or _is_in_official_coop_resume_scene())
	}


func _publish_session_metadata() -> void:
	if not _is_game_host() or _steam == null or _lobby_id == 0:
		return
	var count = get_session_member_count()
	var state = get_lobby_state()
	var joinable = count < MAX_LOBBY_MEMBERS and (state == "character_selection")
	_set_lobby_metadata_if_changed("session_id", _get_wire_session_id())
	_set_lobby_metadata_if_changed("room_name", _get_room_name_for_lobby())
	_set_lobby_metadata_if_changed("member_count", str(count))
	_set_lobby_metadata_if_changed("member_limit", str(MAX_LOBBY_MEMBERS))
	_set_lobby_metadata_if_changed("state", state)
	_set_lobby_metadata_if_changed("resume_assignment_pending", "1" if _is_in_official_coop_resume_scene() else "0")
	_set_lobby_metadata_if_changed("joinable", "1" if joinable else "0")
	_set_lobby_joinable_if_changed(joinable)


func _input(event: InputEvent) -> void:
	# The client must be able to leave a pending join/ownership assignment.
	if _joining_overlay_active:
		if _joining_overlay_can_cancel() and event.is_action_pressed("ui_cancel") and not event.is_echo():
			get_tree().set_input_as_handled()
			_cancel_joining_overlay()
			return
		# Block the underlying menu while the overlay is displayed.
		get_tree().set_input_as_handled()


func _process(_delta: float) -> void:
	var process_start_usec = OS.get_ticks_usec()
	var now_usec = process_start_usec

	# Steam callbacks remain responsive, but no longer scale with uncapped render FPS.
	var callback_poll_due = _last_steam_callback_poll_usec == 0 or now_usec - _last_steam_callback_poll_usec >= STEAM_CALLBACK_INTERVAL_USEC
	if callback_poll_due:
		_last_steam_callback_poll_usec = now_usec
		var t_callbacks = OS.get_ticks_usec()
		_run_steam_callbacks()
		_bo_net_diag_cost("steam_callbacks", t_callbacks)

	# Scene/UI/phase discovery is deliberately slow. These paths perform node searches,
	# construct state dictionaries, and do not need render-frame latency.
	var slow_poll_due = _last_menu_phase_selection_poll_usec == 0 or now_usec - _last_menu_phase_selection_poll_usec >= MENU_PHASE_SELECTION_POLL_INTERVAL_USEC
	if slow_poll_due:
		_last_menu_phase_selection_poll_usec = now_usec
		var t_boot = OS.get_ticks_usec()
		_poll_startup_main_menu_ready()
		_poll_host_disconnect_notice()
		_consume_startup_join_if_ready()
		_consume_pending_join_if_ready()
		_poll_join_request_timeout()
		_handle_shortcuts()
		_bo_net_diag_cost("startup_join_and_shortcuts", t_boot)

		# Button injection is routed by the current menu scene. Do not run every menu
		# poll and let each one search for UI that cannot exist on this screen.
		_cached_in_game_scene = _is_in_game_scene()
		_cached_in_normal_shop_scene = _is_in_shop_scene() and not _is_in_official_coop_resume_scene()
		if not _cached_in_game_scene and not _cached_in_normal_shop_scene:
			var t_ui = OS.get_ticks_usec()
			var current_menu_scene = get_tree().current_scene
			if _is_character_selection_scene():
				_poll_lobby_toggle_button()
				_poll_character_invite_button()
				_poll_main_menu_online_start_pending()
			elif _is_in_official_coop_resume_scene():
				_poll_continue_invite_button()
				_poll_official_continue_auto_lobby()
			elif _get_main_menu_root(current_menu_scene) != null:
				_poll_main_menu_online_button()
			_poll_joining_overlay()
			_bo_net_diag_cost("menu_button_poll", t_ui)
		else:
			_clear_non_game_ui_button_refs()
			_remove_joining_overlay()
		_update_online_session_runtime_flag()

	# Offline/single-player must be a no-op for the online sync layer.
	if not _has_active_online_session():
		_bo_net_diag_cost("steam_process_offline_total", process_start_usec)
		return

	if slow_poll_due:
		var t_retry = OS.get_ticks_usec()
		_poll_retry_wave_intercept()
		_poll_end_run_intercept()
		_bo_net_diag_cost("poll_retry_wave_intercept", t_retry)
		var t_start = OS.get_ticks_usec()
		_poll_host_difficulty_start_intercept()
		_poll_host_game_start_sync()
		_poll_host_game_start_recovery()
		_poll_client_game_start_commit()
		_poll_client_game_scene_ready()
		_poll_client_hello_retry()
		_bo_net_diag_cost("poll_game_start_sync", t_start)

	# Receive menu and battle traffic independently. Browser probes share the menu
	# cadence because they are only used outside active combat.
	var menu_receive_due = _last_p2p_menu_poll_usec == 0 or now_usec - _last_p2p_menu_poll_usec >= P2P_MENU_POLL_INTERVAL_USEC
	var battle_receive_due = _last_p2p_battle_poll_usec == 0 or now_usec - _last_p2p_battle_poll_usec >= P2P_BATTLE_POLL_INTERVAL_USEC
	if menu_receive_due or battle_receive_due:
		if menu_receive_due:
			_last_p2p_menu_poll_usec = now_usec
		if battle_receive_due:
			_last_p2p_battle_poll_usec = now_usec
		var t_p2p = OS.get_ticks_usec()
		_poll_p2p_packets(menu_receive_due, battle_receive_due)
		_bo_net_diag_cost("poll_p2p_packets", t_p2p, "menu=" + str(menu_receive_due) + " battle=" + str(battle_receive_due) + " pending_chunks=" + str(_pending_p2p_chunk_sends.size()))

	var t_chunks = OS.get_ticks_usec()
	_poll_pending_p2p_chunk_sends()
	_bo_net_diag_cost("poll_pending_chunks", t_chunks, "pending_chunks=" + str(_pending_p2p_chunk_sends.size()))

	var removal_guard = _get_player_removal_manager()
	if removal_guard != null and removal_guard.transitioning:
		return

	# Menu input/actions remain responsive without scanning their queues every frame.
	var menu_action_due = _last_menu_action_poll_usec == 0 or now_usec - _last_menu_action_poll_usec >= MENU_ACTION_POLL_INTERVAL_USEC
	if menu_action_due:
		_last_menu_action_poll_usec = now_usec
		var t_menu_send = OS.get_ticks_usec()
		_poll_and_send_local_client_menu_input()
		_poll_and_send_local_run_page_actions()
		_bo_net_diag_cost("poll_client_menu_send", t_menu_send)

	# Realtime battle state is latest-only/unreliable; one-shot battle events remain reliable.
	var t_battle_send = OS.get_ticks_usec()
	_poll_and_send_local_client_battle_input()
	_poll_and_send_host_battle_snapshot()
	_bo_net_diag_cost("poll_battle_send", t_battle_send)

	if slow_poll_due:
		var t_phase = OS.get_ticks_usec()
		_poll_and_send_host_phase_messages()
		_poll_and_broadcast_selection_state()
		_poll_online_flow_lifecycle()
		_publish_session_metadata()
		_bo_net_diag_cost("poll_phase_selection", t_phase)
	_bo_net_diag_cost("steam_process_total", process_start_usec, "in_game=" + str(_cached_in_game_scene) + " pending_chunks=" + str(_pending_p2p_chunk_sends.size()))

func create_lobby_and_invite(open_overlay_after_create: bool = false) -> void:
	create_session(open_overlay_after_create)


func create_session(open_steam_overlay: bool = false) -> void:
	if not _can_create_lobby_from_current_scene():
		_lobby_toggle_pending_create = false
		_update_lobby_toggle_button_state()
		_update_character_invite_button_state()
		_update_continue_invite_button_state()
		_update_character_lobby_status_label_state()
		_update_continue_lobby_status_label_state()
		return

	if _session_active:
		if open_steam_overlay and _is_game_host() and _lobby_id == 0:
			if _lobby_toggle_pending_create:
				_open_invite_overlay_after_create = true
			elif not _start_steam_room(true):
				_show_join_failure(_ui_text("join_failed_steam_unavailable"))
		_update_lobby_toggle_button_state()
		_update_character_invite_button_state()
		_update_continue_invite_button_state()
		_update_character_lobby_status_label_state()
		_update_continue_lobby_status_label_state()
		if open_steam_overlay and _lobby_id != 0:
			open_invite_overlay()
		return

	_reset_transient_online_state_for_new_session("create_session")
	_session_active = true
	_session_id = "session:" + str(OS.get_unix_time()) + ":" + str(OS.get_ticks_usec())
	_online_role = "host"
	_is_lobby_owner = false
	if _self_steam_id.begins_with("lan:"):
		_self_steam_id = ""
	_update_self_steam_id()
	if _self_steam_id == "" or _self_steam_id == "0":
		var identity = _get_identity_manager()
		_self_steam_id = identity.installation_peer_key() if identity != null else "lan:host"
	_game_host_steam_id = _self_steam_id
	_online_flow_started = true
	_online_flow_left_since_msec = 0
	_unlock_online_run_slots()

	var requested_lan_port = DEFAULT_LAN_PORT
	var settings_manager = _get_mod_settings_manager()
	if settings_manager != null and settings_manager.has_method("get_lan_host_port"):
		requested_lan_port = int(settings_manager.call("get_lan_host_port"))
	if requested_lan_port <= 0 or requested_lan_port > 65535 or requested_lan_port == LAN_DISCOVERY_PORT:
		requested_lan_port = DEFAULT_LAN_PORT
	var lan_ok = false
	if _lan_transport != null and _lan_transport.has_method("start_host"):
		lan_ok = int(_lan_transport.start_host(requested_lan_port)) == OK
	if lan_ok:
		_lan_game_port = requested_lan_port
		if _lan_discovery != null and _lan_discovery.has_method("start_host_responder"):
			_lan_discovery.start_host_responder()

	var steam_ok = _start_steam_room(open_steam_overlay)
	if not lan_ok and not steam_ok:
		_handle_host_session_creation_failed(-2)
		return

	_lobby_toggle_close_after_create = false
	_last_lobby_create_failed_result = 0
	_update_lobby_toggle_button_state()
	_update_character_invite_button_state()
	_update_continue_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()
	_update_online_session_runtime_flag()
	_sync_host_coop_slots_from_lobby()


func _start_steam_room(open_overlay: bool) -> bool:
	_open_invite_overlay_after_create = open_overlay
	_lobby_toggle_pending_create = true
	var lobby_type = _get_steam_const("LOBBY_TYPE_PUBLIC", LOBBY_TYPE_PUBLIC_FALLBACK) if _get_public_lobby_enabled() else _get_steam_const("LOBBY_TYPE_FRIENDS_ONLY", LOBBY_TYPE_FRIENDS_ONLY_FALLBACK)
	if _steam_transport != null and _steam_transport.is_available():
		if _steam_transport.start_host(lobby_type, MAX_LOBBY_MEMBERS) == OK:
			return true
	elif _ensure_steam_ready() and _steam_has_method("createLobby"):
		_steam.createLobby(lobby_type, MAX_LOBBY_MEMBERS)
		return true
	_lobby_toggle_pending_create = false
	_open_invite_overlay_after_create = false
	return false


func open_invite_overlay() -> void:
	if not _ensure_steam_ready() or _lobby_id == 0:
		_show_join_failure(_ui_text("join_failed_steam_unavailable"))
		return
	if _steam_has_method("isOverlayEnabled") and not _steam.isOverlayEnabled():
		_show_join_failure(_ui_text("overlay_unavailable"))
		return

	# Disabling Public closes the lobby immediately so stale public-browser rows
	# cannot still enter. Opening the explicit Steam invite dialog re-enables the
	# friends-only lobby for invited players without publishing it publicly again.
	if _is_game_host() and not _get_public_lobby_enabled():
		_prepare_friends_only_lobby_for_invite()

	if _steam_has_method("activateGameOverlayInviteDialog"):
		_steam.activateGameOverlayInviteDialog(_lobby_id)
	else:
		_show_join_failure(_ui_text("overlay_unavailable"))


func join_lobby(lobby_id) -> void:
	join_steam_lobby(lobby_id)


func join_steam_lobby(lobby_id) -> void:
	if lobby_id == null:
		_show_join_failure(_ui_text("join_failed_invalid"))
		return

	var target_lobby_id = _normalize_lobby_id(lobby_id)
	if target_lobby_id == 0:
		_show_join_failure(_ui_text("join_failed_invalid"))
		return

	# Only the first boot is gated. After the vanilla main menu has appeared once,
	# Steam Join continues to work from character selection, shop, battle, or any
	# other screen exactly as before.
	if not _startup_main_menu_ready:
		_startup_pending_join_lobby_id = target_lobby_id
		return

	if _client_join_request_started_msec == 0:
		_client_join_request_started_msec = OS.get_ticks_msec()

	if not _ensure_steam_ready():
		_pending_join_lobby_id = target_lobby_id
		return

	if _lobby_id != 0 and str(_lobby_id) == str(target_lobby_id):
		# Re-clicking Steam Join while the client is already in the lobby used to be a no-op.
		# If the first handshake was lost or suppressed by stale reliable packets, this left
		# the client stuck until the host restarted. Treat it as a handshake refresh.
		if not _is_game_host():
			_start_client_hello_retry()
			_send_client_hello_to_host()
		return

	if _session_active:
		leave_lobby()

	_reset_transient_online_state_for_new_session("join_lobby")
	if _awaiting_steam_versions != 0 and _awaiting_steam_versions != target_lobby_id:
		_leave_pending_version_check()
	_client_join_requested_lobby_id = target_lobby_id

	if _steam_transport != null:
		if int(_steam_transport.join_lobby(target_lobby_id)) != OK:
			_clear_pending_join_request()
			_show_join_failure(_ui_text("join_failed_steam_unavailable"))
		return

	if not _steam_has_method("joinLobby"):
		_clear_pending_join_request()
		_show_join_failure(_ui_text("join_failed_steam_unavailable"))
		return

	var join_result = _steam.joinLobby(target_lobby_id)
	if typeof(join_result) == TYPE_BOOL and not bool(join_result):
		_clear_pending_join_request()
		_show_join_failure(_ui_text("join_failed_steam_unavailable"))


func _handle_client_host_disconnect(reason: String) -> void:
	# This path is only for an unexpected loss of the authoritative Host. A normal
	# leave_lobby() is intentionally unchanged because it is also used while joining
	# another room and while leaving menu staging.
	if _client_host_disconnect_teardown_active or not _session_active or _is_game_host():
		return

	_client_host_disconnect_teardown_active = true
	var was_in_live_run = _is_in_active_online_run_scene() or _is_in_end_run_scene()

	# BattleReplicaManager._clear_all() frees Host-owned entities. During battle,
	# Player/third-party mod timers may still hold references to those entities and
	# can run again in the same frame. Stop the live scene first so no callback can
	# observe partially torn-down replica state.
	if was_in_live_run:
		_freeze_current_run_for_host_disconnect()

	leave_lobby()

	# Menu staging can safely remain on its current screen after the Host disappears.
	# A battle/shop/results scene cannot continue without authority, so leave it on
	# the next idle turn after the network/session teardown has completed.
	if was_in_live_run:
		call_deferred("_finish_client_host_disconnect_exit_to_title", reason)


func _freeze_current_run_for_host_disconnect() -> void:
	var tree = get_tree()
	if tree == null:
		return
	tree.paused = false
	var scene = tree.current_scene
	if not _is_live_node(scene):
		return

	# Stop every Timer/process callback under the live run before replica cleanup.
	# This includes Player/OneSecondTimer (the timer involved in the observed
	# freed-pet crash) and any third-party mod callbacks attached to the battle/shop
	# scene. Persistent ModLoader singletons are not children of current_scene, so
	# networking teardown itself remains operational.
	_freeze_scene_branch_for_host_disconnect(scene)


func _freeze_scene_branch_for_host_disconnect(node: Node) -> void:
	if not _is_live_node(node):
		return
	if node is Timer:
		node.stop()
		node.paused = true
	node.set_process(false)
	node.set_physics_process(false)
	node.set_process_input(false)
	node.set_process_unhandled_input(false)
	for child in node.get_children():
		if child is Node:
			_freeze_scene_branch_for_host_disconnect(child)


func _finish_client_host_disconnect_exit_to_title(reason: String) -> void:
	var tree = get_tree()
	if tree == null:
		return
	tree.paused = false
	_host_disconnect_notice_pending = true
	var current = tree.current_scene
	if _is_live_node(current) and str(current.filename) == str(MenuData.title_screen_scene):
		_poll_host_disconnect_notice()
		return
	print("[BrotatoOnline] Host disconnected during active run; returning Client to title. reason=" + str(reason))
	var _error = tree.change_scene(MenuData.title_screen_scene)


func _poll_host_disconnect_notice() -> void:
	if not _host_disconnect_notice_pending:
		return
	var tree = get_tree()
	if tree == null or tree.root == null:
		return
	var current = tree.current_scene
	if not _is_live_node(current):
		return
	if str(current.filename) != str(MenuData.title_screen_scene):
		return

	_host_disconnect_notice_pending = false
	var existing = current.get_node_or_null("BrotatoOnlineHostDisconnectDialog")
	if existing != null and is_instance_valid(existing):
		if existing is AcceptDialog:
			existing.window_title = _ui_text("host_disconnected_title")
			existing.dialog_text = _ui_text("host_disconnected_message")
			existing.popup_centered(Vector2(520, 220))
		return

	var dialog = AcceptDialog.new()
	dialog.name = "BrotatoOnlineHostDisconnectDialog"
	dialog.pause_mode = Node.PAUSE_MODE_PROCESS
	dialog.window_title = _ui_text("host_disconnected_title")
	dialog.dialog_text = _ui_text("host_disconnected_message")
	dialog.rect_min_size = Vector2(520, 220)
	current.add_child(dialog)
	dialog.connect("popup_hide", dialog, "queue_free")
	dialog.popup_centered(Vector2(520, 220))


func leave_lobby() -> void:
	_leave_pending_version_check()
	var identity = _get_identity_manager()
	if identity != null:
		identity.reset_online_session_state()
	_lan_identity_challenges.clear()
	var leaving_lobby_id = _lobby_id
	_bump_online_session_generation("leave_lobby")
	_restore_client_retry_wave_setting_override()
	_close_tracked_p2p_sessions()
	_lobby_toggle_pending_create = false
	_lobby_toggle_close_after_create = false
	_last_lobby_create_failed_result = 0
	_open_invite_overlay_after_create = false
	if _steam != null and leaving_lobby_id != 0:
		_set_lobby_joinable_if_changed(false)
		_set_lobby_metadata_if_changed("state", "closed")
		_set_lobby_metadata_if_changed("connect", "")
		if _steam_has_method("leaveLobby"):
			_steam.leaveLobby(leaving_lobby_id)
	_session_active = false
	if _lan_transport != null and _lan_transport.has_method("stop"):
		_lan_transport.stop()
	if _lan_discovery != null:
		if _lan_discovery.has_method("stop_host_responder"):
			_lan_discovery.stop_host_responder()
		if _lan_discovery.has_method("stop_search"):
			_lan_discovery.stop_search()

	_lobby_id = 0
	_reset_lobby_metadata_cache()
	_session_id = ""
	_pending_lan_join = false
	_connection_by_peer_key.clear()
	_peer_key_by_connection.clear()
	_connections.clear()
	_session_remote_peer_keys.clear()
	_rejected_peer_keys.clear()
	_is_lobby_owner = false
	_online_role = "none"
	_game_host_steam_id = ""
	_update_online_session_runtime_flag()
	_unlock_online_run_slots()
	_online_flow_started = false
	_online_flow_left_since_msec = 0
	_members.clear()
	_startup_pending_join_lobby_id = 0
	_pending_join_lobby_id = 0
	_client_join_requested_lobby_id = 0
	_client_join_request_started_msec = 0
	_clear_join_presence()
	_accepted_p2p_sessions.clear()
	_pending_received_menu_focus_by_sender.clear()
	_pending_received_menu_focus_order.clear()
	_host_known_remote_ids.clear()
	_stop_client_hello_retry("leave_lobby")
	_client_resume_assignment_pending = false
	_last_broadcast_selection_key = ""
	_sent_character_setup_key_by_steam_id.clear()
	_sent_weapon_setup_key_by_steam_id.clear()
	_sent_scene_transition_key_by_steam_id.clear()
	_full_item_list_scene_sync_required_by_steam_id.clear()
	_pending_p2p_chunk_sends.clear()
	_incoming_p2p_chunks.clear()
	_seen_client_hello_by_steam_id.clear()
	_player_list_enabled_by_peer_key.clear()
	_client_seen_host_setup_key_by_sender.clear()
	_client_seen_host_setup_msec_by_sender.clear()
	_last_selection_request_reply_msec_by_steam_id.clear()
	_last_selection_request_setup_msec_by_steam_id.clear()
	_browser_ping_last_reply_msec_by_steam_id.clear()
	_last_battle_snapshot_send_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()
	_client_battle_snapshot_rx_count = 0
	_last_client_battle_snapshot_rx_log_msec = 0
	_last_client_battle_snapshot_rx_tick = -1
	_official_continue_auto_lobby_armed = false
	_official_continue_auto_lobby_first_seen_msec = 0
	_official_continue_auto_lobby_done_for_scene_id = 0

	var slot_manager = _get_slot_manager()
	if slot_manager != null:
		if slot_manager.has_method("online_reset_to_offline"):
			slot_manager.online_reset_to_offline("leave_lobby")
		elif slot_manager.has_method("online_clear_remote_players"):
			slot_manager.online_clear_remote_players()

	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null:
		if menu_sync.has_method("reset_online_session_state"):
			menu_sync.reset_online_session_state("leave_lobby")
		elif menu_sync.has_method("restore_progress_mirror"):
			menu_sync.restore_progress_mirror()

	var input_manager = _get_online_input_manager()
	if input_manager != null and input_manager.has_method("clear_remote_inputs"):
		input_manager.clear_remote_inputs()

	var battle_replica = _get_battle_replica_manager()
	if battle_replica != null and battle_replica.has_method("_clear_all"):
		battle_replica._clear_all("leave_lobby")

	_reset_game_start_sync_state()
	_clear_retry_wave_sync_state("game_start_reset")
	_drain_stale_p2p_packets()
	_update_lobby_toggle_button_state()
	_update_character_invite_button_state()
	_update_continue_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()
	_update_online_session_runtime_flag()

func is_host() -> bool:
	return _is_game_host()


func is_game_host() -> bool:
	return _is_game_host()


func is_lobby_host() -> bool:
	return _is_game_host()


func is_online_session_active() -> bool:
	return _has_active_online_session()


func has_active_online_session() -> bool:
	return _has_active_online_session()


func get_lobby_id() -> int:
	return int(_lobby_id)


func get_session_id() -> String:
	return _get_wire_session_id()


func get_heartbeat_peer_keys() -> Array:
	if not _session_active:
		return []
	if _is_game_host():
		# Keep disconnected in-run slots monitored until they reconnect or we leave.
		return _get_remote_ids_for_host_sync()
	var host_id = _get_game_host_steam_id()
	return [host_id] if host_id != "" and host_id != "0" else []


func get_peer_display_name(peer_key: String) -> String:
	if _steam == null:
		return ""
	if peer_key == _self_steam_id and _steam_has_method("getPersonaName"):
		return str(_steam.getPersonaName())
	if peer_key.is_valid_integer() and int(peer_key) > 0 and _steam_has_method("getFriendPersonaName"):
		return str(_steam.getFriendPersonaName(int(peer_key)))
	return ""


func _get_wire_session_id() -> String:
	# A Steam-backed session keeps the legacy lobby-id envelope so 4.0.0 peers
	# accept its packets. Pure LAN sessions fall back to their generated id.
	if _lobby_id != 0:
		return str(_lobby_id)
	return _session_id


func get_online_role() -> String:
	return _online_role


func is_public_lobby_enabled() -> bool:
	return _get_public_lobby_enabled()


func set_public_lobby_enabled(enabled: bool) -> void:
	var tree = get_tree()
	if tree != null and tree.root != null:
		tree.root.set_meta(META_PUBLIC_LOBBY_ENABLED, enabled)

	if _steam == null or _lobby_id == 0 or not _is_game_host():
		return

	# Close first. This invalidates stale public-browser rows before changing the
	# advertised type/metadata. A private lobby is reopened only through the
	# explicit Invite Friend action below.
	_set_lobby_joinable_if_changed(false)

	var lobby_type = _get_steam_const("LOBBY_TYPE_PUBLIC", LOBBY_TYPE_PUBLIC_FALLBACK) if enabled else _get_steam_const("LOBBY_TYPE_FRIENDS_ONLY", LOBBY_TYPE_FRIENDS_ONLY_FALLBACK)
	if _steam_has_method("setLobbyType"):
		_steam.setLobbyType(_lobby_id, lobby_type)
	_set_lobby_metadata_if_changed("visibility", "public" if enabled else "friends")

	if enabled:
		var joinable = get_session_member_count() < MAX_LOBBY_MEMBERS and (_is_host_at_character_selection_for_lobby() or _is_in_official_coop_resume_scene())
		_set_lobby_joinable_if_changed(joinable)


func _prepare_friends_only_lobby_for_invite() -> void:
	if _steam == null or _lobby_id == 0 or not _is_game_host():
		return
	if _steam_has_method("setLobbyType"):
		_steam.setLobbyType(_lobby_id, _get_steam_const("LOBBY_TYPE_FRIENDS_ONLY", LOBBY_TYPE_FRIENDS_ONLY_FALLBACK))
	_set_lobby_metadata_if_changed("visibility", "friends")
	var joinable = get_session_member_count() < MAX_LOBBY_MEMBERS and (_is_host_at_character_selection_for_lobby() or _is_in_official_coop_resume_scene())
	_set_lobby_joinable_if_changed(joinable)


func _get_public_lobby_enabled() -> bool:
	var tree = get_tree()
	if tree == null or tree.root == null or not tree.root.has_meta(META_PUBLIC_LOBBY_ENABLED):
		return false
	return bool(tree.root.get_meta(META_PUBLIC_LOBBY_ENABLED))


func get_self_steam_id() -> String:
	return _self_steam_id


func get_game_host_steam_id() -> String:
	return _get_game_host_steam_id()


func is_player_list_enabled_for_peer(peer_key: String) -> bool:
	if peer_key == "" or peer_key == "0":
		return false
	if peer_key == _self_steam_id:
		return true
	return bool(_player_list_enabled_by_peer_key.get(peer_key, false))


func is_game_host_player_list_enabled() -> bool:
	if _is_game_host():
		return true
	return is_player_list_enabled_for_peer(_get_game_host_steam_id())


func is_peer_steam_connection(peer_key: String) -> bool:
	if peer_key == "" or peer_key == "0":
		return false
	if peer_key == _self_steam_id:
		return _lobby_id != 0 and not peer_key.begins_with("lan:")
	var connection = _connection_by_peer_key.get(peer_key, {})
	return typeof(connection) == TYPE_DICTIONARY and connection.get("transport", null) == _steam_transport


func are_online_run_slots_locked() -> bool:
	return _online_run_slots_locked


func _get_version_adapter():
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineVersionAdapter")


func _steam_has_method(method_name: String) -> bool:
	if _steam == null:
		return false
	var adapter = _get_version_adapter()
	if adapter != null and adapter.has_method("has_method_cached"):
		return bool(adapter.has_method_cached(_steam, method_name))
	return _steam.has_method(method_name)


func _steam_has_signal(signal_name: String) -> bool:
	if _steam == null:
		return false
	var adapter = _get_version_adapter()
	if adapter != null and adapter.has_method("has_signal_cached"):
		return bool(adapter.has_signal_cached(_steam, signal_name))
	return _steam.has_signal(signal_name)


func _setup_steam() -> void:
	_steam_ready = false
	_steam = null
	if not Engine.has_singleton("Steam"):
		return

	var steam = Engine.get_singleton("Steam")
	if steam == null:
		return
	if steam.has_method("isSteamRunning"):
		var steam_running = steam.isSteamRunning()
		if typeof(steam_running) == TYPE_BOOL and not bool(steam_running):
			return

	_steam = steam
	if not _try_init_steam():
		_steam = null
		return
	_update_self_steam_id()
	_steam_ready = _self_steam_id != "" and _self_steam_id != "0"
	if not _steam_ready:
		_steam = null


func _try_init_steam() -> bool:
	if _steam == null:
		return false

	# Do not call Steam.loggedOn() here. Some Brotato/GodotSteam builds expose the
	# method name but fail at runtime with "User class not found when calling loggedOn".
	# steamInitEx/steamInit plus getSteamID() is enough for this mod stage.
	var init_result = null
	if _steam_has_method("steamInitEx"):
		init_result = _steam.steamInitEx(BROTATO_APP_ID, true)
	elif _steam_has_method("steamInit"):
		init_result = _steam.steamInit()
	else:
		return false

	if typeof(init_result) == TYPE_BOOL and not bool(init_result):
		return false
	if typeof(init_result) == TYPE_DICTIONARY:
		if init_result.has("status") and int(init_result["status"]) != 0:
			return false
		if init_result.has("success") and not bool(init_result["success"]):
			return false

	if _steam_has_method("initRelayNetworkAccess"):
		_steam.initRelayNetworkAccess()
	return true


func _connect_steam_signals() -> void:
	if _steam == null:
		return

	_connect_signal_if_exists("lobby_created", "_on_lobby_created")
	_connect_signal_if_exists("lobby_joined", "_on_lobby_joined")
	_connect_signal_if_exists("lobby_chat_update", "_on_lobby_chat_update")
	_connect_signal_if_exists("lobby_data_update", "_on_lobby_data_update")

	# GodotSteam 版本之间信号名可能不同，所以尽量兼容。
	_connect_signal_if_exists("join_requested", "_on_lobby_join_requested")
	_connect_signal_if_exists("game_lobby_join_requested", "_on_lobby_join_requested")
	_connect_signal_if_exists("rich_presence_join_requested", "_on_rich_presence_join_requested")
	_connect_signal_if_exists("game_rich_presence_join_requested", "_on_rich_presence_join_requested")
	_connect_signal_if_exists("join_game_requested", "_on_join_game_requested")
	_connect_signal_if_exists("game_join_requested", "_on_join_game_requested")
	_connect_signal_if_exists("network_messages_session_request", "_on_network_messages_session_request")
	_connect_signal_if_exists("networking_messages_session_request", "_on_network_messages_session_request")
	_connect_signal_if_exists("network_messages_session_failed", "_on_network_messages_session_failed")
	_connect_signal_if_exists("networking_messages_session_failed", "_on_network_messages_session_failed")


func _connect_signal_if_exists(signal_name: String, method_name: String) -> void:
	if not _steam_has_signal(signal_name):
		return

	if _steam.is_connected(signal_name, self, method_name):
		return

	var err = _steam.connect(signal_name, self, method_name)


func _handle_host_session_creation_failed(result: int) -> void:
	leave_lobby()
	_last_lobby_create_failed_result = result
	if _is_host_in_official_coop_continue_resume_scene():
		# Keep failure recovery explicit; polling must not immediately reopen a
		# failed room while the host chooses retry or vanilla local continuation.
		_official_continue_auto_lobby_done_for_scene_id = get_tree().current_scene.get_instance_id()
		var identity = _get_identity_manager()
		if identity != null:
			identity.show_resume_session_failure()
	_update_lobby_toggle_button_state()
	_update_character_invite_button_state()
	_update_continue_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()
	_update_online_session_runtime_flag()


func _on_lobby_created(connect_result = 0, lobby_id = 0) -> void:
	if not _lobby_toggle_pending_create:
		# A host may choose local continuation or leave while Steam is creating
		# the room. Dispose of its late result without reactivating that session.
		if int(connect_result) == 1 and lobby_id != 0 and str(lobby_id) != str(_lobby_id) and _steam_has_method("leaveLobby"):
			_steam.leaveLobby(lobby_id)
		return
	_lobby_toggle_pending_create = false
	if int(connect_result) != 1:
		if _lan_transport == null or not _lan_transport.is_hosting():
			_handle_host_session_creation_failed(int(connect_result))
			return
		_lobby_toggle_close_after_create = false
		_open_invite_overlay_after_create = false
		_last_lobby_create_failed_result = int(connect_result)
		_update_lobby_toggle_button_state()
		_update_character_invite_button_state()
		_update_continue_invite_button_state()
		_update_character_lobby_status_label_state()
		_update_continue_lobby_status_label_state()
		if _last_lobby_create_failed_result == 15: # k_EResultAccessDenied
			call_deferred("_show_join_failure_deferred", _ui_text("create_failed_access_denied"), "create_failed_title")
		return

	var was_active_host = _session_active and _online_role == "host"
	if not was_active_host:
		_reset_transient_online_state_for_new_session("lobby_created")
	_last_lobby_create_failed_result = 0
	_lobby_id = lobby_id
	_client_join_requested_lobby_id = 0
	_is_lobby_owner = true
	_online_role = "host"
	_session_active = true
	if _session_id == "":
		_session_id = "steam:" + str(lobby_id)
	_broadcast_transport_session_id()
	_game_host_steam_id = _self_steam_id
	_unlock_online_run_slots()
	_online_flow_started = true
	_online_flow_left_since_msec = 0
	_pending_join_lobby_id = 0
	_seen_client_hello_by_steam_id.clear()
	_player_list_enabled_by_peer_key.clear()
	_client_seen_host_setup_key_by_sender.clear()
	_client_seen_host_setup_msec_by_sender.clear()
	_last_selection_request_reply_msec_by_steam_id.clear()
	_last_selection_request_setup_msec_by_steam_id.clear()
	_reset_game_start_sync_state()
	_clear_retry_wave_sync_state("game_start_reset")
	_sent_character_setup_key_by_steam_id.clear()
	_sent_weapon_setup_key_by_steam_id.clear()
	_sent_scene_transition_key_by_steam_id.clear()
	_update_self_steam_id()
	_setup_lobby_data()
	_setup_join_presence()
	_refresh_lobby_members(true)

	var should_open_invite_overlay = _open_invite_overlay_after_create
	_open_invite_overlay_after_create = false

	if _lobby_toggle_close_after_create:
		_lobby_toggle_close_after_create = false
		leave_lobby()
		return

	_update_lobby_toggle_button_state()
	_update_character_invite_button_state()
	_update_continue_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()
	_update_online_session_runtime_flag()
	if should_open_invite_overlay:
		call_deferred("open_invite_overlay")


func _is_lobby_protocol_compatible(lobby_id) -> bool:
	return _steam != null and Protocol.is_compatible(_steam.getLobbyData(lobby_id, "mod_version"), _steam.getLobbyData(lobby_id, "game_version"))


func _on_lobby_joined(lobby_id = 0, permissions = 0, locked = false, response = 0) -> void:
	# Steam also emits LobbyEnter for the owner. LobbyCreated owns host setup.
	if _session_active and _online_role == "host" and _client_join_requested_lobby_id == 0:
		if _lobby_toggle_pending_create or (_lobby_id != 0 and str(lobby_id) == str(_lobby_id)):
			return
	var response_code = int(response)
	var join_succeeded = response_code == LOBBY_JOIN_SUCCESS_RESPONSE
	# Compatibility with older GodotSteam builds that emitted only three signal
	# arguments and therefore leave the optional response parameter at zero.
	if response_code == 0 and int(lobby_id) != 0 and _steam != null and _steam_has_method("getLobbyOwner"):
		join_succeeded = int(_steam.getLobbyOwner(lobby_id)) != 0
	if not join_succeeded or int(lobby_id) == 0:
		_clear_pending_join_request()
		_show_join_failure(_get_lobby_join_failure_text(response_code))
		return
	# For an explicit join Steam can deliver LobbyEnter before the metadata cache.
	if _client_join_requested_lobby_id == lobby_id and _steam_has_method("requestLobbyData") and (str(_steam.getLobbyData(lobby_id, "mod_version")) == "" or str(_steam.getLobbyData(lobby_id, "game_version")) == ""):
		if _awaiting_steam_versions != lobby_id:
			_awaiting_steam_versions = lobby_id
			_steam.requestLobbyData(lobby_id)
		return
	_awaiting_steam_versions = 0
	if not _is_lobby_protocol_compatible(lobby_id):
		# Read metadata before leaving; Steam may discard it after leaveLobby.
		var version_message = {"mod_version": _steam.getLobbyData(lobby_id, "mod_version") if _steam != null else "", "game_version": _steam.getLobbyData(lobby_id, "game_version") if _steam != null else ""}
		var failure_text = get_protocol_mismatch_text(version_message)
		if _steam != null:
			_steam.leaveLobby(lobby_id)
		_clear_pending_join_request()
		_show_join_failure(failure_text)
		return

	var joined_from_client_request = _client_join_requested_lobby_id != 0 and str(_client_join_requested_lobby_id) == str(lobby_id)
	_client_join_request_started_msec = 0
	_reset_transient_online_state_for_new_session("lobby_joined")
	_lobby_id = lobby_id
	_session_active = true
	_session_id = "steam:" + str(lobby_id)
	if _steam != null and _steam_has_method("getLobbyData"):
		var advertised_session_id = str(_steam.getLobbyData(lobby_id, "session_id"))
		if advertised_session_id != "":
			_session_id = advertised_session_id
	_pending_join_lobby_id = 0
	_online_flow_left_since_msec = 0
	_update_self_steam_id()
	_update_lobby_owner_state()
	var lobby_host_id = _read_lobby_game_host_steam_id()
	var owner_id = _get_lobby_owner_id()
	if joined_from_client_request:
		# A Steam lobby can migrate ownership to the client after the real host closes it.
		# Joining such a stale lobby must not promote this client to game host, otherwise
		# both peers wait for authority and the difficulty page becomes unusable.
		if lobby_host_id != "" and lobby_host_id != _self_steam_id:
			_game_host_steam_id = lobby_host_id
			_online_role = "client"
		elif owner_id != "" and owner_id != _self_steam_id:
			_game_host_steam_id = owner_id
			_online_role = "client"
		else:
			leave_lobby()
			_show_join_failure(_ui_text("join_failed_stale"))
			return
	else:
		_game_host_steam_id = lobby_host_id
		if _game_host_steam_id == "":
			_game_host_steam_id = owner_id
		if _game_host_steam_id == _self_steam_id or (_game_host_steam_id == "" and _is_lobby_owner):
			_online_role = "host"
			_game_host_steam_id = _self_steam_id
		else:
			_online_role = "client"
	_client_join_requested_lobby_id = 0
	_unlock_online_run_slots()
	_reset_game_start_sync_state()
	_clear_retry_wave_sync_state("game_start_reset")
	if _is_game_host():
		_setup_lobby_data()
		_setup_join_presence()
		_stop_client_hello_retry("joined_as_host")
	else:
		_setup_client_presence()
		_start_client_hello_retry()
	_refresh_lobby_members(true)
	_update_lobby_toggle_button_state()
	_update_character_invite_button_state()
	_update_continue_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()
	_update_online_session_runtime_flag()
	if not _is_game_host():
		var host_connection_id = _get_game_host_steam_id()
		if host_connection_id != "" and _steam_transport != null:
			_connection_by_peer_key[host_connection_id] = {"transport": _steam_transport, "peer": host_connection_id, "peer_key": host_connection_id}
			_peer_key_by_connection[_connection_lookup_key(_steam_transport, host_connection_id)] = host_connection_id
		_send_client_hello_to_host()


func _leave_pending_version_check() -> void:
	var pending = _awaiting_steam_versions
	_awaiting_steam_versions = 0
	if pending != 0 and _steam_has_method("leaveLobby"):
		_steam.leaveLobby(pending)


func _clear_pending_join_request() -> void:
	_leave_pending_version_check()
	_startup_pending_join_lobby_id = 0
	_pending_join_lobby_id = 0
	_client_join_requested_lobby_id = 0
	_client_join_request_started_msec = 0
	_remove_joining_overlay()
	_update_online_session_runtime_flag()


func _poll_join_request_timeout() -> void:
	if not _pending_lan_join and _pending_join_lobby_id == 0 and _client_join_requested_lobby_id == 0:
		_client_join_request_started_msec = 0
		return
	if _client_join_request_started_msec == 0:
		_client_join_request_started_msec = OS.get_ticks_msec()
		return
	if OS.get_ticks_msec() - _client_join_request_started_msec < LOBBY_JOIN_TIMEOUT_MSEC:
		return
	if _pending_lan_join:
		_fail_lan_handshake(_lan_transport, "join_failed_timeout")
		return
	_clear_pending_join_request()
	_show_join_failure(_ui_text("join_failed_timeout"))


func _get_lobby_join_failure_text(response_code: int) -> String:
	match response_code:
		2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 15:
			return _ui_text("join_response_" + str(response_code))
		_:
			return _ui_text("join_response_unknown") % response_code


func _show_join_failure(message: String) -> void:
	_remove_joining_overlay()
	call_deferred("_show_join_failure_deferred", message)


func _show_join_failure_deferred(message: String, title_key: String = "join_failed_title") -> void:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return
	var parent = tree.current_scene
	if parent == null:
		parent = tree.root

	if _join_failure_dialog != null and is_instance_valid(_join_failure_dialog):
		_join_failure_dialog.dialog_text = message
		_join_failure_dialog.window_title = _ui_text(title_key)
		_join_failure_dialog.popup_centered(Vector2(520, 220))
		return

	var dialog = AcceptDialog.new()
	dialog.name = "BrotatoOnlineJoinFailureDialog"
	dialog.pause_mode = Node.PAUSE_MODE_PROCESS
	dialog.window_title = _ui_text(title_key)
	dialog.dialog_text = message
	dialog.rect_min_size = Vector2(520, 220)
	parent.add_child(dialog)
	_join_failure_dialog = dialog
	_join_failure_dialog_parent = parent
	dialog.connect("popup_hide", self, "_on_join_failure_dialog_hidden")
	dialog.popup_centered(Vector2(520, 220))


func _on_join_failure_dialog_hidden() -> void:
	if _join_failure_dialog != null and is_instance_valid(_join_failure_dialog):
		_join_failure_dialog.queue_free()
	_join_failure_dialog = null
	_join_failure_dialog_parent = null


func _on_lobby_chat_update(lobby_id = 0, changed_id = 0, making_change_id = 0, chat_state = 0) -> void:
	if _lobby_id == 0 or str(lobby_id) != str(_lobby_id):
		return

	_refresh_lobby_members()


func _on_lobby_data_update(success = false, lobby_id = 0, member_id = 0) -> void:
	if lobby_id != 0 and lobby_id == _awaiting_steam_versions and lobby_id == _client_join_requested_lobby_id:
		if success:
			_on_lobby_joined(lobby_id, 0, false, LOBBY_JOIN_SUCCESS_RESPONSE)
		return
	if _lobby_id == 0 or str(lobby_id) != str(_lobby_id):
		return

	_refresh_lobby_members()


func _on_lobby_join_requested(lobby_id = 0, friend_id = 0) -> void:
	join_lobby(lobby_id)


func _on_rich_presence_join_requested(friend_id = 0, connect_string = "") -> void:
	var parsed_lobby_id = _parse_lobby_id_from_connect_string(str(connect_string))
	if parsed_lobby_id == 0:
		return

	join_lobby(parsed_lobby_id)


func _on_join_game_requested(arg0 = null, arg1 = null) -> void:
	# GodotSteam builds disagree on join_game_requested signature. Some emit one
	# argument, others emit two. Accept both to avoid a dead Steam Join path.
	var parsed_lobby_id = 0

	if typeof(arg0) == TYPE_ARRAY:
		parsed_lobby_id = _parse_lobby_id_from_args(arg0)
	elif arg0 != null:
		parsed_lobby_id = _parse_lobby_id_from_connect_string(str(arg0))

	if parsed_lobby_id == 0 and arg1 != null:
		if typeof(arg1) == TYPE_ARRAY:
			parsed_lobby_id = _parse_lobby_id_from_args(arg1)
		else:
			parsed_lobby_id = _parse_lobby_id_from_connect_string(str(arg1))

	if parsed_lobby_id == 0:
		var combined_args = []
		if arg0 != null:
			combined_args.append(arg0)
		if arg1 != null:
			combined_args.append(arg1)
		parsed_lobby_id = _parse_lobby_id_from_args(combined_args)

	if parsed_lobby_id == 0:
		return

	join_lobby(parsed_lobby_id)


func _setup_lobby_data() -> void:
	if _steam == null or _lobby_id == 0:
		return

	var public_lobby = _get_public_lobby_enabled()
	var lobby_type = _get_steam_const("LOBBY_TYPE_PUBLIC", LOBBY_TYPE_PUBLIC_FALLBACK) if public_lobby else _get_steam_const("LOBBY_TYPE_FRIENDS_ONLY", LOBBY_TYPE_FRIENDS_ONLY_FALLBACK)
	if _steam_has_method("setLobbyType"):
		_steam.setLobbyType(_lobby_id, lobby_type)
	_set_lobby_joinable_if_changed(get_session_member_count() < MAX_LOBBY_MEMBERS)

	if _steam_has_method("setLobbyData"):
		var host_name = _self_steam_id
		if _steam_has_method("getPersonaName"):
			host_name = str(_steam.getPersonaName()).strip_edges()
		if host_name.length() > 64:
			host_name = host_name.substr(0, 64)
		_set_lobby_metadata_if_changed("mod", "six666-BrotatoOnline")
		_set_lobby_metadata_if_changed("mod_version", NETWORK_PROTOCOL_VERSION)
		_set_lobby_metadata_if_changed("game_version", Protocol.get_game_version())
		_set_lobby_metadata_if_changed("state", "character_selection")
		_set_lobby_metadata_if_changed("host", _self_steam_id)
		_set_lobby_metadata_if_changed("host_name", host_name)
		_set_lobby_metadata_if_changed("room_name", _get_room_name_for_lobby())
		_set_lobby_metadata_if_changed("session_id", _get_wire_session_id())
		_set_lobby_metadata_if_changed("member_count", str(get_session_member_count()))
		_set_lobby_metadata_if_changed("member_limit", str(MAX_LOBBY_MEMBERS))
		_set_lobby_metadata_if_changed("visibility", "public" if public_lobby else "friends")
		_set_lobby_metadata_if_changed("connect", _make_lobby_connect_string(_lobby_id))
		_publish_host_mod_lobby_data()
		_publish_public_blocklist_lobby_data()


func _setup_join_presence() -> void:
	if _steam == null or _lobby_id == 0:
		return

	var connect_string = _make_lobby_connect_string(_lobby_id)
	_set_rich_presence("status", "BrotatoOnline Lobby")
	_set_rich_presence("connect", connect_string)


func _setup_client_presence() -> void:
	if _steam == null or _lobby_id == 0:
		return

	_set_rich_presence("status", "BrotatoOnline Client")
	_set_rich_presence("connect", _make_lobby_connect_string(_lobby_id))


func _clear_join_presence() -> void:
	_set_rich_presence("connect", "")
	_set_rich_presence("status", "")


func _set_rich_presence(key: String, value: String) -> void:
	if _steam == null:
		return

	if _steam_has_method("setRichPresence"):
		var ok = _steam.setRichPresence(key, value)
	else:
		pass


func _clear_stale_join_presence_at_boot() -> void:
	if _join_presence_cleared_at_boot:
		return
	if _steam == null:
		return
	_join_presence_cleared_at_boot = true
	if _lobby_id != 0:
		return
	# Steam Rich Presence can survive a previous crash/forced quit long enough for
	# friends to still see a Join button. Never publish a connect string unless a
	# real BrotatoOnline lobby exists.
	_clear_join_presence()


func _refresh_lobby_members(force_slot_sync: bool = false) -> void:
	var previous_member_ids = []
	for previous_member in _members:
		var previous_id = str(previous_member.get("steam_id", ""))
		if previous_id != "":
			previous_member_ids.append(previous_id)
	previous_member_ids.sort()

	_members.clear()
	if _steam == null or _lobby_id == 0:
		return

	_update_lobby_owner_state()

	if not _steam_has_method("getNumLobbyMembers") or not _steam_has_method("getLobbyMemberByIndex"):
		return

	var owner_id = _get_lobby_owner_id()
	var count = int(_steam.getNumLobbyMembers(_lobby_id))
	var current_member_ids = []
	for i in range(count):
		var member_id = str(_steam.getLobbyMemberByIndex(_lobby_id, i))
		if not _valid_steam_member_id(member_id) or current_member_ids.has(member_id):
			continue
		var member_name = member_id
		if _steam_has_method("getFriendPersonaName"):
			member_name = str(_steam.getFriendPersonaName(int(member_id)))

		_members.append({
			"steam_id": member_id,
			"name": member_name,
			"owner": member_id == owner_id
		})
		if member_id != "":
			current_member_ids.append(member_id)

	current_member_ids.sort()
	for departing_key in _kicked_departing_peer_keys.keys():
		if not current_member_ids.has(str(departing_key)):
			_kicked_departing_peer_keys.erase(departing_key)
	if _is_game_host() and _steam_transport != null:
		for member_id_value in current_member_ids:
			var current_id = str(member_id_value)
			if current_id == "" or current_id == _self_steam_id:
				continue
			_register_remote_connection(current_id, _steam_transport, current_id)
		var connected_keys = _connection_by_peer_key.keys()
		for connected_key_value in connected_keys:
			var connected_key = str(connected_key_value)
			var connection = _connection_by_peer_key.get(connected_key, {})
			if typeof(connection) == TYPE_DICTIONARY and connection.get("transport", null) == _steam_transport and not current_member_ids.has(connected_key):
				_connection_by_peer_key.erase(connected_key)
				_peer_key_by_connection.erase(_connection_lookup_key(_steam_transport, connected_key))
				_remove_player_connection(connected_key)
	var membership_changed = to_json(previous_member_ids) != to_json(current_member_ids)

	if not _is_game_host() and _game_host_steam_id != "" and not _member_list_has_steam_id(_game_host_steam_id):
		_handle_client_host_disconnect("steam_host_left_lobby")
		return

	# Ordinary lobby metadata updates (state, host name, visibility, etc.) must not
	# rebuild COOP slots. Creation/join/restage paths may force one repair because
	# P0 can be missing even when the Steam member set itself has not changed.
	if membership_changed or force_slot_sync:
		_sync_host_coop_slots_from_lobby()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()


func _member_list_has_steam_id(steam_id: String) -> bool:
	for member in _members:
		if str(member.get("steam_id", "")) == steam_id:
			return true
	return false


func _sync_host_coop_slots_from_lobby() -> void:
	if not _is_game_host():
		return
	var identity = _get_identity_manager()
	if identity != null and identity.prepare_resume_if_needed():
		return

	# COOP slot topology is only mutable during menu staging. Once the online run has entered
	# battle/shop, never rebuild from Steam lobby membership; doing so can erase P2 while the
	# authoritative run is alive.
	if _should_freeze_online_run_slots():
		_sync_slot_manager_lock_flag()
		return

	var slot_manager = _get_slot_manager()
	if slot_manager == null or not slot_manager.has_method("online_sync_remote_steam_ids"):
		return

	var remote_ids = _get_remote_ids_for_host_sync()
	slot_manager.online_sync_remote_steam_ids(remote_ids)
	_sync_host_local_join_listening_state()
	for peer_key_value in _connection_by_peer_key.keys():
		_refresh_player_connection(str(peer_key_value))
	_schedule_prime_and_broadcast_after_remote_join()


func _get_remote_ids_for_host_sync() -> Array:
	# Disconnected stable keys reserve their own slots for the same owner.
	return _session_remote_peer_keys.duplicate()


func _prune_host_known_remote_ids_to_current_members(current_remote_ids: Array) -> void:
	for i in range(_host_known_remote_ids.size() - 1, -1, -1):
		var known_id = str(_host_known_remote_ids[i])
		if known_id == "" or known_id == _self_steam_id or not _session_remote_peer_keys.has(known_id):
			_host_known_remote_ids.remove(i)


func _is_current_lobby_remote_member(steam_id: String) -> bool:
	if _kicked_departing_peer_keys.has(steam_id):
		return false
	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return false
	if _rejected_peer_keys.has(steam_id):
		return false
	if _session_remote_peer_keys.has(steam_id) or _connection_by_peer_key.has(steam_id):
		return true
	if _lobby_id == 0 or _steam == null:
		return false
	for member in _members:
		if str(member.get("steam_id", "")) == steam_id:
			return true
	if _steam_has_method("getNumLobbyMembers") and _steam_has_method("getLobbyMemberByIndex"):
		var count = int(_steam.getNumLobbyMembers(_lobby_id))
		for i in range(count):
			if str(_steam.getLobbyMemberByIndex(_lobby_id, i)) == steam_id:
				return true
	return false


func _remember_host_remote_id(steam_id: String) -> bool:
	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return false
	if _host_known_remote_ids.has(steam_id):
		return false
	_host_known_remote_ids.append(steam_id)
	return true


func _ensure_host_coop_slot_for_remote(steam_id: String) -> bool:
	if not _is_game_host() or not _session_active:
		return false
	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return false
	# Reliable P2P packets from a previous room can arrive late. Do not let such
	# packets recreate a remote placeholder unless the sender is still in the
	# current Steam lobby.
	if not _is_current_lobby_remote_member(steam_id):
		_host_known_remote_ids.erase(steam_id)
		return false
	if not _session_remote_peer_keys.has(steam_id) and _steam_transport != null:
		if not _register_remote_connection(steam_id, _steam_transport, steam_id):
			return false

	var was_new = _remember_host_remote_id(steam_id)
	var needs_sync = was_new
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_player_index_for_steam_id"):
		if int(slot_manager.get_player_index_for_steam_id(steam_id)) < 0:
			needs_sync = true

	if needs_sync:
		if _should_freeze_online_run_slots():
			return false
		_sync_host_coop_slots_from_lobby()
	return needs_sync


func _schedule_prime_and_broadcast_after_remote_join() -> void:
	# CharacterSelection updates via vanilla connected_players_updated. Give it a tick,
	# then prime empty focus slots and broadcast the resulting complete state.
	# The generation fence prevents delayed callbacks from a closed/reopened lobby
	# from touching the next CharacterSelection scene.
	var generation = _online_session_generation
	call_deferred("_prime_character_selection_and_broadcast_for_generation", generation)
	var tree = get_tree()
	if tree != null:
		var timer_a = tree.create_timer(0.10)
		timer_a.connect("timeout", self, "_prime_character_selection_and_broadcast_for_generation", [generation])
		var timer_b = tree.create_timer(0.25)
		timer_b.connect("timeout", self, "_prime_character_selection_and_broadcast_for_generation", [generation])


func _prime_character_selection_and_broadcast_for_generation(generation: int) -> void:
	if int(generation) != int(_online_session_generation):
		return
	_prime_character_selection_and_broadcast()


func _prime_character_selection_and_broadcast() -> void:
	if not _is_game_host() or not _session_active:
		return

	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null and menu_sync.has_method("host_auto_prime_character_selection_after_remote_join"):
		menu_sync.host_auto_prime_character_selection_after_remote_join()

	_send_host_phase_messages_to_all(false)
	_broadcast_selection_state(true)

func _update_lobby_owner_state() -> void:
	var owner_id = _get_lobby_owner_id()
	_update_self_steam_id()
	_is_lobby_owner = owner_id != "" and _self_steam_id != "" and owner_id == _self_steam_id


func _get_lobby_owner_id() -> String:
	if _steam == null or _lobby_id == 0:
		return ""

	if _steam_has_method("getLobbyOwner"):
		return str(_steam.getLobbyOwner(_lobby_id))

	return ""


func _update_self_steam_id() -> void:
	if _session_active and _online_role == "client" and _self_steam_id.begins_with("lan:"):
		return
	if _steam != null and _steam_has_method("getSteamID"):
		_self_steam_id = str(_steam.getSteamID())


func _ensure_steam_ready() -> bool:
	# When the Steam transport exists, it is the single owner of Steam initialization.
	# If it already determined that Steam is unavailable, do not fall back to a second
	# steamInitEx() attempt from SessionManager; just keep the session LAN-only.
	if _steam_transport != null and is_instance_valid(_steam_transport):
		_steam = _steam_transport.get_steam()
		_steam_ready = bool(_steam_transport.is_available())
		if not _steam_ready or _steam == null:
			return false
	elif _steam == null:
		_setup_steam()
		_connect_steam_signals()

	if _steam == null:
		return false

	_update_self_steam_id()
	_steam_ready = _self_steam_id != "" and _self_steam_id != "0"

	if not _steam_ready:
		return false

	if _lobby_id == 0:
		_clear_stale_join_presence_at_boot()

	return true


func _run_steam_callbacks() -> void:
	if _steam_transport != null:
		_steam_transport.poll_callbacks()
		return
	if _steam == null:
		return

	if _steam_has_method("run_callbacks"):
		_steam.run_callbacks()
	elif _steam_has_method("runCallbacks"):
		_steam.runCallbacks()


func _poll_and_send_local_client_menu_input() -> void:
	if not _session_active or _is_game_host():
		return

	var now = OS.get_ticks_msec()
	if now - _last_client_menu_input_poll_msec < CLIENT_MENU_INPUT_POLL_INTERVAL_MSEC:
		return
	_last_client_menu_input_poll_msec = now

	var menu_sync_client = _get_menu_sync_manager()
	if menu_sync_client == null or not menu_sync_client.has_method("consume_local_client_menu_messages"):
		return

	var messages = menu_sync_client.consume_local_client_menu_messages()
	if typeof(messages) != TYPE_ARRAY:
		return

	for msg in messages:
		if typeof(msg) == TYPE_DICTIONARY and not msg.empty():
			send_menu_message_to_host(msg)


func _poll_and_send_local_client_battle_input() -> void:
	if not _session_active:
		return
	var input_manager = _get_online_input_manager()
	if _is_game_host():
		if input_manager != null and input_manager.has_method("consume_host_local_shared_aim_messages"):
			for aim_message in input_manager.consume_host_local_shared_aim_messages():
				if typeof(aim_message) == TYPE_DICTIONARY and not aim_message.empty():
					broadcast_message(aim_message, "", false)
		return

	if input_manager == null or not input_manager.has_method("consume_local_battle_input_messages"):
		return
	# consume_local_battle_input_messages() updates its last-sent key/tick.
	# Sampling before scene-ready would silently discard the first new-scene input.
	# Do not buffer or replay old-scene movement; sample the current input on ready.
	if _is_client_game_scene_start_pending():
		return

	var messages = input_manager.consume_local_battle_input_messages()
	if typeof(messages) != TYPE_ARRAY:
		return

	for msg in messages:
		if typeof(msg) == TYPE_DICTIONARY and not msg.empty():
			send_battle_message_to_host(msg, false)


func _notify_menu_sync_game_start_guard(start_id: int, reason: String) -> void:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null and menu_sync.has_method("begin_game_start_guard"):
		menu_sync.begin_game_start_guard(start_id, reason)


func _is_run_page_action_guarded_by_game_start(action_type: String) -> bool:
	return action_type.begins_with("shop") or action_type.begins_with("upgrade") or action_type.begins_with("item_box")


func _poll_and_send_local_run_page_actions() -> void:
	if not _session_active:
		return
	if _is_game_host() and not _pending_host_game_start.empty():
		return
	if not _is_game_host() and OS.get_ticks_msec() < _client_ignore_stale_menu_until_msec:
		return
	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("consume_local_run_page_action_messages"):
		return
	var messages = menu_sync.consume_local_run_page_action_messages()
	if typeof(messages) != TYPE_ARRAY:
		return
	for msg in messages:
		if typeof(msg) != TYPE_DICTIONARY or msg.empty():
			continue
		# Shop/upgrade focus packets are cosmetic. Receivers apply shop focus visual-only
		# and clients ignore their own echoed focus packets.
		_local_run_page_action_seq += 1
		msg["origin_steam_id"] = _self_steam_id
		msg["action_id"] = _self_steam_id + ":" + str(_local_run_page_action_seq)
		if _is_game_host():
			_broadcast_run_page_action_sync(msg, "")
		else:
			send_menu_message_to_host(msg)


func _client_should_drop_stale_menu_scene_state(message: Dictionary) -> bool:
	if _is_game_host():
		return false
	var screen = str(message.get("screen", ""))
	if screen == "":
		return false
	var now = OS.get_ticks_msec()
	var in_game = _is_in_game_scene()
	var in_game_start_guard = now < _client_ignore_stale_menu_until_msec

	# After game_start_prepare/commit, reliable packets from the old shop/difficulty
	# page may still arrive. Drop them before they enter MenuSyncManager, otherwise the
	# client can spend a long frame applying stale page state while main.tscn is loading.
	if in_game_start_guard and screen != "game":
		var menu_sync_guard = _get_menu_sync_manager()
		if menu_sync_guard != null and menu_sync_guard.has_method("should_accept_page_state_during_game_start_guard") and bool(menu_sync_guard.should_accept_page_state_during_game_start_guard("menu_scene", screen)):
			return false
		return true

	# game_start_commit is now the only normal shop/difficulty -> battle scene entry.
	# Host still broadcasts screen=game as phase state after it enters battle; that packet
	# is useful as an old-host fallback, but during/just after a commit it is a duplicate
	# and caused a second receive_menu_scene_state_from_host() path on the client.
	if in_game_start_guard and screen == "game":
		var commit_pending = not _pending_client_game_start_commit.empty()
		var commit_deferred = not _pending_client_game_start_deferred_commit.empty() or _pending_client_game_start_deferred_call_queued
		var recently_applied_commit = _client_last_game_scene_apply_msec > 0 and now - _client_last_game_scene_apply_msec < CLIENT_STALE_MENU_GUARD_MSEC
		var recently_prepared = _client_game_start_prepare_msec > 0 and now - _client_game_start_prepare_msec < GAME_START_MAX_WAIT_MSEC
		if commit_pending or commit_deferred or recently_applied_commit or recently_prepared:
			return true

	# A large reliable screen=game menu_scene_state can be delivered very late (observed
	# near wave end). If it matches the already-applied start_id, dropping it here avoids
	# re-arming MenuSyncManager's game-start guard and losing upgrade_state/shop packets.
	if in_game and screen == "game":
		var game_start_sync = message.get("game_start_sync", {})
		var message_start_id = 0
		if typeof(game_start_sync) == TYPE_DICTIONARY:
			message_start_id = int(game_start_sync.get("start_id", 0))
		if message_start_id > 0 and _last_client_game_start_commit_id > 0 and message_start_id <= _last_client_game_start_commit_id:
			return true

	# There is no valid online transition from an active battle back to character/weapon/
	# difficulty selection. Shop is allowed after the guard window for normal wave end.
	if in_game and (screen == "character_selection" or screen == "weapon_selection" or screen == "difficulty_selection"):
		return true

	return false

func _client_should_drop_stale_run_page_action(message: Dictionary) -> bool:
	if _is_game_host():
		return false
	var action_type = str(message.get("action_type", ""))
	if action_type == "":
		return false
	var now = OS.get_ticks_msec()
	# Upgrade/item-box pages also live under main.tscn. Using _is_in_game_scene() here
	# incorrectly dropped legitimate wave-end upgrade_* actions after the first battle.
	# Only drop guarded page actions while the explicit shop/difficulty -> game transition
	# guard is active.
	if _is_run_page_action_guarded_by_game_start(action_type) and now < _client_ignore_stale_menu_until_msec:
		var menu_sync_guard = _get_menu_sync_manager()
		if menu_sync_guard != null and menu_sync_guard.has_method("should_accept_page_state_during_game_start_guard") and bool(menu_sync_guard.should_accept_page_state_during_game_start_guard("run_page_action", action_type)):
			return false
		return true
	return false


func _handle_run_page_action_sync(from_steam_id: String, message: Dictionary) -> void:
	var incoming_action_type = str(message.get("action_type", ""))
	# item_box_item_added is a Host-generated inventory delta. Never accept or relay
	# a Client-origin packet of this type; Host-local queued actions bypass this handler
	# and are broadcast directly by _poll_and_send_local_run_page_actions().
	if _is_game_host() and incoming_action_type in ["item_box_item_added", "item_box_inventory_state"]:
		return
	if _is_game_host() and not _pending_host_game_start.empty() and _is_run_page_action_guarded_by_game_start(incoming_action_type):
		return
	if not _is_game_host():
		var menu_sync_client = _get_menu_sync_manager()
		if menu_sync_client != null and menu_sync_client.has_method("receive_run_page_action_sync"):
			menu_sync_client.receive_run_page_action_sync(from_steam_id, message, _self_steam_id)
		return

	_ensure_host_coop_slot_for_remote(from_steam_id)
	if not message.has("origin_steam_id") or str(message.get("origin_steam_id", "")) == "":
		message["origin_steam_id"] = from_steam_id
	var menu_sync_host = _get_menu_sync_manager()
	var corrected_state = {}
	if menu_sync_host != null and menu_sync_host.has_method("receive_run_page_action_sync"):
		corrected_state = menu_sync_host.receive_run_page_action_sync(from_steam_id, message, _self_steam_id)
		if incoming_action_type == "shop_buy":
			_route_host_shop_buy_result(from_steam_id, message, corrected_state)
			return
		if typeof(corrected_state) == TYPE_DICTIONARY and not corrected_state.empty():
			# resolved_item is only an internal Host helper for building state_after.
			# Do not echo it back, or a tiny action can become a large packet.
			message.erase("resolved_item")
			var state_for_action = corrected_state.duplicate()
			var all_states = state_for_action.get("all_player_states", [])
			if typeof(all_states) == TYPE_ARRAY and not all_states.empty():
				message["host_states_after"] = all_states
				state_for_action.erase("all_player_states")
			message["host_state_after"] = state_for_action
			message.erase("state_after")
	if incoming_action_type == "shop_items_resync_request":
		if typeof(corrected_state) == TYPE_DICTIONARY and not corrected_state.empty():
			_send_p2p_json(from_steam_id, message, true)
		return
	var skip_origin = incoming_action_type in ["shop_focus", "upgrade_focus"]
	_broadcast_run_page_action_sync(message, from_steam_id if skip_origin else "")


func _route_host_shop_buy_result(from_steam_id: String, request: Dictionary, result) -> void:
	if not _is_game_host() or from_steam_id == "":
		return
	if typeof(result) != TYPE_DICTIONARY or not bool(result.get("shop_buy_protocol", false)):
		return

	var base = request.duplicate(true)
	# Host-side execution may attach a resolved item for local use. Network purchase
	# packets stay identity-only.
	base.erase("resolved_item")
	base.erase("resolved_shop_index")
	base.erase("host_state_after")
	base.erase("state_after")
	base.erase("host_states_after")
	if result.has("steal_extra_enemies_next_wave"):
		base["steal_extra_enemies_next_wave"] = result.get("steal_extra_enemies_next_wave", []).duplicate(true)

	if bool(result.get("host_applied", false)):
		# The requester already executed the real purchase. Send only an acknowledgement
		# to it, then replay the purchase event on every other Client.
		var acknowledgement = base.duplicate(true)
		acknowledgement["shop_buy_result"] = "success"
		acknowledgement["shop_buy_event"] = false
		acknowledgement["host_applied"] = true
		_send_p2p_json(from_steam_id, acknowledgement, true)

		var purchase_event = base.duplicate(true)
		purchase_event.erase("shop_buy_result")
		purchase_event["shop_buy_event"] = true
		purchase_event["host_applied"] = true
		_broadcast_run_page_action_sync(purchase_event, from_steam_id)
		return

	# Failure is private to the requester. It receives an explicit failure plus the
	# authoritative full player/shop state; unrelated Clients receive nothing.
	var failure = base.duplicate(true)
	failure["shop_buy_result"] = "failure"
	failure["shop_buy_event"] = false
	failure["host_applied"] = false
	var full_sync = result.get("full_sync", {})
	if typeof(full_sync) == TYPE_DICTIONARY and not full_sync.empty():
		failure["host_state_after"] = full_sync
	_send_p2p_json(from_steam_id, failure, true)


func _broadcast_run_page_action_sync(message: Dictionary, except_steam_id: String = "") -> void:
	if not _is_game_host() or not _session_active:
		return
	# Receivers prefer host_state_after. Send the authoritative shelf only once.
	if message.has("host_state_after") and message.has("state_after"):
		message = message.duplicate()
		message.erase("state_after")
	if message.has("host_states_after") and not message.host_states_after.empty() and not str(message.get("action_type", "")).begins_with("shop_"):
		message = message.duplicate()
		message.erase("host_state_after")
		message.erase("state_after")
	for peer_key_value in _get_remote_ids_for_host_sync():
		var steam_id = str(peer_key_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		if except_steam_id != "" and steam_id == except_steam_id:
			continue
		_send_p2p_json(steam_id, message, true)


func _clear_focus_input_transition_guards() -> void:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return
	var root = tree.root
	var meta_keys = [
		"brotato_online_keyboard_move_latch",
		"brotato_online_device_move_press_latch",
		"brotato_online_focus_move_burst_guard",
		"brotato_online_keyboard_move_latch_log_msec",
		"brotato_online_device_move_latch_log_msec",
		"brotato_online_focus_move_burst_guard_log_msec"
	]
	for key in meta_keys:
		if root.has_meta(key):
			root.remove_meta(key)


func _bump_online_session_generation(reason: String = "") -> void:
	var removal = _get_player_removal_manager()
	if removal != null:
		removal.reset_online_session_state()
	_kicked_departing_peer_keys.clear()
	_online_session_generation += 1
	_clear_focus_input_transition_guards()
	var heartbeat = get_parent().get_node_or_null("BrotatoOnlineNetworkHeartbeat")
	if heartbeat != null:
		heartbeat.reset_online_session_state()


func _reset_transient_online_state_for_new_session(reason: String = "") -> void:
	_client_host_disconnect_teardown_active = false
	_reset_lobby_metadata_cache()
	_stop_client_hello_retry("new_session:" + str(reason))
	_client_resume_assignment_pending = false
	_bump_online_session_generation(reason)
	_restore_client_retry_wave_setting_override()
	_last_online_character_selection_restage_scene_id = 0
	# Clear per-lobby runtime state before accepting a new lobby/session. Steam reliable P2P
	# can deliver old packets after leaving/rejoining; caches from the previous room must not
	# be reused by the next room.
	_unlock_online_run_slots()
	_reset_game_start_sync_state()
	_clear_retry_wave_sync_state("game_start_reset")
	_last_selection_broadcast_msec = 0
	_last_broadcast_selection_key = ""
	_sent_character_setup_key_by_steam_id.clear()
	_sent_weapon_setup_key_by_steam_id.clear()
	_sent_scene_transition_key_by_steam_id.clear()
	_full_item_list_scene_sync_required_by_steam_id.clear()
	_pending_p2p_chunk_sends.clear()
	_incoming_p2p_chunks.clear()
	_pending_received_menu_focus_by_sender.clear()
	_pending_received_menu_focus_order.clear()
	_seen_client_hello_by_steam_id.clear()
	_player_list_enabled_by_peer_key.clear()
	_client_seen_host_setup_key_by_sender.clear()
	_client_seen_host_setup_msec_by_sender.clear()
	_last_selection_request_reply_msec_by_steam_id.clear()
	_last_selection_request_setup_msec_by_steam_id.clear()
	_host_known_remote_ids.clear()
	_last_battle_snapshot_send_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()
	_pending_client_game_start_commit = {}
	_pending_client_game_start_deferred_commit = {}
	_pending_client_game_start_deferred_call_queued = false
	_client_game_start_prepare_msec = 0
	_last_client_game_start_commit_id = 0
	_client_ignore_stale_menu_until_msec = 0
	_client_last_game_scene_apply_msec = 0
	_pending_client_game_scene_ready_start_id = 0
	_sent_client_game_scene_ready_start_id = 0
	_client_game_start_commit_for_scene_recovery.clear()
	_client_game_scene_ready_wait_since_msec = 0
	_client_game_scene_recovery_reload_count = 0
	_client_game_scene_recovery_exhausted_logged = false
	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null and menu_sync.has_method("reset_online_session_state"):
		menu_sync.reset_online_session_state(reason)
	var battle_replica = _get_battle_replica_manager()
	if battle_replica != null and battle_replica.has_method("_clear_all"):
		battle_replica._clear_all("new_session:" + str(reason))


func _annotate_online_session_message(message: Dictionary) -> Dictionary:
	var wire = message.duplicate()
	var wire_session_id = _get_wire_session_id()
	if wire_session_id != "":
		wire["session_lobby_id"] = wire_session_id
	if _lobby_id != 0:
		wire["lobby_id"] = str(_lobby_id)
	var host_id = _get_game_host_steam_id()
	if host_id != "":
		wire["game_host_steam_id"] = host_id
	if _self_steam_id != "":
		wire["sender_steam_id"] = _self_steam_id
	var removal = _get_player_removal_manager()
	if removal != null:
		wire["roster_revision"] = removal.revision
	_annotate_battle_generation_fields(wire)
	return wire


func _is_battle_generation_message_type(msg_type: String) -> bool:
	return msg_type == "battle_aim" or msg_type == "battle_snapshot" or msg_type == "battle_reliable_events" or msg_type == "battle_terminal_state" or msg_type == "battle_input" or msg_type == "damage_claim_batch" or msg_type == "player_hp_state" or msg_type == "player_state" or msg_type == "entity_kill_claim" or msg_type == "boss_damage_report" or msg_type == "material_hit" or msg_type == "material_death" or msg_type == "dlc_pickups" or msg_type == "pickup_claim" or msg_type == "battle_entity_resync_request"


func _is_client_to_host_battle_message_type(msg_type: String) -> bool:
	return msg_type == "battle_input" or msg_type == "damage_claim_batch" or msg_type == "player_hp_state" or msg_type == "player_state" or msg_type == "entity_kill_claim" or msg_type == "boss_damage_report" or msg_type == "material_hit" or msg_type == "dlc_pickups" or msg_type == "pickup_claim" or msg_type == "battle_entity_resync_request"


func _annotate_battle_generation_fields(wire: Dictionary) -> void:
	var msg_type = str(wire.get("msg_type", ""))
	if not _is_battle_generation_message_type(msg_type):
		return
	var start_id = _host_current_battle_start_id if _is_game_host() else _client_active_battle_start_id
	if start_id > 0:
		wire["battle_start_id"] = start_id
		# Compact battle_snapshot packets keep this short field too; receivers accept either.
		wire["bs"] = start_id
	var start_kind = _host_current_battle_start_kind if _is_game_host() else _client_active_battle_start_kind
	if start_kind != "":
		wire["battle_start_kind"] = start_kind
	var retry_context = _host_current_retry_context_key if _is_game_host() else _client_active_retry_context_key
	if retry_context != "":
		wire["battle_retry_context_key"] = retry_context


func _extract_battle_start_id(message: Dictionary) -> int:
	if typeof(message) != TYPE_DICTIONARY:
		return 0
	if message.has("battle_start_id"):
		return int(message.get("battle_start_id", 0))
	if message.has("bs"):
		return int(message.get("bs", 0))
	return 0


func _arm_client_battle_generation_fence(start_id: int, start_kind: String, retry_context_key: String, reason: String) -> void:
	if start_id <= 0:
		return
	_client_expected_battle_start_id = start_id
	_client_expected_battle_start_kind = start_kind
	_client_expected_retry_context_key = retry_context_key
	_client_battle_start_fence_until_msec = OS.get_ticks_msec() + BATTLE_START_GENERATION_FENCE_MSEC
	# A confirmed RetryWave leaves the local client in a waiting state until the
	# battle scene changes. Clear that latch as soon as the host starts any new
	# battle generation, otherwise a later failure on the same wave can inherit
	# the previous ready state and keep the Retry button disabled.
	_clear_client_retry_wave_waiting_latch("battle_generation_fence:" + str(reason))
	if retry_context_key != "":
		_retry_wave_host_context_key = retry_context_key


func _activate_client_battle_generation_for_send(start_id: int, start_kind: String, retry_context_key: String, reason: String) -> void:
	if start_id <= 0:
		return
	_client_active_battle_start_id = start_id
	_client_active_battle_start_kind = start_kind
	_client_active_retry_context_key = retry_context_key


func _activate_host_battle_generation(start_id: int, start_kind: String, retry_context_key: String, reason: String) -> void:
	if start_id <= 0:
		return
	_host_current_battle_start_id = start_id
	_host_current_battle_start_kind = start_kind
	_host_current_retry_context_key = retry_context_key
	_host_battle_start_fence_until_msec = OS.get_ticks_msec() + BATTLE_START_GENERATION_FENCE_MSEC
	# Gate the first battle snapshot for every synced start, not only RetryWave.
	# Difficulty wave 1 and shop->battle can otherwise leak a cached/pre-start 0s timer
	# snapshot to clients and make them run the vanilla wave timeout immediately.
	_ensure_host_retry_first_snapshot_gate_armed(start_id, "activate:" + str(reason), true, _current_scene_instance_id())
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()


func _should_drop_stale_client_battle_packet(from_steam_id: String, message: Dictionary) -> bool:
	if not _is_game_host():
		return false
	var msg_type = str(message.get("msg_type", ""))
	if not _is_client_to_host_battle_message_type(msg_type):
		return false
	if _host_unconfirmed_game_start_by_peer.has(from_steam_id):
		# The scene-ready ACK travels on the menu channel and can lag behind battle
		# input. A valid current-generation movement packet is independent evidence
		# that this client's new battle scene has loaded. Never accept an old start_id,
		# a wrong player slot, or input while Host is still loading its own scene.
		var unconfirmed = _host_unconfirmed_game_start_by_peer[from_steam_id]
		var start_id = int(unconfirmed.get("start_id", 0))
		var can_confirm_from_input = msg_type == "battle_input" and start_id > 0 and _pending_host_game_start.empty() and start_id == _host_current_battle_start_id
		if can_confirm_from_input and _is_in_game_scene() and not _is_host_main_terminal_or_retry_state() and _extract_battle_start_id(message) == start_id:
			var player_index = bo_api_get_player_index_for_steam_id(from_steam_id)
			var packet_context = str(message.get("battle_retry_context_key", ""))
			if player_index >= 0 and player_index == int(message.get("player_index", -1)) and (_host_current_retry_context_key == "" or packet_context == _host_current_retry_context_key):
				_handle_client_game_scene_ready(from_steam_id, {"start_id": start_id})
		if _host_unconfirmed_game_start_by_peer.has(from_steam_id):
			return true
	if not _pending_host_game_start.empty() and str(_pending_host_game_start.get("start_kind", "")) == "retry_wave":
		return true
	if _host_retry_first_snapshot_needs_gate():
		return true
	var expected_start_id = int(_host_current_battle_start_id)
	if expected_start_id <= 0:
		return false
	var packet_start_id = _extract_battle_start_id(message)
	var now = OS.get_ticks_msec()
	if packet_start_id <= 0:
		if now < _host_battle_start_fence_until_msec:
			return true
		return false
	if packet_start_id != expected_start_id:
		return true
	var expected_context = str(_host_current_retry_context_key)
	var packet_context = str(message.get("battle_retry_context_key", ""))
	if expected_context != "" and packet_context != "" and packet_context != expected_context:
		return true
	return false


func _get_message_lobby_id(message: Dictionary) -> String:
	if message.has("session_lobby_id"):
		return str(message.get("session_lobby_id", ""))
	if message.has("lobby_id"):
		return str(message.get("lobby_id", ""))
	return ""


func _is_known_online_message_type(msg_type: String) -> bool:
	if msg_type in ["player_kicked", "player_removed", "player_roster_commit"]:
		return true
	if msg_type == "heartbeat":
		return true
	return msg_type == "hello" or msg_type == "request_selection_state" or msg_type == "menu_focus" or msg_type == "select_character" or msg_type == "select_weapon" or msg_type == "select_difficulty" or msg_type == "select_zone" or msg_type == "host_character_setup" or msg_type == "host_weapon_setup" or msg_type == "game_start_prepare" or msg_type == "game_start_time_ack" or msg_type == "client_game_scene_ready" or msg_type == "game_start_commit" or msg_type == "retry_wave_confirm" or msg_type == "retry_wave_decline" or msg_type == "retry_wave_state" or msg_type == "retry_wave_end" or msg_type == "menu_scene_state" or msg_type == "run_page_action_sync" or msg_type == "quick_chat" or msg_type == "battle_reliable_events" or msg_type == "battle_snapshot" or msg_type == "battle_aim" or msg_type == "battle_terminal_state" or msg_type == "selection_state" or msg_type == "battle_input" or msg_type == "damage_claim_batch" or msg_type == "player_hp_state" or msg_type == "player_state" or msg_type == "entity_kill_claim" or msg_type == "boss_damage_report" or msg_type == "material_hit" or msg_type == "material_death" or msg_type == "dlc_pickups" or msg_type == "pickup_claim" or msg_type == "battle_entity_resync_request" or msg_type == "bo_mod_message"


func _is_host_authoritative_message_type(msg_type: String) -> bool:
	if msg_type in ["player_kicked", "player_removed", "player_roster_commit"]:
		return true
	return msg_type == "host_character_setup" or msg_type == "host_weapon_setup" or msg_type == "game_start_prepare" or msg_type == "game_start_commit" or msg_type == "retry_wave_state" or msg_type == "retry_wave_end" or msg_type == "menu_scene_state" or msg_type == "run_page_action_sync" or msg_type == "quick_chat" or msg_type == "battle_reliable_events" or msg_type == "battle_snapshot" or msg_type == "battle_aim" or msg_type == "battle_terminal_state" or msg_type == "selection_state"


func _should_drop_p2p_message_for_session(from_steam_id: String, message: Dictionary) -> bool:
	var msg_type = str(message.get("msg_type", ""))
	if not _is_known_online_message_type(msg_type):
		return false

	var expected_session_id = _get_wire_session_id()
	if not _session_active or expected_session_id == "":
		return true

	var message_lobby_id = _get_message_lobby_id(message)
	if message_lobby_id == "":
		return true
	if message_lobby_id != expected_session_id:
		return true

	# Client hello is sent only after Steam reports lobby_joined. The helper also
	# queries Steam directly when the cached member list has not received its chat
	# update yet, so normal joins are not rejected by a cache race.
	if _is_game_host() and not _is_current_lobby_remote_member(from_steam_id):
		return true

	if not _is_game_host() and _is_host_authoritative_message_type(msg_type):
		var host_id = _get_game_host_steam_id()
		if host_id != "" and from_steam_id != host_id:
			return true

	return false


func _close_tracked_p2p_sessions() -> void:
	if _steam == null or not _steam_has_method("closeSessionWithUser"):
		return
	var ids = []
	for id_value in _accepted_p2p_sessions.keys():
		_append_unique_string(ids, id_value)
	for id_value in _host_known_remote_ids:
		_append_unique_string(ids, id_value)
	for member in _members:
		if typeof(member) == TYPE_DICTIONARY:
			_append_unique_string(ids, member.get("steam_id", ""))
	_append_unique_string(ids, _game_host_steam_id)
	for steam_id in ids:
		if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id or steam_id.begins_with("lan:"):
			continue
		var ok = _steam.closeSessionWithUser(int(steam_id))


func _drain_stale_p2p_packets() -> void:
	if _steam == null or not _steam_ready:
		return
	if not _steam_has_method("receiveMessagesOnChannel"):
		return
	for channel in [P2P_CHANNEL_MENU, P2P_CHANNEL_BATTLE]:
		var _dropped = _receive_steam_messages_on_channel(channel, 128)


func _append_unique_string(array: Array, value) -> void:
	var normalized = str(value)
	if normalized == "" or array.has(normalized):
		return
	array.append(normalized)


func bo_api_is_online() -> bool:
	return _has_active_online_session()


func bo_api_is_host() -> bool:
	return _has_active_online_session() and _is_game_host()


func bo_api_is_client() -> bool:
	return _has_active_online_session() and not _is_game_host()


func bo_api_get_self_steam_id() -> String:
	_update_self_steam_id()
	return _self_steam_id


func bo_api_get_host_steam_id() -> String:
	return _get_game_host_steam_id()


func bo_api_get_battle_id() -> int:
	if _is_game_host():
		return int(_host_current_battle_start_id)
	if int(_client_active_battle_start_id) > 0:
		return int(_client_active_battle_start_id)
	if int(_client_expected_battle_start_id) > 0:
		return int(_client_expected_battle_start_id)
	return 0


func bo_api_get_remote_member_steam_ids() -> Array:
	if _is_game_host():
		return _get_remote_ids_for_host_sync()
	var result = []
	for member in _members:
		if typeof(member) != TYPE_DICTIONARY:
			continue
		var steam_id = str(member.get("steam_id", ""))
		if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
			continue
		if not result.has(steam_id):
			result.append(steam_id)
	for steam_id_value in _host_known_remote_ids:
		var known_id = str(steam_id_value)
		if known_id == "" or known_id == "0" or known_id == _self_steam_id:
			continue
		if not result.has(known_id):
			result.append(known_id)
	return result


func bo_api_get_player_index_for_steam_id(steam_id: String) -> int:
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_player_index_for_steam_id"):
		return int(slot_manager.get_player_index_for_steam_id(steam_id))
	return -1


func bo_api_send_to_steam_id(target_steam_id: String, message: Dictionary, reliable: bool = true) -> bool:
	if typeof(message) != TYPE_DICTIONARY:
		return false
	if str(message.get("msg_type", "")) != "bo_mod_message":
		return false
	return _send_p2p_json(target_steam_id, message, reliable)

func send_menu_message_to_host(message: Dictionary) -> void:
	if not _session_active:
		return

	if _is_game_host():
		return

	var owner_id = _get_game_host_steam_id()
	if owner_id == "":
		return

	_send_p2p_json(owner_id, message, true)


func _is_client_game_scene_start_pending() -> bool:
	if _pending_client_game_scene_ready_start_id > 0:
		return true
	if not _pending_client_game_start_commit.empty() or not _pending_client_game_start_deferred_commit.empty():
		return true
	return _client_expected_battle_start_id > 0 and _client_active_battle_start_id != _client_expected_battle_start_id


func send_battle_message_to_host(message: Dictionary, reliable: bool = true) -> bool:
	if not _session_active:
		return false
	if _is_game_host():
		return false
	# Never stamp a previous scene's one-shot battle event with the new start_id.
	# Only scene-ready activates the new generation. The latest movement sample is
	# acquired after ready by _poll_and_send_local_client_battle_input().
	if _is_client_game_scene_start_pending():
		return false
	var owner_id = _get_game_host_steam_id()
	if owner_id == "":
		return false
	return _send_p2p_json(owner_id, message, reliable)



func send_or_broadcast_quick_chat(message: Dictionary) -> bool:
	if not _session_active:
		return false
	if _local_custom_quick_chat_disabled() and str(message.get("quick_chat_id", "")) == "":
		return false
	var wire = _sanitize_quick_chat_wire_message(message.duplicate(true))
	wire["msg_type"] = "quick_chat"
	if not wire.has("origin_steam_id") or str(wire.get("origin_steam_id", "")) == "":
		wire["origin_steam_id"] = _self_steam_id
	if _is_game_host():
		_broadcast_quick_chat(wire, "")
		return true
	return _send_p2p_json(_get_game_host_steam_id(), wire, true)


func _broadcast_quick_chat(message: Dictionary, except_steam_id: String = "") -> void:
	if not _is_game_host() or not _session_active:
		return
	for peer_key_value in _get_remote_ids_for_host_sync():
		var steam_id = str(peer_key_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		if except_steam_id != "" and steam_id == except_steam_id:
			continue
		_send_p2p_json(steam_id, message, true)


func _handle_quick_chat_message(from_steam_id: String, message: Dictionary) -> void:
	var quick_chat = _get_quick_chat_manager()
	var sanitized_message = _sanitize_quick_chat_wire_message(message.duplicate(true))
	if _is_game_host():
		var relayed = sanitized_message
		relayed["msg_type"] = "quick_chat"
		if not relayed.has("origin_steam_id") or str(relayed.get("origin_steam_id", "")) == "":
			relayed["origin_steam_id"] = from_steam_id
		if quick_chat != null and quick_chat.has_method("receive_remote_quick_chat"):
			quick_chat.receive_remote_quick_chat(relayed)
		_broadcast_quick_chat(relayed, from_steam_id)
		return
	if quick_chat != null and quick_chat.has_method("receive_remote_quick_chat"):
		quick_chat.receive_remote_quick_chat(sanitized_message)


func _sanitize_quick_chat_wire_message(message: Dictionary) -> Dictionary:
	if typeof(message) != TYPE_DICTIONARY:
		return {}
	# Custom quick chat deliberately uses the old-protocol literal-text fallback:
	# quick_chat_id == "" and text == raw user text. Keep vanilla/id-based chat
	# untouched so its localized strings retain their original length.
	if str(message.get("quick_chat_id", "")) != "":
		return message
	var text = str(message.get("text", "")).replace("\r", " ").replace("\n", " ").strip_edges()
	if text.length() > QUICK_CHAT_CUSTOM_TEXT_LIMIT:
		text = text.substr(0, QUICK_CHAT_CUSTOM_TEXT_LIMIT)
	message["text"] = text
	return message


func _build_client_content_capability_for_hello() -> Dictionary:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null and menu_sync.has_method("build_local_client_content_capability_for_hello"):
		return menu_sync.build_local_client_content_capability_for_hello()
	return {}


func _send_client_hello_to_host() -> void:
	if not _session_active or _is_game_host():
		return

	var owner_id = _get_game_host_steam_id()
	if owner_id == "":
		return

	_send_p2p_json(owner_id, {
		"msg_type": "hello",
		"role": "client",
		"hello_id": _client_hello_id,
		"steam_id": _self_steam_id,
		"mod": "six666-BrotatoOnline",
		"mod_version": NETWORK_PROTOCOL_VERSION,
		"game_version": Protocol.get_game_version(),
		"player_list_enabled": true,
		"content_capability": _build_client_content_capability_for_hello()
	}, true)


func _start_client_hello_retry() -> void:
	if not _session_active or _is_game_host():
		return
	if _client_hello_retry_active:
		return
	_client_hello_id = str(OS.get_unix_time()) + ":" + str(OS.get_ticks_usec())
	_client_hello_retry_active = true
	_client_hello_retry_delay_index = 0
	_client_hello_next_retry_msec = OS.get_ticks_msec() + int(CLIENT_HELLO_RETRY_DELAYS_MSEC[0])


func _stop_client_hello_retry(reason: String = "") -> void:
	if not _client_hello_retry_active:
		return
	_client_hello_retry_active = false
	_client_hello_retry_delay_index = 0
	_client_hello_next_retry_msec = 0


func _poll_client_hello_retry() -> void:
	if not _session_active or _is_game_host() or not _client_hello_retry_active:
		return
	var now = OS.get_ticks_msec()
	if now < _client_hello_next_retry_msec:
		return
	_send_client_hello_to_host()
	if _client_hello_retry_delay_index < CLIENT_HELLO_RETRY_DELAYS_MSEC.size() - 1:
		_client_hello_retry_delay_index += 1
	_client_hello_next_retry_msec = now + int(CLIENT_HELLO_RETRY_DELAYS_MSEC[_client_hello_retry_delay_index])


func _poll_p2p_packets(poll_menu: bool = true, poll_battle: bool = true) -> void:
	if _steam == null or not _steam_ready:
		return

	if not _steam_has_method("receiveMessagesOnChannel"):
		return

	if poll_menu:
		_poll_p2p_channel(P2P_CHANNEL_MENU, P2P_POLL_LIMIT_PER_FRAME)
		# The browser node owns channel 2 while searching from the title screen. A
		# public host polls it here only to answer pre-join latency probes.
		if _lobby_id != 0 and _is_game_host() and _get_public_lobby_enabled() and (_is_host_at_character_selection_for_lobby() or _is_in_official_coop_resume_scene()):
			_poll_p2p_channel(P2P_CHANNEL_LOBBY_BROWSER, P2P_POLL_LIMIT_PER_FRAME)
	if poll_battle:
		_poll_p2p_channel(P2P_CHANNEL_BATTLE, P2P_BATTLE_POLL_LIMIT_PER_FRAME)


func _poll_p2p_channel(channel: int, limit: int) -> void:
	var prefix = "p2p_menu"
	if channel == P2P_CHANNEL_BATTLE:
		prefix = "p2p_battle"
	elif channel == P2P_CHANNEL_LOBBY_BROWSER:
		prefix = "p2p_browser"
	var t_receive = OS.get_ticks_usec()
	var messages = _receive_steam_messages_on_channel(channel, limit)
	var received_count = messages.size()
	_bo_net_diag_cost(prefix + "_receive", t_receive, "count=" + str(received_count) + " limit=" + str(limit))

	var dropped_focus_count = 0
	var held_focus_count = 0
	var flushed_focus_count = 0
	if channel == P2P_CHANNEL_MENU and _is_game_host() and (not messages.empty() or not _pending_received_menu_focus_by_sender.empty()):
		# A full receive batch means Steam may still have older reliable focus packets
		# queued. Consume those packets without applying intermediate UI positions and
		# flush only the latest focus once the receive batch is no longer full.
		var prepared = _prepare_received_menu_packets(messages, received_count >= limit)
		if typeof(prepared) == TYPE_DICTIONARY:
			dropped_focus_count = int(prepared.get("dropped", 0))
			held_focus_count = int(prepared.get("held", 0))
			flushed_focus_count = int(prepared.get("flushed", 0))
			var kept_messages = prepared.get("messages", messages)
			if typeof(kept_messages) == TYPE_ARRAY:
				messages = kept_messages
		if dropped_focus_count > 0 or held_focus_count > 0 or flushed_focus_count > 0:
			var coalesce_key = str(received_count) + ":" + str(messages.size()) + ":" + str(dropped_focus_count) + ":" + str(held_focus_count) + ":" + str(flushed_focus_count)
			_bo_net_diag_state_change("FOCUS_COALESCE", coalesce_key, "received=" + str(received_count) + " handled=" + str(messages.size()) + " dropped_focus=" + str(dropped_focus_count) + " held_focus=" + str(held_focus_count) + " flushed_focus=" + str(flushed_focus_count), 500)

	if messages.empty():
		return

	var total_bytes = 0
	var t_handle = OS.get_ticks_usec()
	for packet in messages:
		var packet_size = _extract_packet_bytes(packet).size() if typeof(packet) == TYPE_DICTIONARY else 0
		total_bytes += packet_size
		_handle_raw_p2p_packet(packet)
	_bo_net_diag_cost(prefix + "_handle_batch", t_handle, "received=" + str(received_count) + " handled=" + str(messages.size()) + " dropped_focus=" + str(dropped_focus_count) + " held_focus=" + str(held_focus_count) + " flushed_focus=" + str(flushed_focus_count) + " bytes=" + str(total_bytes) + " limit=" + str(limit))
	if received_count >= limit or total_bytes >= BO_NET_DIAG_LARGE_BATCH_BYTES:
		var key = prefix + ":" + str(received_count) + ":" + str(messages.size()) + ":" + str(total_bytes)
		_bo_net_diag_state_change("POLL_BACKLOG", key, "channel=" + str(channel) + " received=" + str(received_count) + " handled=" + str(messages.size()) + " dropped_focus=" + str(dropped_focus_count) + " held_focus=" + str(held_focus_count) + " limit=" + str(limit) + " bytes=" + str(total_bytes), 1000)


func _prepare_received_menu_packets(messages: Array, hold_focus: bool) -> Dictionary:
	var result = []
	var dropped = 0
	for packet in messages:
		if typeof(packet) != TYPE_DICTIONARY:
			result.append(packet)
			continue
		var sender = _extract_packet_sender(packet)
		var bytes = _extract_packet_bytes(packet)
		if sender == "" or bytes.size() == 0:
			result.append(packet)
			continue
		var parsed = parse_json(bytes.get_string_from_utf8())
		if typeof(parsed) != TYPE_DICTIONARY:
			result.append(packet)
			continue
		var msg_type = str(parsed.get("msg_type", ""))
		var session_key = str(parsed.get("session_lobby_id", parsed.get("lobby_id", "")))
		var focus_key = sender + ":" + session_key
		if msg_type == "menu_focus":
			if _pending_received_menu_focus_by_sender.has(focus_key):
				dropped += 1
			_pending_received_menu_focus_by_sender[focus_key] = packet
			_pending_received_menu_focus_order.erase(focus_key)
			_pending_received_menu_focus_order.append(focus_key)
			continue

		# A character/weapon confirmation includes the selected item and applies its own
		# focus on Host. Any older pending focus from this sender is already obsolete.
		if msg_type == "select_character" or msg_type == "select_weapon":
			if _pending_received_menu_focus_by_sender.has(focus_key):
				_pending_received_menu_focus_by_sender.erase(focus_key)
				_pending_received_menu_focus_order.erase(focus_key)
				dropped += 1
		result.append(packet)

	var held = _pending_received_menu_focus_by_sender.size()
	var flushed = 0
	if not hold_focus and not _pending_received_menu_focus_by_sender.empty():
		for focus_key in _pending_received_menu_focus_order:
			if not _pending_received_menu_focus_by_sender.has(focus_key):
				continue
			result.append(_pending_received_menu_focus_by_sender[focus_key])
			flushed += 1
		_pending_received_menu_focus_by_sender.clear()
		_pending_received_menu_focus_order.clear()
		held = 0

	return {
		"messages": result,
		"dropped": dropped,
		"held": held,
		"flushed": flushed
	}


func _receive_steam_messages_on_channel(channel: int, limit: int) -> Array:
	if _steam_transport != null:
		return _steam_transport.receive_packets(channel, limit)
	var result = _steam.receiveMessagesOnChannel(channel, limit)
	if typeof(result) == TYPE_ARRAY:
		return result
	if typeof(result) == TYPE_DICTIONARY:
		if result.has("messages") and typeof(result["messages"]) == TYPE_ARRAY:
			return result["messages"]
		if result.has("data") and typeof(result["data"]) == TYPE_ARRAY:
			return result["data"]
		if result.has("message") or result.has("payload") or result.has("bytes"):
			return [result]
	return []


func _handle_raw_p2p_packet(packet) -> void:
	if typeof(packet) != TYPE_DICTIONARY:
		return

	var packet_start_usec = OS.get_ticks_usec()
	var from_steam_id = _extract_packet_sender(packet)
	var bytes = _extract_packet_bytes(packet)
	if from_steam_id == "" or bytes.size() == 0:
		return

	var t_parse = OS.get_ticks_usec()
	var text = bytes.get_string_from_utf8()
	var parsed = parse_json(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	var msg_type = str(parsed.get("msg_type", ""))
	_bo_net_diag_cost("packet_parse:" + msg_type, t_parse, "bytes=" + str(bytes.size()) + " from=" + from_steam_id)
	if msg_type == "p2p_json_chunk":
		var chunk_type = str(parsed.get("final_msg_type", ""))
		var chunk_count = int(parsed.get("chunk_count", 0))
		var original_bytes = int(parsed.get("original_bytes", 0))
		parsed = _receive_p2p_json_chunk(from_steam_id, parsed)
		if typeof(parsed) != TYPE_DICTIONARY or parsed.empty():
			if chunk_count > 0 and original_bytes >= BO_NET_DIAG_LARGE_PACKET_BYTES:
				_bo_net_diag_state_change("RX_CHUNK", from_steam_id + ":" + chunk_type + ":" + str(chunk_count) + ":" + str(original_bytes), "from=" + from_steam_id + " final_type=" + chunk_type + " chunks=" + str(chunk_count) + " original_bytes=" + str(original_bytes), 1000)
			return
		msg_type = str(parsed.get("msg_type", ""))
	# Browser probes are intentionally sent before joining a lobby, so they must
	# bypass the online-session generation/member filters used by game traffic.
	if msg_type == "lobby_ping_request":
		_handle_lobby_browser_ping_request(from_steam_id, parsed)
		_bo_net_diag_cost("packet_total:" + msg_type, packet_start_usec, "bytes=" + str(bytes.size()) + " from=" + from_steam_id)
		return
	if _should_drop_p2p_message_for_session(from_steam_id, parsed):
		return
	var t_handle = OS.get_ticks_usec()
	_handle_p2p_message(from_steam_id, parsed)
	_bo_net_diag_cost("packet_handle:" + msg_type, t_handle, "bytes=" + str(bytes.size()) + " from=" + from_steam_id + " " + _bo_net_diag_message_summary(parsed))
	_bo_net_diag_cost("packet_total:" + msg_type, packet_start_usec, "bytes=" + str(bytes.size()) + " from=" + from_steam_id + " " + _bo_net_diag_message_summary(parsed))


func _handle_lobby_browser_ping_request(from_steam_id: String, message: Dictionary) -> void:
	if _steam == null or _lobby_id == 0 or not _is_game_host() or not _get_public_lobby_enabled():
		return
	if from_steam_id == "" or from_steam_id == "0" or from_steam_id == _self_steam_id:
		return
	if int(str(message.get("lobby_id", "0"))) != int(_lobby_id):
		return
	var nonce = str(message.get("nonce", ""))
	if nonce == "" or nonce.length() > 160:
		return

	var now = OS.get_ticks_msec()
	var last_reply = int(_browser_ping_last_reply_msec_by_steam_id.get(from_steam_id, 0))
	if now - last_reply < BROWSER_PING_REPLY_MIN_INTERVAL_MSEC:
		return
	_browser_ping_last_reply_msec_by_steam_id[from_steam_id] = now

	if not _steam_has_method("sendMessageToUser"):
		return
	_prepare_steam_messages_session_with_peer(from_steam_id, "lobby_browser_ping")
	var response = {
		"msg_type": "lobby_ping_response",
		"lobby_id": str(_lobby_id),
		"nonce": nonce
	}
	var payload = to_json(response).to_utf8()
	var _result = _steam.sendMessageToUser(int(from_steam_id), payload, 0, P2P_CHANNEL_LOBBY_BROWSER)


func _extract_packet_sender(packet: Dictionary) -> String:
	var keys = ["remote_steam_id", "steam_id_remote", "steamIDRemote", "steam_id", "sender", "remote_id", "remote"]
	for key in keys:
		if packet.has(key):
			return _extract_steam_id_value(packet[key])
	var identity_keys = ["identity", "identity_remote", "remote_identity", "networking_identity"]
	for key in identity_keys:
		if packet.has(key):
			var steam_id = _extract_steam_id_value(packet[key])
			if steam_id != "":
				return steam_id
	return ""


func _extract_steam_id_value(value) -> String:
	if typeof(value) == TYPE_NIL:
		return ""
	if typeof(value) == TYPE_DICTIONARY:
		for key in ["steam_id", "steamID", "steamID64", "id", "remote_steam_id"]:
			if value.has(key):
				return str(value[key])
		return ""
	return str(value)


func _extract_packet_bytes(packet: Dictionary) -> PoolByteArray:
	var keys = ["data", "payload", "bytes", "message", "body"]
	for key in keys:
		if packet.has(key):
			var value = packet[key]
			if typeof(value) == TYPE_RAW_ARRAY:
				return value
			if typeof(value) == TYPE_ARRAY:
				var arr = PoolByteArray()
				for b in value:
					arr.append(int(b))
				return arr
			if typeof(value) == TYPE_STRING:
				return str(value).to_utf8()
	return PoolByteArray()


func _mark_full_item_list_scene_sync_required(steam_id: String, reason: String) -> void:
	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return
	# A fresh/rejoined client has no reliable local held-item baseline for endless 21+.
	# Keep this per-client latch until its next authoritative scene/game-start payload
	# carries a compact full item list.
	_full_item_list_scene_sync_required_by_steam_id[steam_id] = str(reason) + ":" + str(OS.get_ticks_msec())


func _should_force_full_item_list_for_scene_sync_to_client(steam_id: String) -> bool:
	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return false
	if _full_item_list_scene_sync_required_by_steam_id.has(steam_id):
		return true
	# While the official Continue gate is still visible, be conservative: the client is
	# bootstrapping a saved run rather than advancing from the previous online shop.
	return _is_in_official_coop_resume_scene()


func should_force_full_item_list_for_next_scene_sync() -> bool:
	# Public query used by MenuSync when building shop->battle run_config. If any client
	# still needs a baseline, send the full compact item list to everyone in that start
	# packet; it is cheaper and safer than per-client divergent game_start_commit payloads.
	return not _full_item_list_scene_sync_required_by_steam_id.empty() or _is_in_official_coop_resume_scene()


func _clear_full_item_list_scene_sync_requirement_for_client(steam_id: String) -> void:
	if steam_id == "" or steam_id == "0":
		return
	_full_item_list_scene_sync_required_by_steam_id.erase(steam_id)


func _handle_client_selection_state_request(from_steam_id: String, message: Dictionary) -> void:
	if not _is_game_host() or not _session_active:
		return

	_ensure_host_coop_slot_for_remote(from_steam_id)

	var now = OS.get_ticks_msec()
	var last_reply = int(_last_selection_request_reply_msec_by_steam_id.get(from_steam_id, 0))
	if last_reply > 0 and now - last_reply < HOST_SELECTION_REQUEST_REPLY_MIN_INTERVAL_MSEC:
		return
	_last_selection_request_reply_msec_by_steam_id[from_steam_id] = now

	# request_selection_state is a lightweight resync request. Do not force a full
	# host_character_setup / host_weapon_setup here; those packets include the
	# full Host catalog and are expensive to rebuild and send. A forced resend here
	# can create a feedback loop because older clients request state immediately
	# after receiving host_*_setup. Only allow a de-duplicated setup resend at a
	# low frequency for recovery from genuinely missing catalog/setup state.
	var reason = str(message.get("reason", ""))
	var should_consider_setup = reason != "after_host_character_setup" and reason != "after_host_weapon_setup"
	if should_consider_setup:
		var last_setup = int(_last_selection_request_setup_msec_by_steam_id.get(from_steam_id, 0))
		if last_setup <= 0 or now - last_setup >= HOST_SELECTION_REQUEST_SETUP_MIN_INTERVAL_MSEC:
			_last_selection_request_setup_msec_by_steam_id[from_steam_id] = now
			_send_host_phase_setup_to_client(from_steam_id, false)

	_send_selection_state_to_client(from_steam_id, true)

func _get_host_setup_dedup_key(message: Dictionary) -> String:
	var stable = message.duplicate(true)
	# selection_state is applied by a separate lightweight packet and should not
	# make setup packets unique. Setup is only scene/layout/catalog/run_config.
	stable.erase("selection_state")
	stable.erase("sent_msec")
	stable.erase("timestamp")
	return to_json(stable)


func _host_setup_has_valid_local_slot(message: Dictionary) -> bool:
	if _is_game_host():
		return false
	var target_client_steam_id = str(message.get("target_client_steam_id", message.get("client_steam_id", _self_steam_id)))
	if target_client_steam_id == "":
		target_client_steam_id = _self_steam_id
	if _self_steam_id != "" and target_client_steam_id != "" and target_client_steam_id != _self_steam_id:
		return false

	var players = message.get("players", [])
	if typeof(players) != TYPE_ARRAY or players.empty():
		return false
	var target_client_player_index = int(message.get("target_client_player_index", message.get("client_player_index", -1)))
	var matched = 0
	for player_data in players:
		if typeof(player_data) != TYPE_DICTIONARY:
			continue
		var player_index = int(player_data.get("player_index", -1))
		var steam_id = str(player_data.get("steam_id", ""))
		if _self_steam_id != "" and steam_id == _self_steam_id:
			matched += 1
		elif steam_id == "" and target_client_player_index >= 0 and player_index == target_client_player_index:
			matched += 1
	return matched == 1


func _should_ignore_duplicate_host_setup(from_steam_id: String, msg_type: String, message: Dictionary) -> bool:
	if _is_game_host():
		return false
	var sender = str(from_steam_id)
	if sender == "":
		return false
	var slot_key = sender + "|" + msg_type
	var setup_key = _get_host_setup_dedup_key(message)
	var now = OS.get_ticks_msec()
	var last_key = str(_client_seen_host_setup_key_by_sender.get(slot_key, ""))
	var last_msec = int(_client_seen_host_setup_msec_by_sender.get(slot_key, 0))
	if last_key == setup_key and last_msec > 0 and now - last_msec < CLIENT_SETUP_DUPLICATE_SUPPRESS_MSEC:
		return true
	_client_seen_host_setup_key_by_sender[slot_key] = setup_key
	_client_seen_host_setup_msec_by_sender[slot_key] = now
	return false


func _update_client_members_from_selection_state(message: Dictionary) -> void:
	var players = message.get("players", [])
	if typeof(players) != TYPE_ARRAY:
		return
	var next_members = []
	for player_data in players:
		if typeof(player_data) != TYPE_DICTIONARY:
			continue
		var peer_key = str(player_data.get("steam_id", ""))
		if peer_key == "" and int(player_data.get("player_index", -1)) == 0:
			peer_key = _get_game_host_steam_id()
		if peer_key == "":
			continue
		next_members.append({"steam_id": peer_key, "name": peer_key, "owner": peer_key == _get_game_host_steam_id()})
	if not next_members.empty():
		_members = next_members


func _accept_client_protocol(peer_key: String, message: Dictionary) -> bool:
	if Protocol.is_compatible(message.get("mod_version", ""), message.get("game_version", "")):
		return true
	# This existing control message is understood by the previous release too.
	# Flush its reliable notice before closing, and never acknowledge the hello.
	detach_kicked_peer(peer_key, {"reason": "protocol_mismatch", "mod_version": NETWORK_PROTOCOL_VERSION, "game_version": Protocol.get_game_version()})
	_seen_client_hello_by_steam_id.erase(peer_key)
	_sync_host_coop_slots_from_lobby()
	return false


func _handle_p2p_message(from_steam_id: String, message: Dictionary) -> void:
	var msg_type = str(message.get("msg_type", ""))
	if _is_game_host():
		if msg_type == "hello" and not _accept_client_protocol(from_steam_id, message):
			return
		if not _seen_client_hello_by_steam_id.has(from_steam_id) and not msg_type in ["hello", "heartbeat", "p2p_json_chunk"]:
			return
	var identity = _get_identity_manager()
	if _is_game_host() and identity != null and identity.is_resume_pending() and not msg_type in ["hello", "heartbeat", "p2p_json_chunk"]:
		return
	var removal = _get_player_removal_manager()
	if removal != null and msg_type != "p2p_json_chunk":
		if removal.handle_network_message(from_steam_id, message):
			return
		if removal.should_drop_message(from_steam_id, message):
			return
	if msg_type == "heartbeat":
		# Validate here too for callers that bypass _handle_raw_p2p_packet.
		if _should_drop_p2p_message_for_session(from_steam_id, message):
			return
		_receive_game_start_heartbeat(from_steam_id, message)
		var heartbeat = get_parent().get_node_or_null("BrotatoOnlineNetworkHeartbeat")
		if heartbeat != null:
			heartbeat.receive_heartbeat(from_steam_id, message)
		return
	# Client capability is authoritative only in hello (handled below). On clients,
	# accept the symmetric Host capability only from the current game host so another
	# peer cannot spoof feature support with an unrelated packet.
	if not _is_game_host() and from_steam_id == _get_game_host_steam_id() and message.has(FEATURE_PLAYER_LIST_KEY):
		_player_list_enabled_by_peer_key[from_steam_id] = bool(message.get(FEATURE_PLAYER_LIST_KEY, false))

	# Safety fallback: some SteamNetworkingMessages receive paths may dispatch directly
	# into _handle_p2p_message without passing through _handle_raw_p2p_packet's
	# chunk reassembly gate. Never let p2p_json_chunk fall through to the
	# unknown-message logger, because payload_b64 can be tens of KB per line and
	# the real final message will never be applied.
	if msg_type == "p2p_json_chunk":
		var reassembled = _receive_p2p_json_chunk(from_steam_id, message)
		if typeof(reassembled) != TYPE_DICTIONARY or reassembled.empty():
			return
		if _should_drop_p2p_message_for_session(from_steam_id, reassembled):
			return
		_handle_p2p_message(from_steam_id, reassembled)
		return

	if msg_type == "bo_mod_message":
		var api = _get_brotato_online_api()
		if api != null and api.has_method("receive_mod_message"):
			api.receive_mod_message(from_steam_id, message)
		return

	if _should_drop_stale_client_battle_packet(from_steam_id, message):
		return

	if msg_type in ["material_hit", "material_death"]:
		if _extract_battle_start_id(message) != bo_api_get_battle_id() or int(message.get("wave", -1)) != RunData.current_wave or not _is_in_game_scene():
			return
		var idx = int(message.get("player_index", -1))
		if idx < 0 or idx >= RunData.get_player_count():
			return
		if _is_game_host() and msg_type == "material_hit" and bo_api_get_player_index_for_steam_id(from_steam_id) == idx and _get_remote_ids_for_host_sync().has(from_steam_id):
			_get_state_snapshot_manager().bo_apply_material_hit(idx, message)
		elif not _is_game_host() and msg_type == "material_death" and from_steam_id == _get_game_host_steam_id() and idx == _get_slot_manager().get_local_mirrored_player_index():
			_get_battle_replica_manager()._force_owned_player_dead_from_host_terminal(0)
		return
	if msg_type == "dlc_pickups":
		var main = get_tree().current_scene
		if _extract_battle_start_id(message) != bo_api_get_battle_id() or int(message.get("wave", -1)) != RunData.current_wave:
			return
		if main == null or not main.has_method("bo_receive_pickups"):
			return
		if _is_game_host():
			var slot = bo_api_get_player_index_for_steam_id(from_steam_id)
			if slot >= 0 and _get_remote_ids_for_host_sync().has(from_steam_id):
				main.bo_receive_pickups(message, slot, from_steam_id)
		elif from_steam_id == _get_game_host_steam_id():
			main.bo_receive_pickups(message, -1, from_steam_id)
		return

	if msg_type == "hello":
		var hello_start_usec = OS.get_ticks_usec()
		var capability_usec = 0
		var mark_sync_usec = 0
		var ensure_slot_usec = 0
		var refresh_members_usec = 0
		var dlc_gate_usec = 0
		var send_setup_usec = 0
		var send_selection_usec = 0
		var broadcast_usec = 0
		var hello_id = str(message.get("hello_id", ""))
		var first_hello = not _seen_client_hello_by_steam_id.has(from_steam_id) or (hello_id != "" and _seen_client_hello_by_steam_id[from_steam_id] != hello_id)
		_seen_client_hello_by_steam_id[from_steam_id] = hello_id
		var connection = _connection_by_peer_key.get(from_steam_id, {})
		var recovering = connection.erase("phase_recovery_pending")
		var now = OS.get_ticks_msec()
		# A peer still asking after the grace period may have lost an accepted setup on disconnect.
		var retry_setup = not first_hello and now - int(connection.get("last_hello_setup_msec", now)) >= GAME_START_RECOVERY_MAX_INTERVAL_MSEC
		if retry_setup and _has_pending_p2p_send_for_target_channel(from_steam_id, P2P_CHANNEL_MENU):
			connection["last_hello_setup_msec"] = now
			retry_setup = false
		# Old clients do not carry this field. Treat absence as an explicit lack of
		# player-list protocol support so Host UI can distinguish it from ping timeout.
		_player_list_enabled_by_peer_key[from_steam_id] = bool(message.get(FEATURE_PLAYER_LIST_KEY, false))
		var client_content_changed = false
		var menu_sync_for_capability = _get_menu_sync_manager()
		var stage_start_usec = OS.get_ticks_usec()
		if _is_game_host() and menu_sync_for_capability != null and menu_sync_for_capability.has_method("receive_client_content_capability_from_hello"):
			client_content_changed = bool(menu_sync_for_capability.receive_client_content_capability_from_hello(from_steam_id, message))
		capability_usec = OS.get_ticks_usec() - stage_start_usec
		stage_start_usec = OS.get_ticks_usec()
		if first_hello and _is_game_host() and _is_in_game_scene() and menu_sync_for_capability != null:
			menu_sync_for_capability.refresh_progression_for_join()
		# Legacy hello packets have no attempt ID to distinguish a new bootstrap from a retry.
		var refresh_setup = first_hello or recovering or client_content_changed or retry_setup
		if refresh_setup or (hello_id == "" and (_is_in_official_coop_resume_scene() or _is_in_game_scene() or _is_in_shop_scene())):
			connection["last_hello_setup_msec"] = now
			_mark_full_item_list_scene_sync_required(from_steam_id, "hello")
		mark_sync_usec = OS.get_ticks_usec() - stage_start_usec
		if first_hello:
			var cap_for_log = message.get("content_capability", {})
			var cap_count_for_log = 0
			if typeof(cap_for_log) == TYPE_DICTIONARY:
				cap_count_for_log = int(cap_for_log.get("character_count", 0))
		if _is_game_host():
			stage_start_usec = OS.get_ticks_usec()
			_ensure_host_coop_slot_for_remote(from_steam_id)
			ensure_slot_usec = OS.get_ticks_usec() - stage_start_usec
			stage_start_usec = OS.get_ticks_usec()
			if first_hello and not _should_freeze_online_run_slots():
				_refresh_lobby_members()
				_schedule_prime_and_broadcast_after_remote_join()
			refresh_members_usec = OS.get_ticks_usec() - stage_start_usec
			stage_start_usec = OS.get_ticks_usec()
			if client_content_changed:
				_sent_character_setup_key_by_steam_id.clear()
				_last_broadcast_selection_key = ""
				if menu_sync_for_capability != null and menu_sync_for_capability.has_method("apply_host_dlc_gate_now"):
					menu_sync_for_capability.apply_host_dlc_gate_now()
			dlc_gate_usec = OS.get_ticks_usec() - stage_start_usec
			stage_start_usec = OS.get_ticks_usec()
			_send_host_phase_setup_to_client(from_steam_id, refresh_setup)
			send_setup_usec = OS.get_ticks_usec() - stage_start_usec
			stage_start_usec = OS.get_ticks_usec()
			_send_selection_state_to_client(from_steam_id, first_hello or client_content_changed)
			send_selection_usec = OS.get_ticks_usec() - stage_start_usec
			stage_start_usec = OS.get_ticks_usec()
			if client_content_changed:
				_send_host_phase_messages_to_all(true, from_steam_id)
				_broadcast_selection_state(true)
			broadcast_usec = OS.get_ticks_usec() - stage_start_usec
		var hello_total_usec = OS.get_ticks_usec() - hello_start_usec
		if hello_total_usec >= BO_NET_DIAG_SINGLE_COST_USEC:
			_bo_net_diag_log("HELLO_DETAIL", "total_us=" + str(hello_total_usec) + " capability_us=" + str(capability_usec) + " mark_sync_us=" + str(mark_sync_usec) + " ensure_slot_us=" + str(ensure_slot_usec) + " refresh_members_us=" + str(refresh_members_usec) + " dlc_gate_us=" + str(dlc_gate_usec) + " send_setup_us=" + str(send_setup_usec) + " send_selection_us=" + str(send_selection_usec) + " broadcast_us=" + str(broadcast_usec) + " first=" + str(first_hello) + " content_changed=" + str(client_content_changed) + " from=" + from_steam_id)
		return

	if msg_type == "request_selection_state":
		if _is_game_host():
			_handle_client_selection_state_request(from_steam_id, message)
		return

	if msg_type == "menu_focus" or msg_type == "select_character" or msg_type == "select_weapon" or msg_type == "select_difficulty" or msg_type == "select_zone":
		if not _is_game_host():
			return

		_ensure_host_coop_slot_for_remote(from_steam_id)

		var menu_sync = _get_menu_sync_manager()
		if menu_sync == null or not menu_sync.has_method("receive_menu_message"):
			return

		menu_sync.receive_menu_message(from_steam_id, message)
		if msg_type == "menu_focus":
			# Focus changes can arrive every 50 ms. Do not immediately fan out a full
			# four-player selection_state for every intermediate tile. The normal
			# 250 ms selection poll broadcasts the latest authoritative focus, matching
			# Host-local focus cadence and preventing reliable-packet/UI refresh storms.
			return
		_send_host_phase_messages_to_all(false)
		_broadcast_selection_state(true)
		return

	if msg_type == "host_character_setup":
		if _is_game_host():
			return
		# Do not unlock a valid battle/shop mirror for an incomplete or misdirected
		# setup packet. Keep hello retries active until a correctly targeted setup arrives.
		if not _host_setup_has_valid_local_slot(message):
			return
		_stop_client_hello_retry("host_character_setup")
		if _should_ignore_duplicate_host_setup(from_steam_id, msg_type, message):
			return
		# A fresh character setup means Host has returned to mutable staging. Clear the
		# previous battle/shop lock before MenuSync asks OnlinePlayerSlotManager to
		# rebuild the mirrored local/remote slot layout.
		_unlock_online_run_slots()
		_sync_slot_manager_lock_flag()
		_apply_host_zone_sync_for_client(message, "host_character_setup")
		var menu_sync_setup = _get_menu_sync_manager()
		if menu_sync_setup != null and menu_sync_setup.has_method("receive_host_character_setup_from_host"):
			_online_flow_started = true
			_online_flow_left_since_msec = 0
			menu_sync_setup.receive_host_character_setup_from_host(message, _self_steam_id, _get_game_host_steam_id())
		return

	if msg_type == "host_weapon_setup":
		if _is_game_host():
			return
		if not _host_setup_has_valid_local_slot(message):
			return
		_stop_client_hello_retry("host_weapon_setup")
		if _should_ignore_duplicate_host_setup(from_steam_id, msg_type, message):
			return
		_unlock_online_run_slots()
		_sync_slot_manager_lock_flag()
		_apply_host_zone_sync_for_client(message, "host_weapon_setup")
		var menu_sync_weapon_setup = _get_menu_sync_manager()
		if menu_sync_weapon_setup != null and menu_sync_weapon_setup.has_method("receive_host_weapon_setup_from_host"):
			_online_flow_started = true
			_online_flow_left_since_msec = 0
			menu_sync_weapon_setup.receive_host_weapon_setup_from_host(message, _self_steam_id, _get_game_host_steam_id())
		return

	if msg_type == "game_start_prepare":
		if _is_game_host():
			return
		_handle_game_start_prepare_from_host(message)
		return

	if msg_type == "game_start_time_ack":
		if _is_game_host():
			_handle_game_start_time_ack(from_steam_id, message)
		return

	if msg_type == "client_game_scene_ready":
		if _is_game_host():
			_handle_client_game_scene_ready(from_steam_id, message)
		return

	if msg_type == "game_start_commit":
		if _is_game_host():
			return
		_handle_game_start_commit_from_host(message)
		return

	if msg_type == "retry_wave_confirm":
		if _is_game_host():
			_handle_retry_wave_confirm_from_client(from_steam_id, message)
		return

	if msg_type == "retry_wave_decline":
		if _is_game_host():
			_handle_retry_wave_decline_from_client(from_steam_id, message)
		return

	if msg_type == "retry_wave_state":
		if not _is_game_host():
			_handle_retry_wave_state_from_host(message)
		return

	if msg_type == "retry_wave_end":
		if not _is_game_host():
			_handle_retry_wave_end_from_host(message)
		return

	if msg_type == "menu_scene_state":
		if _is_game_host():
			return
		if _client_should_drop_stale_menu_scene_state(message):
			return
		_client_resume_assignment_pending = false
		_stop_client_hello_retry("menu_scene_state")
		_apply_host_zone_sync_for_client(message, "menu_scene_state")
		var menu_sync_scene_client = _get_menu_sync_manager()
		if menu_sync_scene_client != null and menu_sync_scene_client.has_method("receive_menu_scene_state_from_host"):
			var screen = str(message.get("screen", ""))
			if screen != "" and screen != "none":
				_online_flow_started = true
				_online_flow_left_since_msec = 0
			# Apply Host slot_layout before locking the slot manager. Official Continue
			# clients join directly into shop flow and have not seen character/weapon
			# selection_state, so their local player index must be mirrored here.
			menu_sync_scene_client.receive_menu_scene_state_from_host(message, _self_steam_id, _get_game_host_steam_id())
			if screen == "game" or screen.find("shop") != -1:
				_lock_online_run_slots("client_scene_state:" + screen)
			# game_start_commit is the preferred path. A direct screen=game scene-state is kept as a fallback
			# for older hosts or duplicate broadcasts after the Host has already entered battle.
		return

	if msg_type == "run_page_action_sync":
		if _client_should_drop_stale_run_page_action(message):
			return
		_handle_run_page_action_sync(from_steam_id, message)
		return

	if msg_type == "quick_chat":
		_handle_quick_chat_message(from_steam_id, message)
		return

	if msg_type == "battle_reliable_events":
		if _is_game_host():
			return
		if _should_drop_stale_retry_battle_packet(message):
			return
		_stop_client_hello_retry("battle_reliable_events")
		_handle_battle_reliable_events_from_host(message)
		return

	if msg_type == "battle_terminal_state":
		if _is_game_host():
			return
		if _should_drop_stale_retry_battle_packet(message):
			return
		_stop_client_hello_retry("battle_terminal_state")
		_handle_battle_terminal_state_from_host(message)
		return

	if msg_type == "battle_snapshot":
		if _is_game_host():
			return
		if _should_drop_stale_retry_battle_packet(message):
			return
		_stop_client_hello_retry("battle_snapshot")
		_handle_battle_snapshot_from_host(message)
		return

	if msg_type == "selection_state":
		var menu_sync_client = _get_menu_sync_manager()
		if not _is_game_host():
			_update_client_members_from_selection_state(message)
			_apply_host_zone_sync_for_client(message, "selection_state")
			var state_screen = str(message.get("screen", ""))
			if (state_screen == "character_selection" or state_screen == "weapon_selection") and menu_sync_client != null and menu_sync_client.has_method("has_host_catalog_for_screen") and not menu_sync_client.has_host_catalog_for_screen(state_screen):
				_send_client_hello_to_host()
				return
			_stop_client_hello_retry("selection_state")
		if menu_sync_client != null and menu_sync_client.has_method("receive_selection_state_from_host"):
			menu_sync_client.receive_selection_state_from_host(message, _self_steam_id, _get_game_host_steam_id())
		return


	if msg_type == "battle_aim":
		if _is_game_host() or from_steam_id != _get_game_host_steam_id():
			return
		var shared_input = _get_online_input_manager()
		if shared_input != null and shared_input.has_method("receive_shared_aim_from_host"):
			shared_input.receive_shared_aim_from_host(message)
		return

	if msg_type == "battle_input":
		if not _is_game_host():
			return

		_ensure_host_coop_slot_for_remote(from_steam_id)

		var input_manager = _get_online_input_manager()
		if input_manager == null or not input_manager.has_method("receive_battle_input"):
			return

		var shared_aim = input_manager.receive_battle_input(from_steam_id, message)
		if typeof(shared_aim) == TYPE_DICTIONARY and not shared_aim.empty():
			# Rebuild using the validated host-side slot index; do not trust the
			# player_index claimed in a client packet.
			broadcast_message(shared_aim, "", false)
		return

	if msg_type == "damage_claim_batch":
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		var snapshot_manager = _get_state_snapshot_manager()
		if snapshot_manager != null and snapshot_manager.has_method("apply_damage_claim_batch"):
			snapshot_manager.apply_damage_claim_batch(from_steam_id, message)
		else:
			pass
		return

	if msg_type == "player_hp_state":
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		var snapshot_manager_hp = _get_state_snapshot_manager()
		if snapshot_manager_hp != null and snapshot_manager_hp.has_method("apply_player_hp_state"):
			snapshot_manager_hp.apply_player_hp_state(from_steam_id, message)
		return

	if msg_type == "player_state":
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		var snapshot_manager_ps = _get_state_snapshot_manager()
		if snapshot_manager_ps != null and snapshot_manager_ps.has_method("apply_player_state"):
			snapshot_manager_ps.apply_player_state(from_steam_id, message)
		return

	if msg_type == "entity_kill_claim":
		var claim_category = str(message.get("category", ""))
		if not ENABLE_DEATH_REPORT_MESSAGES and not (ENABLE_BOSS_ELITE_DEATH_REPORT_MESSAGES and (claim_category == "boss" or claim_category == "elite")):
			return
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		var snapshot_manager_kill = _get_state_snapshot_manager()
		if snapshot_manager_kill != null and snapshot_manager_kill.has_method("apply_entity_kill_claim"):
			snapshot_manager_kill.apply_entity_kill_claim(from_steam_id, message)
		return

	if msg_type == "boss_damage_report":
		if not (ENABLE_DEATH_REPORT_MESSAGES or ENABLE_BOSS_ONE_SHOT_REPORT_MESSAGES):
			return
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		var snapshot_manager_boss = _get_state_snapshot_manager()
		if snapshot_manager_boss != null and snapshot_manager_boss.has_method("apply_boss_damage_report"):
			snapshot_manager_boss.apply_boss_damage_report(from_steam_id, message)
		return

	if msg_type == "battle_entity_resync_request":
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		_handle_battle_entity_resync_request(from_steam_id, message)
		return

	if msg_type == "pickup_claim":
		if not _is_game_host():
			return
		_ensure_host_coop_slot_for_remote(from_steam_id)
		var snapshot_manager_pickup = _get_state_snapshot_manager()
		if snapshot_manager_pickup != null and snapshot_manager_pickup.has_method("apply_pickup_claim"):
			snapshot_manager_pickup.apply_pickup_claim(from_steam_id, message)
		return

func _handle_battle_entity_resync_request(from_steam_id: String, message: Dictionary) -> void:
	var snapshot_manager = _get_state_snapshot_manager()
	if snapshot_manager == null or not snapshot_manager.has_method("build_battle_entity_resync_payload"):
		return
	var net_ids = []
	var raw_ids = message.get("net_ids", [])
	if typeof(raw_ids) == TYPE_ARRAY:
		for value in raw_ids:
			var id = str(value)
			if id != "" and not net_ids.has(id):
				net_ids.append(id)
	var single_id = str(message.get("net_id", ""))
	if single_id != "" and not net_ids.has(single_id):
		net_ids.append(single_id)
	if net_ids.empty():
		return
	var pending_reliable = snapshot_manager.build_battle_entity_resync_payload(net_ids)
	if typeof(pending_reliable) != TYPE_DICTIONARY or pending_reliable.empty():
		return
	var snapshot = {}
	if snapshot_manager.has_method("get_last_snapshot_message"):
		snapshot = snapshot_manager.get_last_snapshot_message()
	if typeof(snapshot) != TYPE_DICTIONARY or snapshot.empty():
		if snapshot_manager.has_method("force_fresh_snapshot_message"):
			snapshot = snapshot_manager.force_fresh_snapshot_message()
		elif snapshot_manager.has_method("build_snapshot"):
			snapshot = snapshot_manager.build_snapshot()
	if typeof(snapshot) != TYPE_DICTIONARY or snapshot.empty():
		snapshot = {
			"phase": "B12_delayed_death_sync",
			"tick": 0,
			"scene_instance_id": _current_scene_instance_id(),
			"time_msec": OS.get_ticks_msec(),
			"server_time_msec": OS.get_ticks_msec(),
			"removed": [],
			"events": []
		}
	var reliable_msg = _make_battle_reliable_events_message(snapshot, pending_reliable)
	if _battle_reliable_events_empty(reliable_msg):
		return
	_send_p2p_json(from_steam_id, reliable_msg, true)


func _reset_game_start_sync_state() -> void:
	_client_game_start_status_requested = 0
	_host_unconfirmed_game_start_by_peer.clear()
	_host_game_start_recovery_sent_msec.clear()
	_host_game_start_recovery_attempts_by_peer.clear()
	_host_pending_battle_catchup_by_peer.clear()
	_client_game_start_commit_for_scene_recovery.clear()
	_client_game_scene_ready_wait_since_msec = 0
	_client_game_scene_recovery_reload_count = 0
	_client_game_scene_recovery_exhausted_logged = false
	_pending_client_game_scene_ready_start_id = 0
	_sent_client_game_scene_ready_start_id = 0
	_host_difficulty_intercept_selection_id = 0
	_pending_host_game_start = {}
	_host_game_start_ack_by_steam_id.clear()
	_host_game_start_ready_by_steam_id.clear()
	_pending_client_game_start_commit = {}
	_pending_client_game_start_apply_msec = 0
	_pending_client_game_start_deferred_commit = {}
	_pending_client_game_start_deferred_call_queued = false
	_client_game_start_prepare_msec = 0
	_host_current_battle_start_id = 0
	_host_current_battle_start_kind = ""
	_host_current_retry_context_key = ""
	_host_battle_start_fence_until_msec = 0
	_host_retry_terminal_suppress_until_msec = 0
	_host_retry_terminal_suppress_scene_id = 0
	_host_retry_battle_send_min_until_msec = 0
	_host_retry_battle_send_deadline_msec = 0
	_host_retry_battle_send_old_scene_id = 0
	_host_retry_battle_send_started_msec = 0
	_host_retry_battle_send_fresh_after_msec = 0
	_host_retry_battle_send_require_fresh_snapshot = false
	_host_retry_first_snapshot_pending_start_id = 0
	_host_retry_first_snapshot_accepted_start_id = 0
	_host_retry_battle_send_last_block_log_msec = 0
	_client_expected_battle_start_id = 0
	_client_expected_battle_start_kind = ""
	_client_expected_retry_context_key = ""
	_client_battle_start_fence_until_msec = 0
	_client_active_battle_start_id = 0
	_client_active_battle_start_kind = ""
	_client_active_retry_context_key = ""
	_pending_client_game_scene_ready_requires_new_scene = false
	_pending_client_game_scene_ready_old_scene_id = 0


func _clear_retry_wave_sync_state(_reason: String = "") -> void:
	_retry_wave_ready_by_steam_id.clear()
	_retry_wave_ready_context_key = ""
	_retry_wave_local_waiting_context_key = ""
	_retry_wave_last_state_broadcast_msec = 0
	_retry_wave_starting_context_key = ""
	_retry_wave_last_started_context_key = ""
	_retry_wave_host_context_key = ""
	_retry_wave_ending_context_key = ""
	_retry_wave_auto_context_key = ""
	_retry_wave_auto_deadline_msec = 0
	_retry_wave_client_state.clear()
	_retry_wave_last_choice_send_msec = 0
	_retry_wave_pending_end_context_key = ""
	_retry_wave_end_applied_context_key = ""


func _clear_client_retry_wave_waiting_latch(_reason: String = "") -> void:
	if _retry_wave_local_waiting_context_key == "":
		return
	_retry_wave_local_waiting_context_key = ""


func _should_drop_stale_retry_battle_packet(message: Dictionary) -> bool:
	if _is_game_host():
		return false
	var msg_type = str(message.get("msg_type", ""))
	var now = OS.get_ticks_msec()
	var expected_start_id = int(_client_expected_battle_start_id)
	var packet_start_id = _extract_battle_start_id(message)
	if expected_start_id > 0:
		if packet_start_id > 0 and packet_start_id != expected_start_id:
			return true
		if packet_start_id <= 0 and now < _client_battle_start_fence_until_msec:
			return true
		var expected_context = str(_client_expected_retry_context_key)
		var packet_context = str(message.get("battle_retry_context_key", ""))
		if expected_context != "" and packet_context != "" and packet_context != expected_context:
			return true
	return false


func _poll_retry_wave_intercept() -> void:
	if not _has_active_online_session() or not _is_in_game_scene():
		_retry_wave_intercept_scene_id = 0
		_retry_wave_intercept_node_id = 0
		_retry_wave_intercept_button_id = 0
		_retry_wave_intercept_cancel_button_id = 0
		_retry_wave_intercept_ok_button_id = 0
		return
	var retry_wave = _get_retry_wave_node()
	if not _is_live_node(retry_wave):
		_retry_wave_intercept_node_id = 0
		_retry_wave_intercept_button_id = 0
		_retry_wave_intercept_cancel_button_id = 0
		_retry_wave_intercept_ok_button_id = 0
		return

	var confirm_button = _get_retry_wave_confirm_button(retry_wave)
	var cancel_button = _get_retry_wave_cancel_button(retry_wave)
	var ok_button = _get_retry_wave_ok_button(retry_wave)
	var scene = get_tree().current_scene
	var scene_id = scene.get_instance_id() if _is_live_node(scene) else 0
	var retry_id = retry_wave.get_instance_id()
	var confirm_id = confirm_button.get_instance_id() if _is_live_node(confirm_button) else 0
	var cancel_id = cancel_button.get_instance_id() if _is_live_node(cancel_button) else 0
	var ok_id = ok_button.get_instance_id() if _is_live_node(ok_button) else 0
	var same_nodes = scene_id == _retry_wave_intercept_scene_id and retry_id == _retry_wave_intercept_node_id and confirm_id == _retry_wave_intercept_button_id and cancel_id == _retry_wave_intercept_cancel_button_id and ok_id == _retry_wave_intercept_ok_button_id

	if not same_nodes:
		_retry_wave_intercept_scene_id = scene_id
		_retry_wave_intercept_node_id = retry_id
		_retry_wave_intercept_button_id = confirm_id
		_retry_wave_intercept_cancel_button_id = cancel_id
		_retry_wave_intercept_ok_button_id = ok_id
		if _is_live_node(confirm_button):
			if confirm_button.is_connected("pressed", retry_wave, "_on_ConfirmButton_pressed"):
				confirm_button.disconnect("pressed", retry_wave, "_on_ConfirmButton_pressed")
			if not confirm_button.is_connected("pressed", self, "_on_online_retry_wave_confirm_pressed"):
				confirm_button.connect("pressed", self, "_on_online_retry_wave_confirm_pressed")
		if _is_live_node(cancel_button):
			if cancel_button.is_connected("pressed", retry_wave, "_on_CancelButton_pressed"):
				cancel_button.disconnect("pressed", retry_wave, "_on_CancelButton_pressed")
			if not cancel_button.is_connected("pressed", self, "_on_online_retry_wave_cancel_pressed"):
				cancel_button.connect("pressed", self, "_on_online_retry_wave_cancel_pressed")
		if _is_live_node(ok_button):
			if ok_button.is_connected("pressed", retry_wave, "_on_CancelButton_pressed"):
				ok_button.disconnect("pressed", retry_wave, "_on_CancelButton_pressed")
			if not ok_button.is_connected("pressed", self, "_on_online_retry_wave_cancel_pressed"):
				ok_button.connect("pressed", self, "_on_online_retry_wave_cancel_pressed")

	_apply_retry_wave_policy_to_visible_node(retry_wave, bool(ProgressData.settings.retry_wave))
	_poll_retry_wave_waiting_visual(retry_wave)


func _on_online_retry_wave_confirm_pressed() -> void:
	var retry_wave = _get_retry_wave_node()
	if not _is_live_node(retry_wave):
		return
	if not _has_active_online_session():
		_call_vanilla_retry_wave_confirm(retry_wave)
		return
	if not _is_retry_wave_visible(retry_wave):
		return
	var local_context_key = _get_retry_wave_network_context_key()
	if local_context_key == "":
		return
	if not bool(ProgressData.settings.retry_wave) or _is_retry_wave_commit_locked() or _retry_wave_ending_context_key == local_context_key:
		return
	var context_key = local_context_key
	if not _is_game_host():
		context_key = _get_retry_wave_best_client_context_key(local_context_key)
	if _is_game_host():
		_mark_retry_wave_ready(_get_retry_wave_self_id(), context_key, "host_local")
		_update_retry_wave_waiting_visual(retry_wave, true, _get_retry_wave_ready_count(), _get_retry_wave_expected_ids().size())
		_broadcast_retry_wave_state(true)
		_try_start_retry_wave_if_all_ready()
		return
	_retry_wave_local_waiting_context_key = context_key
	_set_retry_wave_confirm_locked(retry_wave, true)
	_update_retry_wave_waiting_visual(retry_wave, true, 1, max(1, RunData.get_player_count()))
	_send_client_retry_wave_choice(context_key, false)


func _send_client_retry_wave_choice(context_key: String, decline: bool) -> void:
	_retry_wave_last_choice_send_msec = OS.get_ticks_msec()
	var context_wave = _get_retry_wave_context_wave(context_key)
	var context_retries = _get_retry_wave_context_retries(context_key)
	var msg = {
		"msg_type": "retry_wave_decline" if decline else "retry_wave_confirm",
		"context_key": context_key,
		"local_context_key": _get_retry_wave_network_context_key(),
		"current_wave": context_wave if context_wave != -999999 else int(RunData.current_wave),
		"retries": context_retries if context_retries != -999999 else int(RunData.retries),
		"client_msec": OS.get_ticks_msec()
	}
	send_menu_message_to_host(msg)


func apply_host_retry_wave_setting(enabled: bool) -> void:
	if _is_game_host():
		return
	if not _client_retry_wave_setting_override_active:
		_client_retry_wave_setting_before_override = bool(ProgressData.settings.retry_wave)
		_client_retry_wave_setting_override_active = true
	ProgressData.settings.retry_wave = enabled
	var retry_wave = _get_retry_wave_node()
	if _is_live_node(retry_wave):
		_apply_retry_wave_policy_to_visible_node(retry_wave, enabled)


func _restore_client_retry_wave_setting_override() -> void:
	if not _client_retry_wave_setting_override_active:
		return
	ProgressData.settings.retry_wave = _client_retry_wave_setting_before_override
	_client_retry_wave_setting_override_active = false
	_client_retry_wave_setting_before_override = false


func _apply_retry_wave_policy_to_visible_node(retry_wave: Node, enabled: bool) -> void:
	if not _is_live_node(retry_wave):
		return
	var retry_container = retry_wave.get_node_or_null("Menu/Retry_WaveContainer")
	if not _is_live_node(retry_container):
		retry_container = retry_wave.find_node("Retry_WaveContainer", true, false)
	var ok_button = _get_retry_wave_ok_button(retry_wave)
	var changed = false
	if _is_live_node(retry_container) and retry_container is CanvasItem:
		changed = changed or bool(retry_container.visible) != enabled
		retry_container.visible = enabled
	if _is_live_node(ok_button) and ok_button is CanvasItem:
		changed = changed or bool(ok_button.visible) != (not enabled)
		ok_button.visible = not enabled
	if not changed or not _is_retry_wave_visible(retry_wave):
		return
	if enabled:
		var confirm_button = _get_retry_wave_confirm_button(retry_wave)
		if _is_live_node(confirm_button) and confirm_button is Control and not bool(confirm_button.get("disabled")):
			confirm_button.call_deferred("grab_focus")
	elif _is_live_node(ok_button) and ok_button is Control:
		ok_button.call_deferred("grab_focus")


func _on_online_retry_wave_cancel_pressed() -> void:
	var retry_wave = _get_retry_wave_node()
	if not _is_live_node(retry_wave):
		return
	if not _has_active_online_session():
		_call_vanilla_retry_wave_cancel(retry_wave)
		return
	if not _is_retry_wave_visible(retry_wave):
		return
	if _is_retry_wave_commit_locked():
		return
	var local_context_key = _get_retry_wave_network_context_key()
	if local_context_key == "":
		return
	var context_key = local_context_key
	if not _is_game_host():
		context_key = _get_retry_wave_best_client_context_key(local_context_key)
	_set_retry_wave_all_buttons_locked(retry_wave, true)
	if _is_game_host():
		_start_synced_retry_wave_end(context_key, "host_local_decline")
		return
	_retry_wave_ending_context_key = context_key
	_send_client_retry_wave_choice(context_key, true)


func _host_can_receive_retry_wave_choice() -> bool:
	if not _is_game_host() or not _is_in_game_scene():
		return false
	var retry_wave = _get_retry_wave_node()
	var main = get_tree().current_scene
	# UI animation/cleanup can finish at different times on the two machines.
	return _is_retry_wave_visible(retry_wave) or (_is_live_node(main) and bool(main.get("_is_wave_failed")))


func _handle_retry_wave_decline_from_client(from_steam_id: String, message: Dictionary) -> void:
	if not _is_game_host():
		return
	if not _host_can_receive_retry_wave_choice():
		return
	_ensure_host_coop_slot_for_remote(from_steam_id)
	var local_context_key = _get_retry_wave_network_context_key()
	if local_context_key == "":
		return
	var client_context_key = str(message.get("context_key", ""))
	# context_key is the Host-issued retry generation. The client's local RunData.retries
	# can legitimately be stale after joining/continuing, so never reject a valid choice
	# because of the redundant client-side counters.
	if client_context_key != local_context_key:
		return
	_start_synced_retry_wave_end(local_context_key, "client_decline:" + from_steam_id)


func _start_synced_retry_wave_end(context_key: String, reason: String = "") -> void:
	if not _is_game_host() or context_key == "":
		return
	if _retry_wave_ending_context_key == context_key:
		return

	# A decline wins while the retry restart is still in its prepare/ack phase. Once
	# RunData has already been reset for the retry commit, returning to EndRun would
	# display corrupted/empty run results, so a packet arriving that late is ignored.
	if not _pending_host_game_start.empty() and str(_pending_host_game_start.get("start_kind", "")) == "retry_wave":
		if bool(_pending_host_game_start.get("retry_run_data_reset_done", false)):
			return
		_pending_host_game_start = {}
		_host_game_start_ack_by_steam_id.clear()
		_host_game_start_ready_by_steam_id.clear()
		_retry_wave_starting_context_key = ""

	_retry_wave_ending_context_key = context_key
	_retry_wave_pending_end_context_key = context_key
	_retry_wave_auto_deadline_msec = 0

	var msg = {
		"msg_type": "retry_wave_end",
		"battle_start_id": int(_host_current_battle_start_id),
		"context_key": context_key,
		"current_wave": int(RunData.current_wave),
		"retries": int(RunData.retries),
		"reason": reason
	}
	for id_value in _get_retry_wave_expected_ids():
		var steam_id = str(id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		_send_p2p_json(steam_id, msg, true)
	call_deferred("_apply_synced_retry_wave_end", context_key)


func _handle_retry_wave_end_from_host(message: Dictionary) -> void:
	if _is_game_host() or not _is_in_game_scene() or _is_stale_retry_wave_control(message):
		return
	var context_key = str(message.get("context_key", ""))
	if context_key == "":
		return
	if _retry_wave_host_context_key != "" and context_key != _retry_wave_host_context_key:
		return
	var host_wave = _get_retry_wave_context_wave(context_key)
	var host_retries = _get_retry_wave_context_retries(context_key)
	if host_wave != -999999:
		RunData.current_wave = host_wave
	if host_retries != -999999:
		RunData.retries = host_retries
	_retry_wave_ending_context_key = context_key
	_retry_wave_pending_end_context_key = context_key
	_retry_wave_auto_deadline_msec = 0
	call_deferred("_apply_synced_retry_wave_end", context_key)


func _apply_synced_retry_wave_end(context_key: String) -> void:
	if context_key == "" or context_key != _retry_wave_pending_end_context_key:
		return
	var retry_wave = _get_retry_wave_node()
	if not _is_live_node(retry_wave) or not _is_retry_wave_visible(retry_wave):
		return
	if _retry_wave_end_applied_context_key == context_key:
		return
	_retry_wave_end_applied_context_key = context_key
	_reset_game_start_sync_state()
	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null and menu_sync.has_method("_end_game_start_guard"):
		menu_sync._end_game_start_guard("retry_wave_declined")
	_set_retry_wave_all_buttons_locked(retry_wave, true)
	if _is_game_host():
		# Host death preserves a retryable checkpoint. An explicit No ends it.
		ProgressData.reset_and_save_new_run_state()
	_call_vanilla_retry_wave_cancel(retry_wave)


func _set_retry_wave_all_buttons_locked(retry_wave: Node, locked: bool) -> void:
	for button in [_get_retry_wave_confirm_button(retry_wave), _get_retry_wave_cancel_button(retry_wave), _get_retry_wave_ok_button(retry_wave)]:
		if not _is_live_node(button):
			continue
		button.set("disabled", locked)


func _handle_retry_wave_confirm_from_client(from_steam_id: String, message: Dictionary) -> void:
	if not _is_game_host():
		return
	if not _host_can_receive_retry_wave_choice():
		return
	_ensure_host_coop_slot_for_remote(from_steam_id)
	var client_context_key = str(message.get("context_key", ""))
	var local_context_key = _get_retry_wave_network_context_key()
	if local_context_key == "":
		return
	# The Host context is authoritative. A client may still carry a retry count from
	# another local/continued run; accepting an exact context prevents the 1/2 deadlock.
	if client_context_key != local_context_key:
		return
	_mark_retry_wave_ready(from_steam_id, local_context_key, "client")
	_broadcast_retry_wave_state(true)
	_try_start_retry_wave_if_all_ready()


func _handle_retry_wave_state_from_host(message: Dictionary) -> void:
	if not _is_in_game_scene() or _is_stale_retry_wave_control(message):
		return
	if message.has("retry_wave_enabled"):
		apply_host_retry_wave_setting(bool(message.get("retry_wave_enabled", false)))
	var context_key = str(message.get("context_key", ""))
	if context_key == "":
		return
	_retry_wave_host_context_key = context_key
	_retry_wave_client_state = message.duplicate(true)
	var remaining_msec = int(message.get("auto_retry_remaining_msec", -1))
	_retry_wave_auto_context_key = context_key if remaining_msec >= 0 else ""
	_retry_wave_auto_deadline_msec = OS.get_ticks_msec() + remaining_msec if remaining_msec >= 0 else 0
	if bool(message.get("ending", false)):
		_handle_retry_wave_end_from_host(message)
		return
	var host_wave = _get_retry_wave_context_wave(context_key)
	var host_retries = _get_retry_wave_context_retries(context_key)
	if host_wave != -999999:
		RunData.current_wave = host_wave
	if host_retries != -999999:
		RunData.retries = host_retries
	var retry_wave = _get_retry_wave_node()
	if not _is_live_node(retry_wave):
		return
	var ready_ids = message.get("ready_ids", [])
	var self_ready = _retry_wave_contexts_exact(_retry_wave_local_waiting_context_key, context_key)
	if typeof(ready_ids) == TYPE_ARRAY:
		self_ready = self_ready or ready_ids.has(_get_retry_wave_self_id())
	var ready_count = int(message.get("ready_count", 0))
	var total_count = int(message.get("total_count", max(1, RunData.get_player_count())))
	var starting = bool(message.get("starting", false))
	if _retry_wave_contexts_exact(_retry_wave_ending_context_key, context_key):
		_set_retry_wave_all_buttons_locked(retry_wave, true)
		return
	if self_ready or starting:
		_set_retry_wave_confirm_locked(retry_wave, true)
	else:
		_set_retry_wave_confirm_locked(retry_wave, false)
		_ensure_retry_wave_confirm_focus(retry_wave)
	_update_retry_wave_waiting_visual(retry_wave, self_ready, ready_count, total_count)


func _is_stale_retry_wave_control(message: Dictionary) -> bool:
	var context_key = str(message.get("context_key", ""))
	if bool(_retry_wave_client_state.get("committed", false)) and context_key == str(_retry_wave_client_state.get("context_key", "")):
		return true
	var packet_start_id = int(message.get("battle_start_id", 0))
	return packet_start_id > 0 and _client_active_battle_start_id > packet_start_id


func _mark_retry_wave_ready(steam_id: String, context_key: String, reason: String) -> void:
	if steam_id == "":
		steam_id = "local"
	if _retry_wave_ready_context_key != context_key:
		_retry_wave_ready_by_steam_id.clear()
		_retry_wave_ready_context_key = context_key
	_retry_wave_ready_by_steam_id[steam_id] = OS.get_ticks_msec()
	var retry_wave = _get_retry_wave_node()
	if _is_live_node(retry_wave) and steam_id == _get_retry_wave_self_id():
		_set_retry_wave_confirm_locked(retry_wave, true)


func _try_start_retry_wave_if_all_ready(allow_unconfirmed: bool = false) -> void:
	if not _is_game_host():
		return
	if not bool(ProgressData.settings.retry_wave) or not _is_retry_wave_visible(_get_retry_wave_node()):
		return
	if not _pending_host_game_start.empty():
		return
	var context_key = _get_retry_wave_network_context_key()
	if context_key == "" or _retry_wave_ending_context_key == context_key:
		return
	if not allow_unconfirmed and _retry_wave_ready_context_key != context_key:
		return
	if _retry_wave_last_started_context_key == context_key:
		return
	var expected_ids = _get_retry_wave_expected_ids()
	if expected_ids.empty():
		return
	for steam_id_value in expected_ids:
		var steam_id = str(steam_id_value)
		if steam_id == "":
			continue
		if not allow_unconfirmed and not _retry_wave_ready_by_steam_id.has(steam_id):
			return
	_retry_wave_last_started_context_key = context_key
	_start_synced_retry_wave_restart(context_key, expected_ids)


func _start_synced_retry_wave_restart(context_key: String, expected_ids: Array) -> void:
	var remote_ids = []
	var heartbeat = get_parent().get_node_or_null("BrotatoOnlineNetworkHeartbeat")
	for id_value in expected_ids:
		var steam_id = str(id_value)
		if steam_id == "" or steam_id == _get_retry_wave_self_id() or remote_ids.has(steam_id):
			continue
		# Keep offline owners' slots, but do not wait for their scene-ready ACKs.
		if not _connection_by_peer_key.has(steam_id):
			continue
		if heartbeat != null and heartbeat.has_method("is_peer_disconnected") and bool(heartbeat.is_peer_disconnected(steam_id)):
			continue
		remote_ids.append(steam_id)
	_pending_host_game_start_id += 1
	var start_id = _pending_host_game_start_id
	var now = OS.get_ticks_msec()
	_host_retry_terminal_suppress_until_msec = now + HOST_RETRY_TERMINAL_SUPPRESS_MSEC
	var suppress_scene = get_tree().current_scene
	_host_retry_terminal_suppress_scene_id = suppress_scene.get_instance_id() if _is_live_node(suppress_scene) else 0
	_host_battle_start_fence_until_msec = now + BATTLE_START_GENERATION_FENCE_MSEC
	_retry_wave_starting_context_key = context_key
	_pending_host_game_start = {
		"start_id": start_id,
		"start_kind": "retry_wave",
		"stage": "waiting_ack",
		"difficulty": _get_current_difficulty_value(),
		"host_prepare_msec": now,
		"run_config": {},
		"remote_ids": remote_ids,
		"retry_context_key": context_key,
		"retry_run_data_reset_done": false,
		"ack_deadline_msec": now + GAME_START_ACK_TIMEOUT_MSEC,
		"force_deadline_msec": now + GAME_START_MAX_WAIT_MSEC,
		"host_enter_msec": 0
	}
	_host_game_start_ack_by_steam_id.clear()
	_host_game_start_ready_by_steam_id.clear()
	_notify_menu_sync_game_start_guard(start_id, "host_retry_wave_prepare")
	_broadcast_retry_wave_state(true)
	if remote_ids.empty():
		_commit_host_game_start("no_remote_retry_wave")
		return
	var prepare = {
		"msg_type": "game_start_prepare",
		"start_id": start_id,
		"start_kind": "retry_wave",
		"difficulty": _get_current_difficulty_value(),
		"host_prepare_msec": now,
		"scene_path": MenuData.game_scene,
		"run_config": {},
		"force_scene_reload": true,
		"retry_context_key": context_key
	}
	for steam_id_value in remote_ids:
		var steam_id = str(steam_id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		_send_p2p_json(steam_id, prepare, true)


func _prepare_retry_wave_run_config_for_commit() -> Dictionary:
	if _pending_host_game_start.empty():
		return {}
	if not bool(_pending_host_game_start.get("retry_run_data_reset_done", false)):
		RunData.reset_to_start_wave_state()
		RunData.retries += 1
		_pending_host_game_start["retry_run_data_reset_done"] = true
	var config = _build_game_start_run_config(_get_current_difficulty_value())
	config["full_player_run_data_authoritative"] = true
	config["run_config_source"] = "retry_wave"
	config["current_wave"] = int(RunData.current_wave)
	config["retries"] = int(RunData.retries)
	config["retry_context_key"] = str(_pending_host_game_start.get("retry_context_key", ""))
	config["retry_start_id"] = int(_pending_host_game_start.get("start_id", 0))
	_copy_current_host_wave_schedule_into_run_config(config)
	return config


func _execute_host_retry_wave_scene_restart(start_id: int, run_config: Dictionary) -> void:
	var old_scene = get_tree().current_scene
	var old_scene_id = old_scene.get_instance_id() if _is_live_node(old_scene) else 0
	_begin_host_retry_battle_send_warmup(start_id, old_scene_id, "host_retry_wave_scene_restart")
	_reset_battle_transient_caches_for_scene_restart("host_retry_wave")
	_clear_retry_wave_sync_state("host_retry_execute")
	var err = get_tree().change_scene(MenuData.game_scene)
	if err != OK:
		_host_retry_battle_send_min_until_msec = 0
		_host_retry_battle_send_deadline_msec = 0
		_host_retry_battle_send_old_scene_id = 0
		_host_retry_battle_send_started_msec = 0
		_host_retry_battle_send_fresh_after_msec = 0
		_host_retry_battle_send_require_fresh_snapshot = false
		_host_retry_first_snapshot_pending_start_id = 0
		_host_retry_first_snapshot_accepted_start_id = 0
		_host_retry_battle_send_last_block_log_msec = 0


func _broadcast_retry_wave_state(force: bool = false) -> void:
	if not _is_game_host() or not _session_active:
		return
	var now = OS.get_ticks_msec()
	if not force and now - _retry_wave_last_state_broadcast_msec < RETRY_WAVE_STATE_BROADCAST_INTERVAL_MSEC:
		return
	_retry_wave_last_state_broadcast_msec = now
	var context_key = _retry_wave_ready_context_key
	if _retry_wave_ending_context_key != "":
		context_key = _retry_wave_ending_context_key
	if context_key == "":
		context_key = _get_retry_wave_network_context_key()
	var expected_ids = _get_retry_wave_expected_ids()
	var ready_ids = _retry_wave_ready_by_steam_id.keys()
	var starting = not _pending_host_game_start.empty() and str(_pending_host_game_start.get("start_kind", "")) == "retry_wave"
	var ending = _retry_wave_ending_context_key == context_key and context_key != ""
	var remaining_msec = -1
	if not starting and not ending and _retry_wave_auto_context_key == context_key and _retry_wave_auto_deadline_msec > 0:
		remaining_msec = max(0, _retry_wave_auto_deadline_msec - now)
	var msg = {
		"msg_type": "retry_wave_state",
		"battle_start_id": int(_host_current_battle_start_id),
		"context_key": context_key,
		"ready_count": _get_retry_wave_ready_count(),
		"total_count": expected_ids.size(),
		"ready_ids": ready_ids,
		"starting": starting,
		"ending": ending,
		"auto_retry_remaining_msec": remaining_msec,
		"retry_wave_enabled": bool(ProgressData.settings.retry_wave)
	}
	for id_value in expected_ids:
		var steam_id = str(id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		_send_p2p_json(steam_id, msg, true)


func _poll_retry_wave_waiting_visual(retry_wave: Node) -> void:
	if not _is_retry_wave_visible(retry_wave):
		return
	var context_key = _get_retry_wave_network_context_key()
	if context_key == "":
		return
	if _retry_wave_pending_end_context_key != "":
		_apply_synced_retry_wave_end(_retry_wave_pending_end_context_key)
		return
	if not _is_game_host():
		_poll_client_retry_wave_choice()
		if _retry_wave_ending_context_key == context_key:
			_set_retry_wave_all_buttons_locked(retry_wave, true)
			_update_retry_wave_waiting_visual(retry_wave, false, int(_retry_wave_client_state.get("ready_count", 0)), int(_retry_wave_client_state.get("total_count", max(1, RunData.get_player_count()))))
			return
	if not bool(ProgressData.settings.retry_wave):
		if _is_game_host():
			_broadcast_retry_wave_state(false)
		return
	if _is_game_host():
		if not _pending_host_game_start.empty():
			_set_retry_wave_confirm_locked(retry_wave, true)
			_update_retry_wave_waiting_visual(retry_wave, _retry_wave_ready_by_steam_id.has(_get_retry_wave_self_id()), _get_retry_wave_ready_count(), _get_retry_wave_expected_ids().size())
			_broadcast_retry_wave_state(false)
			return
		if _retry_wave_auto_context_key != context_key:
			_retry_wave_auto_context_key = context_key
			_retry_wave_auto_deadline_msec = OS.get_ticks_msec() + RETRY_WAVE_AUTO_RETRY_MSEC
		if _retry_wave_ready_context_key != context_key:
			_retry_wave_ready_context_key = context_key
			_retry_wave_ready_by_steam_id.clear()
		var self_ready = _retry_wave_ready_by_steam_id.has(_get_retry_wave_self_id())
		_set_retry_wave_confirm_locked(retry_wave, self_ready or not _pending_host_game_start.empty())
		_update_retry_wave_waiting_visual(retry_wave, self_ready, _get_retry_wave_ready_count(), _get_retry_wave_expected_ids().size())
		if not self_ready:
			_ensure_retry_wave_confirm_focus(retry_wave)
		# Also carries the Host-authoritative retry_wave_enabled setting. Broadcasting
		# while the prompt is open repairs any client that missed the earlier run config.
		_broadcast_retry_wave_state(false)
		# Re-evaluate after a kick as well as after a new confirmation.
		_try_start_retry_wave_if_all_ready()
		if _pending_host_game_start.empty() and OS.get_ticks_msec() >= _retry_wave_auto_deadline_msec:
			# Drain this frame's incoming choices before committing the timeout.
			call_deferred("_try_start_retry_wave_after_timeout", context_key, retry_wave.get_instance_id())
	else:
		var self_ready = _retry_wave_contexts_exact(_retry_wave_local_waiting_context_key, context_key)
		var state = _retry_wave_client_state if str(_retry_wave_client_state.get("context_key", "")) == context_key else {}
		var ready_ids = state.get("ready_ids", [])
		if typeof(ready_ids) == TYPE_ARRAY:
			self_ready = self_ready or ready_ids.has(_get_retry_wave_self_id())
		_set_retry_wave_confirm_locked(retry_wave, self_ready or bool(state.get("starting", false)))
		_update_retry_wave_waiting_visual(retry_wave, self_ready, int(state.get("ready_count", 0)), int(state.get("total_count", max(1, RunData.get_player_count()))))
		if not self_ready:
			_ensure_retry_wave_confirm_focus(retry_wave)


func _try_start_retry_wave_after_timeout(context_key: String, retry_node_id: int) -> void:
	var retry_wave = _get_retry_wave_node()
	if not _session_active or not _is_game_host() or not _is_live_node(retry_wave):
		return
	if retry_wave.get_instance_id() != retry_node_id or context_key != _retry_wave_auto_context_key:
		return
	if _retry_wave_auto_deadline_msec <= 0 or OS.get_ticks_msec() < _retry_wave_auto_deadline_msec:
		return
	_try_start_retry_wave_if_all_ready(true)


func _poll_client_retry_wave_choice() -> void:
	if _is_retry_wave_commit_locked() or _retry_wave_pending_end_context_key != "":
		return
	if OS.get_ticks_msec() - _retry_wave_last_choice_send_msec < RETRY_WAVE_CHOICE_RESEND_MSEC:
		return
	var context_key = _get_retry_wave_best_client_context_key(_get_retry_wave_network_context_key())
	if _retry_wave_contexts_same_wave(_retry_wave_ending_context_key, context_key):
		_retry_wave_ending_context_key = context_key
		_send_client_retry_wave_choice(context_key, true)
	elif _retry_wave_contexts_same_wave(_retry_wave_local_waiting_context_key, context_key):
		_retry_wave_local_waiting_context_key = context_key
		var ready_ids = _retry_wave_client_state.get("ready_ids", [])
		if typeof(ready_ids) != TYPE_ARRAY or not ready_ids.has(_get_retry_wave_self_id()):
			_send_client_retry_wave_choice(context_key, false)


func _is_retry_wave_commit_locked() -> bool:
	if _is_game_host():
		return bool(_pending_host_game_start.get("retry_run_data_reset_done", false))
	return bool(_retry_wave_client_state.get("committed", false)) and str(_retry_wave_client_state.get("context_key", "")) == _get_retry_wave_network_context_key()


func _update_retry_wave_waiting_visual(retry_wave: Node, local_waiting: bool, ready_count: int, total_count: int) -> void:
	var label = retry_wave.get_node_or_null("Menu/Retry_WaveContainer/Label_number_retry")
	if not _is_live_node(label):
		label = retry_wave.find_node("Label_number_retry", true, false)
	if not _is_live_node(label):
		return
	var base = ""
	if Text != null and Text.has_method("text"):
		base = Text.text("RETRY_NUMBER", [str(RunData.retries)])
	if base == "":
		base = _ui_text("retry_number") % [int(RunData.retries)]
	var wait_text = _ui_text("retry_waiting") % [ready_count, max(1, total_count)]
	if local_waiting:
		wait_text += "\n" + _ui_text("retry_ready")
	var context_key = _get_retry_wave_network_context_key()
	var starting = not _pending_host_game_start.empty() if _is_game_host() else bool(_retry_wave_client_state.get("starting", false))
	if _retry_wave_ending_context_key == context_key:
		wait_text += "\n" + _ui_text("retry_ending")
	elif starting or _is_retry_wave_commit_locked():
		wait_text += "\n" + _ui_text("retry_starting")
	elif _retry_wave_auto_context_key == context_key and _retry_wave_auto_deadline_msec > 0:
		var seconds_left = int(ceil(float(max(0, _retry_wave_auto_deadline_msec - OS.get_ticks_msec())) / 1000.0))
		wait_text += "\n" + (_ui_text("retry_auto_countdown") % [seconds_left])
	label.text = base + "\n" + wait_text


func _set_retry_wave_confirm_locked(retry_wave: Node, locked: bool) -> void:
	var button = _get_retry_wave_confirm_button(retry_wave)
	if not _is_live_node(button):
		return
	var was_locked = bool(button.get("disabled"))
	button.set("disabled", locked)
	var cancel_button = _get_retry_wave_cancel_button(retry_wave)
	if _is_live_node(cancel_button):
		# Yes only locks Yes. A player may still veto during voting/prepare, but
		# cannot reverse the decision after RunData has been reset for commit.
		var ending = _retry_wave_contexts_exact(_retry_wave_ending_context_key, _get_retry_wave_network_context_key())
		cancel_button.set("disabled", ending or _is_retry_wave_commit_locked())
		if locked and not was_locked and not bool(cancel_button.get("disabled")) and _is_retry_wave_visible(retry_wave):
			var focus_owner = _get_gui_focus_owner_safe(button)
			if _safe_node_contains(retry_wave, focus_owner):
				cancel_button.call_deferred("grab_focus")
	if locked:
		retry_wave.set("confirm_button_pressed", true)
	else:
		# Vanilla RetryWave uses this latch to avoid double-confirm. When the same
		# wave fails again, carrying the old latch forward makes the client unable
		# to press Continue/Retry even though the button is visible.
		retry_wave.set("confirm_button_pressed", false)


func _ensure_retry_wave_confirm_focus(retry_wave: Node) -> void:
	if not _is_retry_wave_visible(retry_wave):
		return
	var button = _get_retry_wave_confirm_button(retry_wave)
	if not _is_live_node(button) or not (button is Control):
		return
	if bool(button.get("disabled")):
		return
	button.focus_mode = Control.FOCUS_ALL

	# Godot 3.x does not expose focus ownership on SceneTree. Calling
	# get_tree().get_focus_owner() crashes the client on the RetryWave screen.
	var focus_owner = _get_gui_focus_owner_safe(button)
	if _safe_node_contains(retry_wave, focus_owner):
		return

	# This function is polled while the RetryWave is visible; throttle the deferred
	# focus request so a missing/stale focus owner cannot produce per-frame churn.
	var now = OS.get_ticks_msec()
	var last_focus_msec = 0
	if retry_wave.has_meta("brotato_online_retry_focus_last_msec"):
		last_focus_msec = int(retry_wave.get_meta("brotato_online_retry_focus_last_msec"))
	if now - last_focus_msec < 300:
		return
	retry_wave.set_meta("brotato_online_retry_focus_last_msec", now)
	button.call_deferred("grab_focus")


func _call_vanilla_retry_wave_confirm(retry_wave: Node) -> void:
	if _is_live_node(retry_wave) and retry_wave.has_method("_on_ConfirmButton_pressed"):
		retry_wave._on_ConfirmButton_pressed()


func _call_vanilla_retry_wave_cancel(retry_wave: Node) -> void:
	if _is_live_node(retry_wave) and retry_wave.has_method("_on_CancelButton_pressed"):
		retry_wave._on_CancelButton_pressed()


func _get_retry_wave_node() -> Node:
	var scene = get_tree().current_scene
	if not _is_live_node(scene):
		return null
	var retry_wave = scene.get_node_or_null("UI/RetryWave")
	if _is_live_node(retry_wave):
		return retry_wave
	return scene.find_node("RetryWave", true, false)


func _get_retry_wave_confirm_button(retry_wave: Node) -> Node:
	if not _is_live_node(retry_wave):
		return null
	var button = retry_wave.get_node_or_null("Menu/Retry_WaveContainer/ConfirmButton")
	if _is_live_node(button):
		return button
	return retry_wave.find_node("ConfirmButton", true, false)


func _get_retry_wave_cancel_button(retry_wave: Node) -> Node:
	if not _is_live_node(retry_wave):
		return null
	var button = retry_wave.get_node_or_null("Menu/Retry_WaveContainer/CancelButton")
	if _is_live_node(button):
		return button
	return retry_wave.find_node("CancelButton", true, false)


func _get_retry_wave_ok_button(retry_wave: Node) -> Node:
	if not _is_live_node(retry_wave):
		return null
	var button = retry_wave.get_node_or_null("Menu/OkButton")
	if _is_live_node(button):
		return button
	return retry_wave.find_node("OkButton", true, false)


func _is_retry_wave_visible(retry_wave: Node) -> bool:
	if not _is_live_node(retry_wave):
		return false
	if retry_wave is CanvasItem:
		return retry_wave.visible and retry_wave.is_visible_in_tree()
	return true


func _get_retry_wave_network_context_key() -> String:
	if not _is_in_game_scene():
		return ""
	return str(int(RunData.current_wave)) + ":" + str(int(RunData.retries))


func _get_retry_wave_best_client_context_key(local_context_key: String) -> String:
	if _retry_wave_contexts_same_wave(_retry_wave_host_context_key, local_context_key):
		return _retry_wave_host_context_key
	return local_context_key


func _get_retry_wave_context_wave(context_key: String) -> int:
	if context_key == "":
		return -999999
	var parts = context_key.split(":")
	if parts.size() <= 0:
		return -999999
	var wave_str = str(parts[0])
	if not wave_str.is_valid_integer():
		return -999999
	return int(wave_str)


func _get_retry_wave_context_retries(context_key: String) -> int:
	if context_key == "":
		return -999999
	var parts = context_key.split(":")
	if parts.size() < 2:
		return -999999
	var retries_str = str(parts[1])
	if not retries_str.is_valid_integer():
		return -999999
	return int(retries_str)


func _retry_wave_contexts_exact(a: String, b: String) -> bool:
	return a != "" and b != "" and a == b


func _retry_wave_contexts_same_wave(a: String, b: String) -> bool:
	var wave_a = _get_retry_wave_context_wave(a)
	var wave_b = _get_retry_wave_context_wave(b)
	return wave_a != -999999 and wave_a == wave_b


func _get_retry_wave_self_id() -> String:
	if _self_steam_id != "" and _self_steam_id != "0":
		return _self_steam_id
	return "local"


func _get_retry_wave_expected_ids() -> Array:
	var expected = []
	var self_id = _get_retry_wave_self_id()
	if self_id != "":
		expected.append(self_id)
	if _lobby_id != 0:
		_refresh_lobby_members()
	for peer_key_value in _get_remote_ids_for_host_sync():
		var steam_id = str(peer_key_value)
		if steam_id == "" or steam_id == _self_steam_id or expected.has(steam_id):
			continue
		expected.append(steam_id)
	return expected


func _get_retry_wave_ready_count() -> int:
	var expected = _get_retry_wave_expected_ids()
	var count = 0
	for id_value in expected:
		if _retry_wave_ready_by_steam_id.has(str(id_value)):
			count += 1
	return count


func _reset_battle_transient_caches_for_scene_restart(reason: String) -> void:
	_last_battle_snapshot_send_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()
	var state_snapshot = _get_state_snapshot_manager()
	if state_snapshot != null and state_snapshot.has_method("_on_left_game_scene"):
		state_snapshot._on_left_game_scene()
	var replica = _get_battle_replica_manager()
	if replica != null and replica.has_method("_clear_all"):
		replica._clear_all(reason)


func _host_retry_first_snapshot_needs_gate() -> bool:
	if not _is_game_host():
		return false
	if str(_host_current_battle_start_kind) == "":
		return false
	var start_id = int(_host_current_battle_start_id)
	if start_id <= 0:
		return false
	return int(_host_retry_first_snapshot_accepted_start_id) != start_id


func _ensure_host_retry_first_snapshot_gate_armed(start_id: int, reason: String, arm_warmup: bool = false, old_scene_id: int = 0) -> bool:
	if not _is_game_host() or start_id <= 0:
		return false
	if int(_host_retry_first_snapshot_accepted_start_id) == start_id:
		return false
	var now = OS.get_ticks_msec()
	var changed = false
	if int(_host_retry_first_snapshot_pending_start_id) != start_id:
		_host_retry_first_snapshot_pending_start_id = start_id
		_host_retry_first_snapshot_accepted_start_id = 0
		_host_retry_battle_send_started_msec = now
		_host_retry_battle_send_fresh_after_msec = now
		_host_retry_battle_send_last_block_log_msec = 0
		changed = true
	if not bool(_host_retry_battle_send_require_fresh_snapshot):
		_host_retry_battle_send_require_fresh_snapshot = true
		changed = true
	if int(_host_retry_battle_send_started_msec) <= 0:
		_host_retry_battle_send_started_msec = now
		changed = true
	if int(_host_retry_battle_send_fresh_after_msec) <= 0:
		_host_retry_battle_send_fresh_after_msec = now
		changed = true
	if arm_warmup:
		_host_retry_battle_send_min_until_msec = now + HOST_RETRY_BATTLE_SEND_WARMUP_MSEC
		_host_retry_battle_send_deadline_msec = now + HOST_RETRY_BATTLE_SEND_MAX_WAIT_MSEC
		_host_retry_battle_send_old_scene_id = old_scene_id
		_last_battle_snapshot_send_msec = now
		changed = true
	if changed:
		_last_battle_snapshot_sent_tick_by_steam_id.clear()
		_last_battle_reliable_sent_key_by_steam_id.clear()
		_last_battle_terminal_state_key_by_steam_id.clear()
		_last_battle_terminal_state_msec_by_steam_id.clear()
	return changed


func _begin_host_retry_battle_send_warmup(start_id: int, old_scene_id: int, reason: String) -> void:
	var now = OS.get_ticks_msec()
	_host_retry_battle_send_min_until_msec = now + HOST_RETRY_BATTLE_SEND_WARMUP_MSEC
	_host_retry_battle_send_deadline_msec = now + HOST_RETRY_BATTLE_SEND_MAX_WAIT_MSEC
	_host_retry_battle_send_old_scene_id = old_scene_id
	_host_retry_battle_send_started_msec = now
	_host_retry_battle_send_fresh_after_msec = now
	_host_retry_battle_send_require_fresh_snapshot = true
	_host_retry_first_snapshot_pending_start_id = start_id
	_host_retry_first_snapshot_accepted_start_id = 0
	_host_retry_battle_send_last_block_log_msec = 0
	_last_battle_snapshot_send_msec = now
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()


func _is_host_retry_battle_send_warmup_blocked() -> bool:
	if not _is_game_host():
		return false
	var now = OS.get_ticks_msec()
	if _host_retry_battle_send_min_until_msec <= 0 and _host_retry_battle_send_deadline_msec <= 0:
		return false
	var current_scene = get_tree().current_scene
	var current_scene_id = current_scene.get_instance_id() if _is_live_node(current_scene) else 0
	if now < _host_retry_battle_send_min_until_msec:
		return true
	if _host_retry_battle_send_old_scene_id > 0 and current_scene_id == _host_retry_battle_send_old_scene_id and now < _host_retry_battle_send_deadline_msec:
		return true
	if _host_retry_battle_send_min_until_msec > 0 or _host_retry_battle_send_deadline_msec > 0:
		_host_retry_battle_send_fresh_after_msec = now
		_host_retry_battle_send_require_fresh_snapshot = true
	_host_retry_battle_send_min_until_msec = 0
	_host_retry_battle_send_deadline_msec = 0
	_host_retry_battle_send_old_scene_id = 0
	_last_battle_snapshot_send_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()
	return false


func _current_scene_instance_id() -> int:
	var scene = get_tree().current_scene
	return scene.get_instance_id() if _is_live_node(scene) else 0


func _host_snapshot_scene_instance_id(snapshot: Dictionary) -> int:
	if typeof(snapshot) != TYPE_DICTIONARY:
		return 0
	if snapshot.has("scene_instance_id"):
		return int(snapshot.get("scene_instance_id", 0))
	if snapshot.has("sid"):
		return int(snapshot.get("sid", 0))
	return 0


func _host_retry_snapshot_has_alive_players(snapshot: Dictionary) -> bool:
	var players = snapshot.get("players", [])
	if typeof(players) != TYPE_ARRAY:
		return false
	var expected_count = max(1, int(RunData.get_player_count()))
	if players.size() < expected_count:
		return false
	var checked = 0
	for p in players:
		if typeof(p) != TYPE_DICTIONARY:
			continue
		checked += 1
		var removal = _get_player_removal_manager()
		if removal != null and removal.is_player_removed(int(p.get("player_index", checked - 1))):
			continue
		if bool(p.get("dead", false)):
			return false
		if int(p.get("health", -1)) <= 0:
			return false
	return checked >= expected_count


func _host_retry_log_first_snapshot_block(reason: String, snapshot: Dictionary) -> void:
	var now = OS.get_ticks_msec()
	if now - _host_retry_battle_send_last_block_log_msec < HOST_RETRY_FIRST_SNAPSHOT_BLOCK_LOG_MSEC:
		return
	_host_retry_battle_send_last_block_log_msec = now
	var wave_state = snapshot.get("wave_timer_state", {}) if typeof(snapshot) == TYPE_DICTIONARY else {}
	var players = snapshot.get("players", []) if typeof(snapshot) == TYPE_DICTIONARY else []
	var snapshot_time = int(snapshot.get("time_msec", snapshot.get("server_time_msec", 0))) if typeof(snapshot) == TYPE_DICTIONARY else 0
	var snapshot_tick = int(snapshot.get("tick", 0)) if typeof(snapshot) == TYPE_DICTIONARY else 0
	var wave_left = wave_state.get("time_left", -1) if typeof(wave_state) == TYPE_DICTIONARY else -1
	var wave_running = wave_state.get("running", false) if typeof(wave_state) == TYPE_DICTIONARY else false
	print("[BO_SYNC][first_snapshot_block] reason=" + str(reason)
		+ " kind=" + str(_host_current_battle_start_kind)
		+ " start_id=" + str(_host_current_battle_start_id)
		+ " tick=" + str(snapshot_tick)
		+ " snap_time=" + str(snapshot_time)
		+ " wave_left=" + str(wave_left)
		+ " running=" + str(wave_running)
		+ " players=" + str(_safe_array_size(players))
		+ " scene=" + str(_host_snapshot_scene_instance_id(snapshot))
		+ " current_scene=" + str(_current_scene_instance_id()))


func _host_retry_first_snapshot_gate_pending() -> bool:
	if str(_host_current_battle_start_kind) == "":
		return false
	if _host_retry_battle_send_require_fresh_snapshot:
		return true
	return _host_retry_first_snapshot_pending_start_id > 0 and _host_retry_first_snapshot_pending_start_id == int(_host_current_battle_start_id)


func _host_retry_snapshot_scene_enter_msec(snapshot: Dictionary) -> int:
	if typeof(snapshot) != TYPE_DICTIONARY:
		return 0
	if snapshot.has("scene_enter_msec"):
		return int(snapshot.get("scene_enter_msec", 0))
	if snapshot.has("sem"):
		return int(snapshot.get("sem", 0))
	return 0


func _host_first_snapshot_wave_timer_ready(snapshot: Dictionary) -> bool:
	if typeof(snapshot) != TYPE_DICTIONARY:
		return false
	var wave_state = snapshot.get("wave_timer_state", {})
	if typeof(wave_state) != TYPE_DICTIONARY or wave_state.empty():
		return false
	var snapshot_wave = int(snapshot.get("wave", wave_state.get("wave", -9999)))
	var local_wave = int(RunData.current_wave)
	if snapshot_wave != local_wave:
		return false
	var time_left = float(wave_state.get("time_left", -1.0))
	return _safe_bool(wave_state.get("running", false)) and time_left > HOST_FIRST_BATTLE_SNAPSHOT_MIN_TIME_LEFT_SEC


func _host_retry_allow_first_fresh_snapshot(snapshot: Dictionary) -> bool:
	if not _is_game_host():
		return true
	if not _host_retry_first_snapshot_needs_gate():
		return true
	if not _host_retry_first_snapshot_gate_pending():
		_ensure_host_retry_first_snapshot_gate_armed(int(_host_current_battle_start_id), "allow_missing_gate", false, 0)
	if typeof(snapshot) != TYPE_DICTIONARY or snapshot.empty():
		_host_retry_log_first_snapshot_block("empty_snapshot", snapshot)
		return false
	var current_scene_id = _current_scene_instance_id()
	var snapshot_scene_id = _host_snapshot_scene_instance_id(snapshot)
	if snapshot_scene_id <= 0 or snapshot_scene_id != current_scene_id:
		_host_retry_log_first_snapshot_block("scene_mismatch_or_unstamped", snapshot)
		return false
	var scene_enter_msec = _host_retry_snapshot_scene_enter_msec(snapshot)
	if scene_enter_msec <= 0 or (_host_retry_battle_send_started_msec > 0 and scene_enter_msec < _host_retry_battle_send_started_msec):
		_host_retry_log_first_snapshot_block("scene_not_registered_after_start", snapshot)
		return false
	var snapshot_time = int(snapshot.get("time_msec", snapshot.get("server_time_msec", 0)))
	if _host_retry_battle_send_fresh_after_msec > 0 and snapshot_time < _host_retry_battle_send_fresh_after_msec:
		_host_retry_log_first_snapshot_block("cached_before_warmup_release", snapshot)
		return false
	if not _host_retry_snapshot_has_alive_players(snapshot):
		_host_retry_log_first_snapshot_block("players_not_alive_after_start", snapshot)
		return false
	if not _host_first_snapshot_wave_timer_ready(snapshot):
		_host_retry_log_first_snapshot_block("wave_timer_not_over_1s", snapshot)
		return false
	_host_retry_battle_send_require_fresh_snapshot = false
	_host_retry_first_snapshot_pending_start_id = 0
	_host_retry_first_snapshot_accepted_start_id = int(_host_current_battle_start_id)
	_host_retry_battle_send_last_block_log_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()
	return true


func _is_host_main_terminal_or_retry_state() -> bool:
	if not _is_game_host() or not _is_in_game_scene():
		return false
	var main = get_tree().current_scene
	if not _is_live_node(main):
		return false
	if bool(main.get("_cleaning_up")) or bool(main.get("_is_wave_failed")) or bool(main.get("_is_run_lost")) or bool(main.get("_is_run_won")):
		return true
	var retry_wave = main.get("_retry_wave")
	if _is_live_node(retry_wave) and retry_wave is CanvasItem and retry_wave.visible:
		return true
	var retry_node = main.get_node_or_null("UI/RetryWave")
	if _is_live_node(retry_node) and retry_node is CanvasItem and retry_node.visible:
		return true
	return false


func _poll_host_difficulty_start_intercept() -> void:
	if not _is_game_host() or not _session_active:
		return
	if not _is_in_difficulty_selection_scene():
		_host_difficulty_intercept_selection_id = 0
		return
	if not _pending_host_game_start.empty():
		return

	var selection = get_tree().current_scene
	if not _is_live_node(selection) or not selection.has_method("_get_inventories"):
		return

	var selection_id = selection.get_instance_id()
	if _host_difficulty_intercept_selection_id == selection_id:
		return
	_host_difficulty_intercept_selection_id = selection_id

	var inventories = selection._get_inventories()
	if typeof(inventories) != TYPE_ARRAY:
		return

	for inv_index in range(inventories.size()):
		var inventory = inventories[inv_index]
		if not _is_live_node(inventory):
			continue
		if inventory.is_connected("element_pressed", selection, "_on_element_pressed"):
			inventory.disconnect("element_pressed", selection, "_on_element_pressed")
		if not inventory.is_connected("element_pressed", self, "_on_host_difficulty_element_pressed"):
			inventory.connect("element_pressed", self, "_on_host_difficulty_element_pressed", [selection, inv_index])



func _on_host_difficulty_element_pressed(element, selection: Node, inventory_index: int) -> void:
	# Inventory.element_pressed emits only (element). The bound args below are (selection, inv_index),
	# so this handler receives exactly 3 arguments: element, selection, inventory_index.
	var inventory_player_index = int(inventory_index)
	if not _is_game_host() or not _session_active:
		_call_vanilla_difficulty_start(selection, element, inventory_player_index)
		return
	if not _is_live_node(selection) or not _is_live_node(element):
		return
	if not _pending_host_game_start.empty():
		return

	var difficulty_value = _get_difficulty_value_from_element(element)
	if difficulty_value < 0:
		return

	_pending_host_game_start_id += 1
	var start_id = _pending_host_game_start_id
	var now = OS.get_ticks_msec()
	var run_config = _build_game_start_run_config(difficulty_value, true)
	run_config["run_config_source"] = "difficulty_start"
	run_config["game_start_id"] = start_id
	var remote_ids = _get_remote_ids_for_host_sync()

	_pending_host_game_start = {
		"start_id": start_id,
		"start_kind": "difficulty",
		"stage": "waiting_ack",
		"difficulty": difficulty_value,
		"selection": selection,
		"element": element,
		"inventory_player_index": inventory_player_index,
		"inventory_index": inventory_index,
		"host_prepare_msec": now,
		"run_config": run_config,
		"remote_ids": remote_ids,
		"ack_deadline_msec": now + GAME_START_ACK_TIMEOUT_MSEC,
		"force_deadline_msec": now + GAME_START_MAX_WAIT_MSEC,
		"host_enter_msec": 0
	}
	_host_game_start_ack_by_steam_id.clear()
	_host_game_start_ready_by_steam_id.clear()
	_notify_menu_sync_game_start_guard(start_id, "host_difficulty_prepare")

	if remote_ids.empty():
		_commit_host_game_start("no_remote")
		return

	var prepare = {
		"msg_type": "game_start_prepare",
		"start_id": start_id,
		"difficulty": difficulty_value,
		"host_prepare_msec": now,
		"scene_path": MenuData.game_scene,
		"run_config": run_config
	}
	for steam_id_value in remote_ids:
		var steam_id = str(steam_id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		_send_p2p_json(steam_id, prepare, true)



func has_pending_synced_shop_game_start() -> bool:
	return not _pending_host_game_start.empty() and str(_pending_host_game_start.get("start_kind", "")) == "shop"


func request_synced_shop_game_start(shop, player_index: int, run_config: Dictionary = {}) -> bool:
	if not _is_game_host() or not _session_active:
		return false
	if not _is_live_node(shop):
		return false
	if not _pending_host_game_start.empty():
		return false

	var difficulty_value = _get_current_difficulty_value()
	var start_run_config = {}
	if typeof(run_config) == TYPE_DICTIONARY:
		start_run_config = run_config.duplicate(true)
	if start_run_config.empty():
		start_run_config = _build_game_start_run_config(difficulty_value)
	elif should_force_full_item_list_for_next_scene_sync() and not bool(start_run_config.get("full_item_list_for_scene_sync", false)):
		# MenuSync may have built this shop-start config before SteamLobby knew a fresh
		# client needed a held-item baseline. Rebuild with forced compact items.
		start_run_config = _build_game_start_run_config(difficulty_value, false, true)
	if start_run_config.has("current_difficulty"):
		difficulty_value = int(start_run_config.get("current_difficulty", difficulty_value))
	else:
		start_run_config["current_difficulty"] = difficulty_value
	start_run_config["player_count"] = int(RunData.get_player_count())
	start_run_config["play_mode"] = int(RunData.play_mode)
	start_run_config["is_coop_run"] = bool(RunData.is_coop_run)
	start_run_config["is_endless_run"] = bool(RunData.is_endless_run)
	start_run_config["endless_mode_toggled"] = bool(ProgressData.settings.endless_mode_toggled)
	_augment_run_config_with_host_zone(start_run_config)
	_copy_current_host_wave_schedule_into_run_config(start_run_config)

	_pending_host_game_start_id += 1
	var start_id = _pending_host_game_start_id
	var now = OS.get_ticks_msec()
	var remote_ids = _get_remote_ids_for_host_sync()

	start_run_config["game_start_id"] = start_id
	_pending_host_game_start = {
		"start_id": start_id,
		"start_kind": "shop",
		"stage": "waiting_ack",
		"difficulty": difficulty_value,
		"shop": shop,
		"shop_player_index": player_index,
		"host_prepare_msec": now,
		"run_config": start_run_config,
		"remote_ids": remote_ids,
		"ack_deadline_msec": now + GAME_START_ACK_TIMEOUT_MSEC,
		"force_deadline_msec": now + GAME_START_MAX_WAIT_MSEC,
		"host_enter_msec": 0
	}
	_host_game_start_ack_by_steam_id.clear()
	_host_game_start_ready_by_steam_id.clear()
	_notify_menu_sync_game_start_guard(start_id, "host_shop_prepare")

	if remote_ids.empty():
		_commit_host_game_start("no_remote_shop")
		return true

	var prepare = {
		"msg_type": "game_start_prepare",
		"start_id": start_id,
		"start_kind": "shop",
		"difficulty": difficulty_value,
		"host_prepare_msec": now,
		"scene_path": MenuData.game_scene,
		"run_config": start_run_config
	}
	for steam_id_value in remote_ids:
		var steam_id = str(steam_id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		_send_p2p_json(steam_id, prepare, true)

	return true


func _get_current_difficulty_value() -> int:
	var value = RunData.get("current_difficulty")
	if value == null:
		value = RunData.get("current_danger")
	if value == null:
		return 0
	return int(value)


func _build_game_start_run_config(difficulty_value: int, generate_difficulty_schedule: bool = false, force_full_held_items: bool = false) -> Dictionary:
	var run_config = {}
	var menu_sync = _get_menu_sync_manager()
	if not force_full_held_items:
		force_full_held_items = should_force_full_item_list_for_next_scene_sync()
	if menu_sync != null and menu_sync.has_method("build_menu_scene_state"):
		var state = menu_sync.build_menu_scene_state(false, true, force_full_held_items)
		if typeof(state) == TYPE_DICTIONARY:
			run_config = state.get("run_config", {})
	if typeof(run_config) != TYPE_DICTIONARY:
		run_config = {}
	run_config = run_config.duplicate(true)
	run_config["current_difficulty"] = difficulty_value
	run_config["player_count"] = int(RunData.get_player_count())
	run_config["play_mode"] = int(RunData.play_mode)
	run_config["is_coop_run"] = bool(RunData.is_coop_run)
	run_config["is_endless_run"] = bool(RunData.is_endless_run)
	run_config["endless_mode_toggled"] = bool(ProgressData.settings.endless_mode_toggled)
	run_config["retry_wave_enabled"] = bool(ProgressData.settings.retry_wave)
	_augment_run_config_with_host_zone(run_config)
	if generate_difficulty_schedule:
		_generate_host_difficulty_wave_schedule_into_run_config(run_config, difficulty_value)
	else:
		_copy_current_host_wave_schedule_into_run_config(run_config)
	return run_config


func _generate_host_difficulty_wave_schedule_into_run_config(run_config: Dictionary, difficulty_value: int) -> void:
	# Difficulty selection has not called vanilla _on_element_pressed yet, but the
	# future-wave RNG tables must already be in game_start_commit so clients do
	# not regenerate elite/horde and D6+ nightmare warning waves locally.
	RunData.current_difficulty = difficulty_value
	RunData.reset_elites_spawn()
	RunData.reset_events_nightmare()
	RunData.init_elites_spawn()
	RunData.init_events_nightmare()
	# This runs before vanilla difficulty effects are applied to PlayerRunData.
	# Calling init_bosses_spawn() here can therefore miss difficulty 5+'s
	# double_boss effect and lock game_start_commit to a one-boss wave 20.
	RunData.bosses_spawn = RunData.get_bosses_to_spawn(difficulty_value >= 5)
	_copy_current_host_wave_schedule_into_run_config(run_config)


func _copy_current_host_wave_schedule_into_run_config(run_config: Dictionary) -> void:
	run_config["constant_projectile"] = int(RunData.constant_projectile)
	run_config["nb_of_waves"] = int(RunData.nb_of_waves)
	run_config["elites_spawn"] = RunData.elites_spawn.duplicate(true)
	run_config["bosses_spawn"] = RunData.bosses_spawn.duplicate(true)
	run_config["events_spawn"] = RunData.events_spawn.duplicate(true)
	run_config["events_fog_of_war"] = RunData.events_fog_of_war.duplicate(true)
	run_config["events_bullet_hell"] = RunData.events_bullet_hell.duplicate(true)


func _apply_host_wave_schedule_from_run_config(config) -> void:
	if typeof(config) != TYPE_DICTIONARY:
		return
	if config.has("constant_projectile"):
		RunData.constant_projectile = int(config.get("constant_projectile", RunData.constant_projectile))
	if config.has("nb_of_waves"):
		RunData.nb_of_waves = int(config.get("nb_of_waves", RunData.nb_of_waves))
	if config.has("elites_spawn"):
		RunData.elites_spawn = _sanitize_elites_spawn_array(config.get("elites_spawn", []))
	if config.has("bosses_spawn"):
		RunData.bosses_spawn = _duplicate_array_safe(config.get("bosses_spawn", []))
	if config.has("events_spawn"):
		RunData.events_spawn = _sanitize_events_spawn_array(config.get("events_spawn", []))
	if config.has("events_fog_of_war"):
		RunData.events_fog_of_war = _sanitize_int_array(config.get("events_fog_of_war", []))
	if config.has("events_bullet_hell"):
		RunData.events_bullet_hell = _sanitize_int_array(config.get("events_bullet_hell", []))


func _sanitize_elites_spawn_array(value) -> Array:
	var result = []
	if typeof(value) != TYPE_ARRAY:
		return result
	for entry in value:
		if typeof(entry) != TYPE_ARRAY or entry.size() < 3:
			continue
		var elite_id = entry[2]
		match typeof(elite_id):
			TYPE_STRING:
				elite_id = Keys.generate_hash(str(elite_id)) if str(elite_id) != "" else Keys.empty_hash
			TYPE_REAL:
				elite_id = int(elite_id)
			TYPE_INT:
				elite_id = int(elite_id)
			_:
				elite_id = Keys.empty_hash
		result.push_back([int(entry[0]), int(entry[1]), elite_id])
	return result


func _sanitize_events_spawn_array(value) -> Array:
	var result = []
	if typeof(value) != TYPE_ARRAY:
		return result
	for entry in value:
		if typeof(entry) != TYPE_ARRAY or entry.size() < 2:
			continue
		result.push_back([int(entry[0]), str(entry[1])])
	return result


func _sanitize_int_array(value) -> Array:
	var result = []
	if typeof(value) != TYPE_ARRAY:
		return result
	for entry in value:
		result.push_back(int(entry))
	return result


func _duplicate_array_safe(value) -> Array:
	if typeof(value) == TYPE_ARRAY:
		return value.duplicate(true)
	return []


func _handle_game_start_prepare_from_host(message: Dictionary) -> void:
	var incoming_start_id = int(message.get("start_id", 0))
	if incoming_start_id <= 0 or incoming_start_id < _client_expected_battle_start_id or incoming_start_id <= _client_active_battle_start_id:
		return
	if incoming_start_id == _client_expected_battle_start_id and (not _pending_client_game_start_commit.empty() or not _pending_client_game_start_deferred_commit.empty() or _pending_client_game_scene_ready_start_id == incoming_start_id):
		return
	_stop_client_hello_retry("game_start_prepare")
	_apply_host_zone_sync_for_client(message, "game_start_prepare")
	_online_flow_started = true
	_online_flow_left_since_msec = 0
	var start_id = int(message.get("start_id", 0))
	var start_kind = str(message.get("start_kind", "difficulty"))
	var retry_context_key = str(message.get("retry_context_key", ""))
	var client_recv_msec = OS.get_ticks_msec()
	_arm_client_battle_generation_fence(start_id, start_kind, retry_context_key, "prepare")
	_client_game_start_prepare_msec = client_recv_msec
	_last_client_game_start_commit_id = start_id
	_client_ignore_stale_menu_until_msec = client_recv_msec + CLIENT_STALE_MENU_GUARD_MSEC
	_notify_menu_sync_game_start_guard(start_id, "client_prepare")
	var host_prepare_msec = int(message.get("host_prepare_msec", 0))
	var ack = {
		"msg_type": "game_start_time_ack",
		"start_id": start_id,
		"difficulty": int(message.get("difficulty", -1)),
		"host_prepare_msec": host_prepare_msec,
		"client_recv_msec": client_recv_msec,
		"client_send_msec": OS.get_ticks_msec(),
		"client_time_delta_msec": client_recv_msec - host_prepare_msec
	}
	send_menu_message_to_host(ack)


func _handle_game_start_time_ack(from_steam_id: String, message: Dictionary) -> void:
	if _pending_host_game_start.empty():
		return
	var start_id = int(message.get("start_id", 0))
	if start_id != int(_pending_host_game_start.get("start_id", -1)):
		return
	var ack = message.duplicate(true)
	ack["host_ack_msec"] = OS.get_ticks_msec()
	_host_game_start_ack_by_steam_id[from_steam_id] = ack


func _handle_client_game_scene_ready(from_steam_id: String, message: Dictionary) -> void:
	var start_id = int(message.get("start_id", 0))
	var commit = _host_unconfirmed_game_start_by_peer.get(from_steam_id, {})
	if start_id <= 0 or start_id != int(commit.get("start_id", -1)):
		return
	_host_unconfirmed_game_start_by_peer.erase(from_steam_id)
	_host_game_start_recovery_sent_msec.erase(from_steam_id)
	_host_game_start_recovery_attempts_by_peer.erase(from_steam_id)
	_host_game_start_ready_by_steam_id[from_steam_id] = start_id
	if start_id != int(_pending_host_game_start.get("start_id", -1)) and start_id == _host_current_battle_start_id:
		# The host may already be fighting after its scene-ready timeout. Late clients
		# need existing birth-only enemies too, not just future spawn events.
		_host_pending_battle_catchup_by_peer[from_steam_id] = {
			"start_id": start_id,
			"reliable_queued": false,
			"next_retry_msec": 0
		}


func _add_game_start_heartbeat(peer: String, heartbeat: Dictionary) -> void:
	if _is_game_host():
		if _host_unconfirmed_game_start_by_peer.has(peer):
			heartbeat["check_game_start"] = _host_unconfirmed_game_start_by_peer[peer].start_id
	elif _client_game_start_status_requested > 0 and _client_game_start_status_requested == _client_expected_battle_start_id:
		var start_id = _client_game_start_status_requested
		if _sent_client_game_scene_ready_start_id == start_id and _client_active_battle_start_id == start_id and _is_in_game_scene():
			heartbeat["ready_game_start"] = start_id
		elif int(_client_game_start_commit_for_scene_recovery.get("start_id", 0)) == start_id:
			heartbeat["loading_game_start"] = start_id
		_client_game_start_status_requested = 0


func _receive_game_start_heartbeat(peer: String, heartbeat: Dictionary) -> void:
	if not _is_game_host():
		if peer == _get_game_host_steam_id():
			_client_game_start_status_requested = int(heartbeat.get("check_game_start", 0))
		return
	var connection = _connection_by_peer_key.get(peer, {})
	if connection.empty() or not _seen_client_hello_by_steam_id.has(peer):
		return
	var pending_id = int(_host_unconfirmed_game_start_by_peer.get(peer, {}).get("start_id", 0))
	var ready = pending_id > 0 and int(heartbeat.get("ready_game_start", 0)) == pending_id
	var loading = pending_id > 0 and int(heartbeat.get("loading_game_start", 0)) == pending_id
	if ready:
		_handle_client_game_scene_ready(peer, {"start_id": pending_id})
	elif loading:
		_host_game_start_recovery_sent_msec[peer] = OS.get_ticks_msec()
	if connection.erase("phase_recovery_pending") and not (loading or ready):
		_mark_full_item_list_scene_sync_required(peer, "session_recovery")
		_send_host_phase_setup_to_client(peer, true)
		_send_selection_state_to_client(peer, true)


func _send_host_game_start_commit(peer: String, commit: Dictionary) -> bool:
	var accepted = _send_p2p_json(peer, commit, true)
	# A queued commit has not reached the transport. Start its grace period after the queue drains.
	var queued = accepted and _has_pending_p2p_send_for_target_channel(peer, P2P_CHANNEL_MENU)
	_host_game_start_recovery_sent_msec[peer] = -1 if queued else OS.get_ticks_msec()
	if accepted and bool(commit.get("run_config", {}).get("full_item_list_for_scene_sync", false)):
		_clear_full_item_list_scene_sync_requirement_for_client(peer)
	return accepted


func _poll_host_game_start_recovery() -> void:
	if not _is_game_host() or not _has_active_online_session():
		return
	var pending_id = int(_pending_host_game_start.get("start_id", 0))
	if pending_id <= 0 and (not _is_in_game_scene() or _is_host_main_terminal_or_retry_state()):
		return
	var current_id = pending_id if pending_id > 0 else _host_current_battle_start_id
	var now = OS.get_ticks_msec()
	for peer in _host_unconfirmed_game_start_by_peer.keys():
		var commit = _host_unconfirmed_game_start_by_peer[peer]
		if int(commit.get("start_id", 0)) != current_id:
			_host_unconfirmed_game_start_by_peer.erase(peer)
			_host_game_start_recovery_sent_msec.erase(peer)
			_host_game_start_recovery_attempts_by_peer.erase(peer)
			continue
		if not _connection_by_peer_key.has(peer) or _connection_by_peer_key[peer].has("phase_recovery_pending"):
			continue
		var sent_msec = int(_host_game_start_recovery_sent_msec.get(peer, 0))
		if sent_msec < 0:
			if not _has_pending_p2p_send_for_target_channel(peer, P2P_CHANNEL_MENU):
				_host_game_start_recovery_sent_msec[peer] = now
			continue
		var attempts = int(_host_game_start_recovery_attempts_by_peer.get(peer, 0))
		var grace = GAME_START_READY_TIMEOUT_MSEC + max(0, int(commit.get("rtt_msec", 0)))
		var interval = int(min(GAME_START_RECOVERY_MAX_INTERVAL_MSEC, grace * pow(2.0, float(attempts))))
		if now - sent_msec < interval:
			continue
		# Do not enqueue another large start config while a menu command is queued.
		if _has_pending_p2p_send_for_target_channel(peer, _get_p2p_channel_for_message_type("game_start_commit")):
			continue
		if _send_host_game_start_commit(peer, commit):
			_host_game_start_recovery_attempts_by_peer[peer] = min(attempts + 1, 4)
	if pending_id > 0 or _is_host_retry_battle_send_warmup_blocked():
		return
	for peer in _host_pending_battle_catchup_by_peer.keys():
		var catchup = _host_pending_battle_catchup_by_peer[peer]
		if typeof(catchup) != TYPE_DICTIONARY or int(catchup.get("start_id", 0)) != current_id:
			_host_pending_battle_catchup_by_peer.erase(peer)
			continue
		if not _connection_by_peer_key.has(peer) or now < int(catchup.get("next_retry_msec", 0)):
			continue
		catchup["next_retry_msec"] = now + HOST_BATTLE_CATCHUP_RETRY_INTERVAL_MSEC
		if _send_current_battle_catchup(peer, catchup):
			_host_pending_battle_catchup_by_peer.erase(peer)


func _send_current_battle_catchup(peer: String, catchup: Dictionary) -> bool:
	var snapshot_manager = _get_state_snapshot_manager()
	if snapshot_manager == null:
		return false
	var snapshot = snapshot_manager.force_fresh_snapshot_message()
	if snapshot.empty() or not _host_retry_allow_first_fresh_snapshot(snapshot):
		return false
	# Reliable entity births may be chunked/queued. Once the send API accepts the
	# batch, the existing reliable queue owns delivery; do not enqueue duplicates
	# when the following replaceable snapshot cannot be sent yet.
	if not bool(catchup.get("reliable_queued", false)):
		var payload = snapshot_manager.build_battle_entity_resync_payload(snapshot.get("active_entity_ids", []))
		var events = _make_battle_reliable_events_message(snapshot, payload)
		if not _battle_reliable_events_empty(events) and not _send_p2p_json(peer, events, true):
			return false
		catchup["reliable_queued"] = true
	# Always use a fresh latest-only snapshot on a retry; an old snapshot is never
	# useful once the reliable birth batch has already been queued.
	return _send_p2p_json(peer, _make_battle_snapshot_wire_message(snapshot), false)


func _poll_host_game_start_sync() -> void:
	if not _is_game_host() or _pending_host_game_start.empty():
		return
	var stage = str(_pending_host_game_start.get("stage", ""))
	var now = OS.get_ticks_msec()
	if stage == "waiting_ack":
		var remote_ids = _pending_host_game_start.get("remote_ids", [])
		var all_acked = true
		if typeof(remote_ids) == TYPE_ARRAY:
			for id_value in remote_ids:
				var steam_id = str(id_value)
				if steam_id == "" or steam_id == _self_steam_id:
					continue
				if not _host_game_start_ack_by_steam_id.has(steam_id):
					all_acked = false
					break
		if all_acked or now >= int(_pending_host_game_start.get("ack_deadline_msec", 0)):
			_commit_host_game_start("all_acked" if all_acked else "ack_timeout")
	elif stage == "waiting_client_scene_ready":
		var remote_ids_ready = _pending_host_game_start.get("remote_ids", [])
		var all_ready = true
		if typeof(remote_ids_ready) == TYPE_ARRAY:
			for id_value in remote_ids_ready:
				var ready_steam_id = str(id_value)
				if ready_steam_id == "" or ready_steam_id == _self_steam_id:
					continue
				if not _host_game_start_ready_by_steam_id.has(ready_steam_id):
					all_ready = false
					break
		if all_ready or now >= int(_pending_host_game_start.get("ready_deadline_msec", 0)):
			_execute_pending_host_game_start()
	elif stage == "committed":
		if now >= int(_pending_host_game_start.get("host_enter_msec", 0)) or now >= int(_pending_host_game_start.get("force_deadline_msec", 0)):
			_execute_pending_host_game_start()


func _commit_host_game_start(reason: String) -> void:
	if _pending_host_game_start.empty():
		return
	_host_unconfirmed_game_start_by_peer.clear()
	_host_game_start_recovery_sent_msec.clear()
	_host_game_start_recovery_attempts_by_peer.clear()
	_host_pending_battle_catchup_by_peer.clear()
	_notify_menu_sync_game_start_guard(int(_pending_host_game_start.get("start_id", 0)), "host_commit:" + reason)
	var now = OS.get_ticks_msec()
	var host_enter_msec = now + GAME_START_COMMIT_LEAD_MSEC
	var remote_ids_for_gate = _pending_host_game_start.get("remote_ids", [])
	var has_remote_gate = typeof(remote_ids_for_gate) == TYPE_ARRAY and not remote_ids_for_gate.empty()
	if has_remote_gate:
		_pending_host_game_start["stage"] = "waiting_client_scene_ready"
		_pending_host_game_start["ready_deadline_msec"] = now + GAME_START_READY_TIMEOUT_MSEC
	else:
		_pending_host_game_start["stage"] = "committed"
	_pending_host_game_start["host_enter_msec"] = host_enter_msec
	_host_game_start_ready_by_steam_id.clear()

	if str(_pending_host_game_start.get("start_kind", "")) == "retry_wave":
		_pending_host_game_start["run_config"] = _prepare_retry_wave_run_config_for_commit()
		_pending_host_game_start["difficulty"] = _get_current_difficulty_value()

	# Keep one immutable recovery snapshot shared by all per-peer commit envelopes.
	var run_config = _pending_host_game_start.get("run_config", {}).duplicate(true)
	var remote_ids = _pending_host_game_start.get("remote_ids", [])
	if typeof(remote_ids) != TYPE_ARRAY:
		remote_ids = []

	for id_value in remote_ids:
		var steam_id = str(id_value)
		if steam_id == "" or steam_id == _self_steam_id or _host_unconfirmed_game_start_by_peer.has(steam_id):
			continue
		var client_enter_msec = 0
		var offset_est = 0.0
		var rtt = -1
		if _host_game_start_ack_by_steam_id.has(steam_id):
			var ack = _host_game_start_ack_by_steam_id[steam_id]
			var t0 = int(_pending_host_game_start.get("host_prepare_msec", 0))
			var t1 = int(ack.get("client_recv_msec", 0))
			var t2 = int(ack.get("client_send_msec", t1))
			var t3 = int(ack.get("host_ack_msec", now))
			rtt = max(0, t3 - t0)
			offset_est = (float(t1 - t0) + float(t2 - t3)) * 0.5
			client_enter_msec = int(round(float(host_enter_msec) + offset_est))
		var start_kind_for_commit = str(_pending_host_game_start.get("start_kind", "difficulty"))
		var commit = {
			"msg_type": "game_start_commit",
			"wait_host_for_client_scene_ready": has_remote_gate,
			"force_scene_reload": start_kind_for_commit == "retry_wave",
			"start_id": int(_pending_host_game_start.get("start_id", 0)),
			"start_kind": start_kind_for_commit,
			"difficulty": int(_pending_host_game_start.get("difficulty", -1)),
			"scene_path": MenuData.game_scene,
			"run_config": run_config,
			"host_prepare_msec": int(_pending_host_game_start.get("host_prepare_msec", 0)),
			"host_commit_msec": now,
			"host_enter_msec": host_enter_msec,
			"client_enter_msec": client_enter_msec,
			"client_enter_delay_msec": 0 if has_remote_gate else GAME_START_COMMIT_LEAD_MSEC,
			"rtt_msec": rtt,
			"offset_est_msec": offset_est,
			"reason": reason
		}
		_host_unconfirmed_game_start_by_peer[steam_id] = commit
		_host_game_start_recovery_attempts_by_peer[steam_id] = 0
		_send_host_game_start_commit(steam_id, commit)



func _handle_game_start_commit_from_host(message: Dictionary) -> void:
	var incoming_start_id = int(message.get("start_id", 0))
	if incoming_start_id <= 0 or incoming_start_id < _client_expected_battle_start_id or incoming_start_id < _client_active_battle_start_id:
		return
	if incoming_start_id == _sent_client_game_scene_ready_start_id:
		# An ACK may be lost even though the scene loaded. Never reset caches, rearm
		# fences or capture the new scene as the old one on a repeated commit.
		if _is_in_game_scene() and _client_active_battle_start_id == incoming_start_id:
			_send_client_game_scene_ready_ack(incoming_start_id)
		return
	if int(_pending_client_game_start_commit.get("start_id", 0)) == incoming_start_id or int(_pending_client_game_start_deferred_commit.get("start_id", 0)) == incoming_start_id or _pending_client_game_scene_ready_start_id == incoming_start_id:
		return
	_stop_client_hello_retry("game_start_commit")
	_apply_host_zone_sync_for_client(message, "game_start_commit")
	_online_flow_started = true
	_online_flow_left_since_msec = 0
	# Slot/device topology is established while staging the lobby and must stay fixed
	# for the whole run. Do not rebuild it again when every wave enters battle.
	_lock_online_run_slots("client_game_start_commit")
	_sync_slot_manager_lock_flag()

	var now = OS.get_ticks_msec()
	var commit_start_id = int(message.get("start_id", _last_client_game_start_commit_id))
	var commit_start_kind = str(message.get("start_kind", "difficulty"))
	var commit_retry_context_key = str(_safe_dict_get(message.get("run_config", {}), "retry_context_key", message.get("retry_context_key", "")))
	_arm_client_battle_generation_fence(commit_start_id, commit_start_kind, commit_retry_context_key, "commit")
	if commit_start_kind == "retry_wave":
		_retry_wave_client_state = {"context_key": commit_retry_context_key, "starting": true, "committed": true}
		_retry_wave_auto_deadline_msec = 0
		_retry_wave_pending_end_context_key = ""
		_retry_wave_ending_context_key = ""
	var apply_msec = int(message.get("client_enter_msec", 0))
	if bool(message.get("wait_host_for_client_scene_ready", false)):
		apply_msec = now
	elif apply_msec <= 0:
		apply_msec = now + int(message.get("client_enter_delay_msec", 0))
	if not bool(message.get("wait_host_for_client_scene_ready", false)):
		apply_msec -= CLIENT_GAME_START_EARLY_MSEC
	if apply_msec < now:
		apply_msec = now
	_last_client_game_start_commit_id = int(message.get("start_id", _last_client_game_start_commit_id))
	# Keep only the current commit for a bounded local scene-loading retry.
	_client_game_start_commit_for_scene_recovery = message.duplicate(true)
	_client_game_scene_ready_wait_since_msec = 0
	_client_game_scene_recovery_reload_count = 0
	_client_game_scene_recovery_exhausted_logged = false
	_client_ignore_stale_menu_until_msec = now + CLIENT_STALE_MENU_GUARD_MSEC
	_notify_menu_sync_game_start_guard(_last_client_game_start_commit_id, "client_commit")
	_pending_client_game_start_commit = message.duplicate(true)
	_pending_client_game_start_apply_msec = apply_msec


func _poll_client_game_start_commit() -> void:
	if _pending_client_game_start_commit.empty():
		return
	if OS.get_ticks_msec() < _pending_client_game_start_apply_msec:
		return
	var commit = _pending_client_game_start_commit
	_pending_client_game_start_commit = {}
	_pending_client_game_start_apply_msec = 0
	_queue_client_game_start_commit_apply(commit)


func _queue_client_game_start_commit_apply(commit: Dictionary) -> void:
	_pending_client_game_start_deferred_commit = commit.duplicate(true)
	if _pending_client_game_start_deferred_call_queued:
		return
	_pending_client_game_start_deferred_call_queued = true
	call_deferred("_apply_queued_client_game_start_commit")


func _apply_queued_client_game_start_commit() -> void:
	_pending_client_game_start_deferred_call_queued = false
	if _pending_client_game_start_deferred_commit.empty():
		return
	var commit = _pending_client_game_start_deferred_commit
	_pending_client_game_start_deferred_commit = {}
	_apply_client_game_start_commit_now(commit)


func _apply_client_game_start_commit_now(commit: Dictionary, scene_recovery: bool = false) -> void:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("receive_menu_scene_state_from_host"):
		return
	var state = {
		"msg_type": "menu_scene_state",
		"screen": "game",
		"scene_path": str(commit.get("scene_path", MenuData.game_scene)),
		"run_config": commit.get("run_config", {}),
		"force_scene_reload": bool(commit.get("force_scene_reload", false)) or scene_recovery,
		"scene_recovery_reload": scene_recovery,
		"game_start_sync": {
			"mode": str(commit.get("start_kind", "difficulty")) + "_commit",
			"start_id": int(commit.get("start_id", 0)),
			"difficulty": int(commit.get("difficulty", -1)),
			"host_enter_msec": int(commit.get("host_enter_msec", 0)),
			"client_enter_msec": int(commit.get("client_enter_msec", 0)),
			"rtt_msec": int(commit.get("rtt_msec", -1)),
			"offset_est_msec": commit.get("offset_est_msec", 0)
		}
	}
	_apply_host_zone_sync_for_client(state, "client_apply_commit_state")
	_client_last_game_scene_apply_msec = OS.get_ticks_msec()
	var old_scene = get_tree().current_scene
	_pending_client_game_scene_ready_requires_new_scene = bool(state.get("force_scene_reload", false))
	_pending_client_game_scene_ready_old_scene_id = old_scene.get_instance_id() if _is_live_node(old_scene) else 0
	_notify_menu_sync_game_start_guard(int(commit.get("start_id", _last_client_game_start_commit_id)), "client_apply_commit")
	if bool(state.get("force_scene_reload", false)):
		_reset_battle_transient_caches_for_scene_restart("client_scene_recovery" if scene_recovery else "client_force_game_reload")
	# The mirrored slot layout is already authoritative from lobby/selection staging.
	# Re-applying it here emits connected_players_updated during scene creation and can
	# recreate FocusEmulator/input ownership several times in one wave transition.
	menu_sync.receive_menu_scene_state_from_host(state, _self_steam_id, _get_game_host_steam_id())
	_pending_client_game_scene_ready_start_id = int(commit.get("start_id", 0))
	_client_game_scene_ready_wait_since_msec = OS.get_ticks_msec()


func _retry_client_game_scene_if_stuck() -> void:
	var start_id = _pending_client_game_scene_ready_start_id
	if start_id <= 0 or start_id != _client_expected_battle_start_id:
		return
	if _client_game_scene_ready_wait_since_msec <= 0 or OS.get_ticks_msec() - _client_game_scene_ready_wait_since_msec < CLIENT_GAME_SCENE_READY_RECOVERY_MSEC:
		return
	if _client_game_scene_recovery_reload_count >= CLIENT_GAME_SCENE_MAX_RECOVERY_RELOADS:
		if not _client_game_scene_recovery_exhausted_logged:
			_client_game_scene_recovery_exhausted_logged = true
			printerr("[BrotatoOnline] Client scene was not ready after recovery attempts; start_id=" + str(start_id))
		return
	var commit = _client_game_start_commit_for_scene_recovery
	if int(commit.get("start_id", 0)) != start_id:
		return
	_client_game_scene_recovery_reload_count += 1
	_client_game_scene_ready_wait_since_msec = OS.get_ticks_msec()
	print("[BrotatoOnline] Retrying stalled client battle scene start_id=" + str(start_id) + " attempt=" + str(_client_game_scene_recovery_reload_count))
	_apply_client_game_start_commit_now(commit, true)


func _poll_client_game_scene_ready() -> void:
	if _is_game_host() or _pending_client_game_scene_ready_start_id <= 0:
		return
	# A newer Prepare can supersede a partially loaded older scene. Never ACK or
	# retry the older generation after we have learned about a newer start.
	if _pending_client_game_scene_ready_start_id != _client_expected_battle_start_id:
		_pending_client_game_scene_ready_start_id = 0
		_pending_client_game_scene_ready_requires_new_scene = false
		_pending_client_game_scene_ready_old_scene_id = 0
		_client_game_start_commit_for_scene_recovery.clear()
		_client_game_scene_ready_wait_since_msec = 0
		_client_game_scene_recovery_reload_count = 0
		_client_game_scene_recovery_exhausted_logged = false
		return
	if _sent_client_game_scene_ready_start_id == _pending_client_game_scene_ready_start_id:
		_pending_client_game_scene_ready_start_id = 0
		_pending_client_game_scene_ready_requires_new_scene = false
		_pending_client_game_scene_ready_old_scene_id = 0
		_client_game_start_commit_for_scene_recovery.clear()
		_client_game_scene_ready_wait_since_msec = 0
		return
	if not _is_in_game_scene():
		_retry_client_game_scene_if_stuck()
		return
	if _pending_client_game_scene_ready_requires_new_scene:
		var current_scene = get_tree().current_scene
		var current_scene_id = current_scene.get_instance_id() if _is_live_node(current_scene) else 0
		if current_scene_id == _pending_client_game_scene_ready_old_scene_id:
			_retry_client_game_scene_if_stuck()
			return
	var players = get_tree().current_scene.get("_players")
	if typeof(players) != TYPE_ARRAY or players.size() < RunData.get_player_count():
		_retry_client_game_scene_if_stuck()
		return
	for player in players:
		if not _is_live_node(player):
			_retry_client_game_scene_if_stuck()
			return
	_activate_client_battle_generation_for_send(_pending_client_game_scene_ready_start_id, _client_expected_battle_start_kind, _client_expected_retry_context_key, "scene_ready")
	_pending_client_game_scene_ready_requires_new_scene = false
	_pending_client_game_scene_ready_old_scene_id = 0
	var ready_start_id = _pending_client_game_scene_ready_start_id
	_sent_client_game_scene_ready_start_id = ready_start_id
	_pending_client_game_scene_ready_start_id = 0
	_client_game_start_commit_for_scene_recovery.clear()
	_client_game_scene_ready_wait_since_msec = 0
	_client_game_scene_recovery_reload_count = 0
	_client_game_scene_recovery_exhausted_logged = false
	_send_client_game_scene_ready_ack(ready_start_id)


func _send_client_game_scene_ready_ack(start_id: int) -> void:
	var msg = {
		"msg_type": "client_game_scene_ready",
		"start_id": start_id,
		"client_ready_msec": OS.get_ticks_msec(),
		"scene": _current_scene_desc()
	}
	send_menu_message_to_host(msg)


func _execute_pending_host_game_start() -> void:
	if _pending_host_game_start.empty():
		return
	var start_kind = str(_pending_host_game_start.get("start_kind", "difficulty"))
	var selection = _pending_host_game_start.get("selection", null)
	var element = _pending_host_game_start.get("element", null)
	var inventory_player_index = int(_pending_host_game_start.get("inventory_player_index", 0))
	var shop = _pending_host_game_start.get("shop", null)
	var shop_player_index = int(_pending_host_game_start.get("shop_player_index", 0))
	var start_id = int(_pending_host_game_start.get("start_id", 0))
	var difficulty_value = int(_pending_host_game_start.get("difficulty", -1))
	var run_config = _pending_host_game_start.get("run_config", {})
	var retry_context_key = str(_pending_host_game_start.get("retry_context_key", ""))
	if retry_context_key == "" and typeof(run_config) == TYPE_DICTIONARY:
		retry_context_key = str(run_config.get("retry_context_key", ""))
	_activate_host_battle_generation(start_id, start_kind, retry_context_key, "host_execute")
	_notify_menu_sync_game_start_guard(start_id, "host_execute:" + start_kind)
	_pending_host_game_start = {}
	_host_game_start_ack_by_steam_id.clear()
	_lock_online_run_slots("host_game_start_execute:" + start_kind)
	_sync_slot_manager_lock_flag()
	_last_battle_snapshot_send_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	if start_kind == "retry_wave":
		_execute_host_retry_wave_scene_restart(start_id, run_config)
		return
	if start_kind == "shop":
		var menu_sync = _get_menu_sync_manager()
		if menu_sync != null and menu_sync.has_method("execute_synced_shop_game_start"):
			if menu_sync.execute_synced_shop_game_start(shop, shop_player_index):
				return
		if _is_live_node(shop) and shop.has_method("_on_GoButton_pressed"):
			shop._on_GoButton_pressed(shop_player_index)
		else:
			pass
		return
	_call_vanilla_difficulty_start(selection, element, inventory_player_index)
	_apply_host_wave_schedule_from_run_config(run_config)


func _call_vanilla_difficulty_start(selection, element, inventory_player_index: int) -> void:
	if _is_live_node(selection) and _is_live_node(element) and selection.has_method("_on_element_pressed"):
		selection._on_element_pressed(element, inventory_player_index)
	else:
		pass


func _get_difficulty_value_from_element(element) -> int:
	if not _is_live_node(element):
		return -1
	var item = null
	if element.has_method("get"):
		item = element.get("item")
	if item == null:
		return -1
	if item.has_method("get"):
		return int(item.get("value"))
	return -1


func _is_in_difficulty_selection_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	return str(current.filename) == MenuData.difficulty_selection_scene or str(current.filename).find("difficulty_selection") != -1


func _is_live_node(value) -> bool:
	if value == null or typeof(value) != TYPE_OBJECT:
		return false
	return is_instance_valid(value) and value is Node and not value.is_queued_for_deletion()


func _safe_node_contains(parent, child) -> bool:
	if not _is_live_node(parent) or not _is_live_node(child):
		return false
	if not (parent is Node) or not (child is Node):
		return false
	if parent == child:
		return true
	return parent.is_a_parent_of(child)


func _get_gui_focus_owner_safe(anchor: Node = null) -> Node:
	# Prefer Control.get_focus_owner(), matching vanilla FocusEmulator usage.
	# Fall back to Viewport.gui_get_focus_owner() for custom Godot builds.
	if _is_live_node(anchor) and anchor.has_method("get_focus_owner"):
		var owner = anchor.get_focus_owner()
		if _is_live_node(owner) and owner is Node:
			return owner
	var viewport = get_viewport()
	if viewport != null and is_instance_valid(viewport) and viewport.has_method("gui_get_focus_owner"):
		var viewport_owner = viewport.gui_get_focus_owner()
		if _is_live_node(viewport_owner) and viewport_owner is Node:
			return viewport_owner
	return null


func _get_host_terminal_state() -> Dictionary:
	if not _is_game_host() or not _is_in_game_scene():
		return {}
	var main = get_tree().current_scene
	if not _is_live_node(main):
		return {}
	var retry_visible = false
	var retry_wave = main.get("_retry_wave")
	if _is_live_node(retry_wave) and retry_wave is CanvasItem and retry_wave.visible:
		retry_visible = true
	var retry_node = main.get_node_or_null("UI/RetryWave")
	if _is_live_node(retry_node) and retry_node is CanvasItem and retry_node.visible:
		retry_visible = true
	var wave_failed = bool(main.get("_is_wave_failed"))
	var run_lost = bool(main.get("_is_run_lost"))
	var run_won = bool(main.get("_is_run_won"))
	# Host stops normal battle_snapshot while Main is in terminal cleanup. Failure was
	# already sent through battle_terminal_state; final-wave boss kill also reaches
	# _is_run_won before WaveTimer reaches 0, so it must be terminal-synced too.
	if not wave_failed and not run_lost and not retry_visible and not run_won:
		return {}
	return {
		"wave_failed": wave_failed or retry_visible,
		"run_lost": run_lost,
		"run_won": run_won,
		"retry_visible": retry_visible,
		"cleaning_up": bool(main.get("_cleaning_up"))
	}


func _poll_and_send_host_battle_terminal_state() -> void:
	if not _is_game_host() or not _session_active or not _is_in_game_scene():
		return
	if _is_host_retry_battle_send_warmup_blocked():
		return
	var now = OS.get_ticks_msec()
	if now < _host_retry_terminal_suppress_until_msec:
		var current_scene = get_tree().current_scene
		var current_scene_id = current_scene.get_instance_id() if _is_live_node(current_scene) else 0
		if _host_retry_terminal_suppress_scene_id <= 0 or current_scene_id == _host_retry_terminal_suppress_scene_id:
			return
		_host_retry_terminal_suppress_until_msec = 0
		_host_retry_terminal_suppress_scene_id = 0
		_host_retry_battle_send_min_until_msec = 0
		_host_retry_battle_send_deadline_msec = 0
		_host_retry_battle_send_old_scene_id = 0
	if not _pending_host_game_start.empty() and str(_pending_host_game_start.get("start_kind", "")) == "retry_wave":
		return
	if _host_retry_first_snapshot_needs_gate():
		return
	var terminal = _get_host_terminal_state()
	if terminal.empty():
		return
	var remote_ids = _get_remote_ids_for_host_sync()
	if remote_ids.empty():
		return

	var snapshot = {}
	var snapshot_manager = _get_state_snapshot_manager()
	if snapshot_manager != null and snapshot_manager.has_method("build_snapshot"):
		# Build one fresh terminal sample. Normal battle_snapshot is intentionally
		# suppressed in this state, so get_last_snapshot_message() can be one frame stale
		# exactly when Host dies.
		snapshot = snapshot_manager.build_snapshot()
	if (typeof(snapshot) != TYPE_DICTIONARY or snapshot.empty()) and snapshot_manager != null and snapshot_manager.has_method("get_last_snapshot_message"):
		snapshot = snapshot_manager.get_last_snapshot_message()
	if typeof(snapshot) != TYPE_DICTIONARY:
		snapshot = {}

	var msg = _make_battle_terminal_state_message(snapshot, terminal)
	var key = _make_battle_terminal_state_key(msg)
	for steam_id_value in remote_ids:
		var steam_id = str(steam_id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		var last_key = str(_last_battle_terminal_state_key_by_steam_id.get(steam_id, ""))
		var last_msec = int(_last_battle_terminal_state_msec_by_steam_id.get(steam_id, 0))
		if last_key == key and last_msec > 0 and now - last_msec < BATTLE_TERMINAL_STATE_RESEND_MSEC:
			continue
		var ok = _send_p2p_json(steam_id, msg, true)
		_last_battle_terminal_state_key_by_steam_id[steam_id] = key
		_last_battle_terminal_state_msec_by_steam_id[steam_id] = now


func _make_battle_terminal_state_key(msg: Dictionary) -> String:
	var parts = [
		str(msg.get("battle_start_id", msg.get("bs", 0))),
		str(msg.get("battle_start_kind", "")),
		str(msg.get("battle_retry_context_key", "")),
		str(msg.get("wave", RunData.current_wave)),
		str(msg.get("r", RunData.retries)),
		str(int(bool(msg.get("wave_failed", false)))),
		str(int(bool(msg.get("run_lost", false)))),
		str(int(bool(msg.get("run_won", false)))),
		str(int(bool(msg.get("retry_visible", false))))
	]
	var players = msg.get("players", [])
	if typeof(players) == TYPE_ARRAY:
		for p in players:
			if typeof(p) != TYPE_DICTIONARY:
				continue
			parts.append(str(p.get("player_index", -1)) + ":" + str(p.get("health", -1)) + ":" + str(int(bool(p.get("dead", false)))) + ":" + str(p.get("hit_protection", -1)))
	return "|".join(parts)


func _make_battle_terminal_state_message(snapshot: Dictionary, terminal: Dictionary) -> Dictionary:
	var now = OS.get_ticks_msec()
	var players = _make_terminal_players(snapshot, terminal)
	var wave_state = snapshot.get("wave_timer_state", {})
	if typeof(wave_state) != TYPE_DICTIONARY:
		wave_state = {}
	else:
		wave_state = wave_state.duplicate(true)
	wave_state["wave"] = int(RunData.current_wave)
	wave_state["time_left"] = 0.0
	wave_state["running"] = false
	wave_state["server_time_msec"] = now
	if not wave_state.has("wait_time"):
		wave_state["wait_time"] = 0.0
	return {
		"msg_type": "battle_terminal_state",
		"phase": "B14_host_terminal_state",
		"battle_start_id": int(_host_current_battle_start_id),
		"bs": int(_host_current_battle_start_id),
		"battle_start_kind": str(_host_current_battle_start_kind),
		"battle_retry_context_key": str(_host_current_retry_context_key),
		"r": int(RunData.retries),
		"retries": int(RunData.retries),
		"tick": max(1, int(snapshot.get("tick", 0))),
		"scene_instance_id": int(snapshot.get("scene_instance_id", 0)),
		"sid": int(snapshot.get("scene_instance_id", 0)),
		"time_msec": now,
		"server_time_msec": now,
		"wave": int(RunData.current_wave),
		"player_count": int(RunData.get_player_count()),
		"players": players,
		"wave_timer_state": wave_state,
		"progression_state": {},
		"events": [],
		"removed": [],
		"prune_missing": false,
		"terminal": true,
		"wave_failed": bool(terminal.get("wave_failed", false)),
		"run_lost": bool(terminal.get("run_lost", false)),
		"run_won": bool(terminal.get("run_won", false)),
		"retry_visible": bool(terminal.get("retry_visible", false)),
		"cleaning_up": bool(terminal.get("cleaning_up", false))
	}


func _make_terminal_players(snapshot: Dictionary, terminal: Dictionary) -> Array:
	var result = []
	var force_dead = bool(terminal.get("wave_failed", false)) or bool(terminal.get("run_lost", false)) or bool(terminal.get("retry_visible", false))
	var players = snapshot.get("players", [])
	if typeof(players) == TYPE_ARRAY:
		for p in players:
			if typeof(p) != TYPE_DICTIONARY:
				continue
			var state = p.duplicate(true)
			# If Host has already entered failure/RetryWave, Main._set_run_states()
			# has determined all players are dead. Force HP=0 here so clients cannot
			# keep an old alive proxy and advance to upgrade/shop. For run_won, preserve
			# real player HP; final-wave victory should not look like a death packet.
			if force_dead:
				state["dead"] = true
				state["health"] = 0
			result.append(state)
	var expected_count = int(RunData.get_player_count())
	var seen_indices = {}
	for existing in result:
		if typeof(existing) == TYPE_DICTIONARY:
			seen_indices[int(existing.get("player_index", -1))] = true
	for i in range(expected_count):
		if seen_indices.has(i):
			continue
		result.append({
			"net_id": "player_%s" % str(i),
			"player_index": i,
			"pos": {"x": 0.0, "y": 0.0},
			"vel": {"x": 0.0, "y": 0.0},
			"dead": force_dead,
			"health": 0 if force_dead else -1,
			"max_health": -1,
			"hit_protection": 0
		})
	return result


func _poll_and_send_host_battle_snapshot() -> void:
	if not _is_game_host() or not _session_active:
		return
	if not _is_in_game_scene():
		return
	if _is_host_retry_battle_send_warmup_blocked():
		return
	if _host_retry_first_snapshot_needs_gate() and not _host_retry_first_snapshot_gate_pending():
		_ensure_host_retry_first_snapshot_gate_armed(int(_host_current_battle_start_id), "send_loop_missing_gate", false, 0)
		return
	if not _pending_host_game_start.empty() and str(_pending_host_game_start.get("start_kind", "")) == "retry_wave":
		return
	if _is_host_main_terminal_or_retry_state():
		# Failure/RetryWave stops normal battle_snapshot so stale stopped-timer snapshots
		# cannot leak into the next retry. Send a small reliable terminal packet first;
		# player death and failed-wave UI must not depend on normal snapshots here.
		_poll_and_send_host_battle_terminal_state()
		return

	var now = OS.get_ticks_msec()
	if now - _last_battle_snapshot_send_msec < BATTLE_SNAPSHOT_SEND_INTERVAL_MSEC:
		return
	_last_battle_snapshot_send_msec = now

	var snapshot_manager = _get_state_snapshot_manager()
	if snapshot_manager == null or not snapshot_manager.has_method("get_last_snapshot_message"):
		return

	var snapshot = snapshot_manager.get_last_snapshot_message()
	if _host_retry_first_snapshot_needs_gate():
		# get_last_snapshot_message() is a cache. During RetryWave scene reload it can still
		# contain the previous failed Main sample. Force one current-scene sample before
		# allowing the new battle generation to start sending.
		if snapshot_manager.has_method("force_fresh_snapshot_message"):
			snapshot = snapshot_manager.force_fresh_snapshot_message()
		elif snapshot_manager.has_method("build_snapshot"):
			snapshot = snapshot_manager.build_snapshot()
	if typeof(snapshot) != TYPE_DICTIONARY or snapshot.empty():
		return

	var tick = int(snapshot.get("tick", 0))
	if tick <= 0:
		return
	if not _host_retry_allow_first_fresh_snapshot(snapshot):
		return

	var remote_ids = _get_remote_ids_for_host_sync()
	if remote_ids.empty():
		return

	var wire_snapshot = _make_battle_snapshot_wire_message(snapshot)
	var pending_reliable = {}
	if snapshot_manager.has_method("peek_pending_battle_reliable_events_for_send"):
		pending_reliable = snapshot_manager.peek_pending_battle_reliable_events_for_send()
	var reliable_msg = _make_battle_reliable_events_message(snapshot, pending_reliable)
	var reliable_needed = not _battle_reliable_events_empty(reliable_msg)
	var reliable_attempted = false
	var reliable_all_ok = true
	for steam_id_value in remote_ids:
		var steam_id = str(steam_id_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue

		# Reliable one-shot events are now pending-queue based, not tied to the
		# continuous snapshot tick. Send them before the tick de-dupe so a cached
		# snapshot cannot starve births/removals/death events. If any peer fails,
		# keep the whole batch pending and retry next send interval; clients de-dupe
		# by net_id/event_id.
		if reliable_needed:
			reliable_attempted = true
			var reliable_ok = _send_p2p_json(steam_id, reliable_msg, true)
			if not reliable_ok:
				reliable_all_ok = false

		var last_tick = int(_last_battle_snapshot_sent_tick_by_steam_id.get(steam_id, -1))
		if last_tick == tick:
			continue
		_last_battle_snapshot_sent_tick_by_steam_id[steam_id] = tick

		# experimental; it can reduce remote-player drift at the cost of possible backlog.
		_send_p2p_json(steam_id, wire_snapshot, false)
	if reliable_needed and reliable_attempted and reliable_all_ok and snapshot_manager.has_method("mark_battle_reliable_events_sent"):
		snapshot_manager.mark_battle_reliable_events_sent(reliable_msg)


func _make_battle_reliable_events_message(snapshot: Dictionary, pending_reliable: Dictionary) -> Dictionary:
	var reliable_entities = []
	var births = pending_reliable.get("entities", [])
	if typeof(births) == TYPE_ARRAY:
		for entity in births:
			if typeof(entity) == TYPE_DICTIONARY:
				reliable_entities.append(_make_wire_entity_state(entity, false))

	var reliable_birth_markers = []
	var birth_markers = pending_reliable.get("births", [])
	if typeof(birth_markers) == TYPE_ARRAY:
		for birth in birth_markers:
			if typeof(birth) == TYPE_DICTIONARY:
				reliable_birth_markers.append(birth.duplicate(true))

	var death_events = []
	var events = pending_reliable.get("events", snapshot.get("events", []))
	if ENABLE_DEATH_EVENT_MESSAGES and typeof(events) == TYPE_ARRAY:
		for event in events:
			if typeof(event) == TYPE_DICTIONARY and str(event.get("event_type", "")) == "death_event":
				death_events.append(event)

	return {
		"msg_type": "battle_reliable_events",
		"phase": str(snapshot.get("phase", "B12_delayed_death_sync")),
		"battle_start_id": int(_host_current_battle_start_id),
		"bs": int(_host_current_battle_start_id),
		"battle_start_kind": str(_host_current_battle_start_kind),
		"battle_retry_context_key": str(_host_current_retry_context_key),
		"r": int(RunData.retries),
		"tick": int(snapshot.get("tick", 0)),
		"scene_instance_id": int(snapshot.get("scene_instance_id", 0)),
		"sid": int(snapshot.get("scene_instance_id", 0)),
		"time_msec": int(snapshot.get("time_msec", 0)),
		"server_time_msec": int(snapshot.get("server_time_msec", snapshot.get("time_msec", 0))),
		"entities": reliable_entities,
		"births": reliable_birth_markers,
		"removed": pending_reliable.get("removed", snapshot.get("removed", [])),
		"events": death_events
	}


func _battle_reliable_events_empty(message: Dictionary) -> bool:
	if typeof(message) != TYPE_DICTIONARY or message.empty():
		return true
	return _safe_array_size(message.get("entities", [])) <= 0 and _safe_array_size(message.get("births", [])) <= 0 and _safe_array_size(message.get("removed", [])) <= 0 and _safe_array_size(message.get("events", [])) <= 0


func _make_battle_snapshot_wire_message(snapshot: Dictionary) -> Dictionary:
	# Compact continuous state packet. battle_reliable_events carries one-shot
	# creation/removal/death/birth-warning events. Keep this packet small and never
	# repeat active birth markers here; repeating them every 120ms bloats reliable
	# queues and can make Steam P2P stall on later waves.
	return {
		"msg_type": "battle_snapshot",
		"compact": true,
		"phase": str(snapshot.get("phase", "B13_compact_unreliable_state")),
		"battle_start_id": int(_host_current_battle_start_id),
		"bs": int(_host_current_battle_start_id),
		"battle_start_kind": str(_host_current_battle_start_kind),
		"battle_retry_context_key": str(_host_current_retry_context_key),
		"r": int(RunData.retries),
		"t": int(snapshot.get("tick", 0)),
		"sid": int(snapshot.get("scene_instance_id", 0)),
		"m": int(snapshot.get("time_msec", 0)),
		"s": int(snapshot.get("server_time_msec", snapshot.get("time_msec", 0))),
		"pc": int(snapshot.get("player_count", 0)),
		"p": _compact_players(snapshot),
		"e": _compact_host_motion_entities(snapshot),
		"w": _compact_wave_timer_state(snapshot),
		"ec": _compact_economy_state(snapshot),
		"terrain": snapshot.get("terrain", {}),
		"pr": _make_wire_progression_state(snapshot)
	}


func _compact_players(snapshot: Dictionary) -> Array:
	var result = []
	var players = snapshot.get("players", [])
	if typeof(players) != TYPE_ARRAY:
		return result
	for player in players:
		if typeof(player) != TYPE_DICTIONARY:
			continue
		var pos = _dict_to_xy(player.get("pos", {}))
		var vel = _dict_to_xy(player.get("vel", {}))
		result.append([
			int(player.get("player_index", -1)),
			pos[0], pos[1],
			vel[0], vel[1],
			1 if ENABLE_DEATH_EVENT_MESSAGES and _safe_bool(player.get("dead", false)) else 0,
			int(player.get("health", -1)),
			int(player.get("max_health", -1)),
			int(player.get("hit_protection", -1))
		])
	return result


func _compact_host_motion_entities(snapshot: Dictionary) -> Array:
	var result = []
	var entities = snapshot.get("entities", [])
	if typeof(entities) != TYPE_ARRAY:
		return result
	for entity in entities:
		if typeof(entity) != TYPE_DICTIONARY:
			continue
		var sync_mode = str(entity.get("sync_mode", ""))
		var category = str(entity.get("category", ""))
		# A gobbler needs only its destination and absolute swallow totals.
		if sync_mode == "host_target" and entity.has("gobbler"):
			var gobbler = entity.gobbler
			var target_row = [str(entity.net_id), int(gobbler.gold), int(gobbler.stage), int(gobbler.seq)]
			if gobbler.has("target"):
				target_row.append(gobbler.target.x)
				target_row.append(gobbler.target.y)
			result.append(target_row)
			continue
		if sync_mode != "host_motion" and category != "boss" and category != "pet":
			continue
		var pos = _dict_to_xy(entity.get("pos", {}))
		var vel = _dict_to_xy(entity.get("vel", {}))
		var flags = entity.get("status_flags", {})
		var cursed = false
		if typeof(flags) == TYPE_DICTIONARY:
			cursed = _safe_bool(flags.get("cursed", false))
		var row = [
			str(entity.get("net_id", "")),
			_category_to_compact_id(category),
			int(entity.get("entity_type", -1)),
			pos[0], pos[1],
			vel[0], vel[1],
			1 if _should_wire_entity_dead(entity) else 0,
			int(entity.get("health", -1)),
			int(entity.get("max_health", -1)),
			int(entity.get("speed", -1)),
			int(entity.get("damage", -1)),
			int(entity.get("armor", -1)),
			1 if cursed else 0,
			int(entity.get("player_index", -1))
		]
		# Optional trailing field: older clients keep reading the first 15 values.
		if category == "boss" and entity.has("move_locked"):
			row.append(1 if bool(entity.get("move_locked")) else 0)
		elif category == "pet" and entity.has("fruits_eaten"):
			row.append(int(entity.fruits_eaten))
		result.append(row)
	return result

func _compact_wave_timer_state(snapshot: Dictionary) -> Array:
	var state = snapshot.get("wave_timer_state", {})
	if typeof(state) != TYPE_DICTIONARY:
		return []
	return [
		int(state.get("wave", snapshot.get("wave", 0))),
		float(state.get("wait_time", 0.0)),
		float(state.get("time_left", 0.0)),
		int(state.get("server_time_msec", snapshot.get("server_time_msec", snapshot.get("time_msec", 0)))),
		1 if _safe_bool(state.get("running", false)) else 0
	]


func _compact_economy_state(snapshot: Dictionary) -> Array:
	var economy = snapshot.get("economy_state", {})
	if typeof(economy) != TYPE_DICTIONARY:
		return []
	var result_players = []
	var players = economy.get("players", [])
	if typeof(players) == TYPE_ARRAY:
		for p in players:
			if typeof(p) != TYPE_DICTIONARY:
				continue
			result_players.append([
				int(p.get("player_index", -1)),
				int(p.get("materials", p.get("gold", 0))),
				int(p.get("gold", p.get("materials", 0))),
				float(p.get("xp", 0.0)),
				int(p.get("level", 0)),
				float(p.get("next_level_xp", 0.0)),
				int(p.get("hp", -1)),
				int(p.get("max_hp", -1))
			])
	return [int(economy.get("server_time_msec", snapshot.get("server_time_msec", 0))), result_players]


func _dict_to_xy(value) -> Array:
	if typeof(value) != TYPE_DICTIONARY:
		return [0, 0]
	return [int(round(float(value.get("x", 0.0)))), int(round(float(value.get("y", 0.0))))]


func _xy_to_dict(x, y) -> Dictionary:
	return {"x": float(x), "y": float(y)}


func _category_to_compact_id(category: String) -> int:
	match category:
		"enemy":
			return 0
		"boss":
			return 1
		"neutral":
			return 2
		"structure":
			return 3
		"pet":
			return 4
		"birth":
			return 5
		_:
			return -1


func _compact_id_to_category(category_id: int) -> String:
	match category_id:
		0:
			return "enemy"
		1:
			return "boss"
		2:
			return "neutral"
		3:
			return "structure"
		4:
			return "pet"
		5:
			return "birth"
		_:
			return ""

func _make_wire_progression_state(snapshot: Dictionary) -> Dictionary:
	var state = snapshot.get("progression_state", {})
	if typeof(state) != TYPE_DICTIONARY:
		return {}
	# Already compact: only ids/resource paths plus the currently visible Host-generated options.
	return state.duplicate(true)

func _should_wire_entity_dead(entity: Dictionary) -> bool:
	if typeof(entity) != TYPE_DICTIONARY or not _safe_bool(entity.get("dead", false)):
		return false
	if ENABLE_DEATH_EVENT_MESSAGES:
		return true
	var category = str(entity.get("category", ""))
	return category == "boss" or category == "elite"


func _make_wire_entity_state(entity: Dictionary, legacy_enemy: bool) -> Dictionary:
	var result = {
		"net_id": str(entity.get("net_id", "")),
		"pos": entity.get("pos", {}),
		"vel": entity.get("vel", {}),
		"dead": _should_wire_entity_dead(entity),
		"health": int(entity.get("health", -1)),
		"max_health": int(entity.get("max_health", -1)),
		"speed": int(entity.get("speed", -1)),
		"damage": int(entity.get("damage", -1)),
		"armor": int(entity.get("armor", -1)),
		"status_flags": entity.get("status_flags", {})
	}
	if str(entity.get("category", "")) == "boss" and entity.has("move_locked"):
		result["move_locked"] = bool(entity.get("move_locked"))
	if not legacy_enemy:
		for key in ["gobbler", "loot_handoff", "loot_release"]:
			if entity.has(key):
				result[key] = entity[key]
		result["category"] = str(entity.get("category", ""))
		result["sync_mode"] = str(entity.get("sync_mode", ""))
		result["entity_type"] = int(entity.get("entity_type", -1))
		result["scene_path"] = str(entity.get("scene_path", ""))
		result["type_path"] = str(entity.get("type_path", ""))
		result["is_mutant"] = bool(entity.get("is_mutant", false))
		result["is_meca"] = bool(entity.get("is_meca", false))
		result["charmed_by"] = int(entity.get("charmed_by", -1))
		result["source_net_id"] = str(entity.get("source_net_id", ""))
		result["stats_path"] = str(entity.get("stats_path", ""))
		# Structure/pet/odd spawn data is needed by the Client spawner.
		# Keep both the original data_path and the runtime spawn_data payload:
		# cursed structure/pet resources are duplicated at runtime, so data_path
		# alone reloads the uncursed .tres and loses is_cursed/curse_factor/value.
		result["data_path"] = str(entity.get("data_path", ""))
		var spawn_data = entity.get("spawn_data", {})
		if typeof(spawn_data) == TYPE_DICTIONARY and not spawn_data.empty():
			result["spawn_data"] = spawn_data.duplicate(true)
		var online_drop_result = entity.get("online_drop_result", {})
		if typeof(online_drop_result) == TYPE_DICTIONARY and not online_drop_result.empty():
			result["online_drop_result"] = online_drop_result.duplicate(true)
		result["player_index"] = int(entity.get("player_index", -1))
	else:
		# B-2 fallback consumers can still use enemies as before, but scene_path is
		# included when available so mixed files can still recover.
		result["category"] = str(entity.get("category", "enemy"))
		result["entity_type"] = int(entity.get("entity_type", -1))
		result["scene_path"] = str(entity.get("scene_path", ""))
	return result


func _expand_compact_battle_snapshot(message: Dictionary) -> Dictionary:
	if typeof(message) != TYPE_DICTIONARY or message.empty():
		return {}
	var server_time_msec = int(message.get("s", message.get("m", 0)))
	var expanded = {
		"msg_type": "battle_snapshot",
		"compact": false,
		"phase": str(message.get("phase", "B13_compact_unreliable_state")),
		"battle_start_id": _extract_battle_start_id(message),
		"bs": _extract_battle_start_id(message),
		"battle_start_kind": str(message.get("battle_start_kind", "")),
		"battle_retry_context_key": str(message.get("battle_retry_context_key", "")),
		"tick": int(message.get("t", 0)),
		"scene_instance_id": int(message.get("sid", message.get("scene_instance_id", 0))),
		"sid": int(message.get("sid", message.get("scene_instance_id", 0))),
		"time_msec": int(message.get("m", server_time_msec)),
		"server_time_msec": server_time_msec,
		"player_count": int(message.get("pc", 0)),
		"players": [],
		"entities": [],
		"wave_timer_state": {},
		"economy_state": {},
		"progression_state": message.get("pr", {}),
		"terrain": message.get("terrain", {}),
		"events": [],
		"removed": [],
		"counts": {},
		"prune_missing": false
	}

	var packed_players = message.get("p", [])
	if typeof(packed_players) == TYPE_ARRAY:
		for row in packed_players:
			if typeof(row) != TYPE_ARRAY or row.size() < 8:
				continue
			var player_index = int(row[0])
			expanded["players"].append({
				"net_id": "player_%s" % str(player_index),
				"player_index": player_index,
				"pos": _xy_to_dict(row[1], row[2]),
				"vel": _xy_to_dict(row[3], row[4]),
				"dead": int(row[5]) != 0,
				"health": int(row[6]),
				"max_health": int(row[7]),
				"hit_protection": int(row[8]) if row.size() >= 9 else -1
			})

	var packed_entities = message.get("e", [])
	if typeof(packed_entities) == TYPE_ARRAY:
		for row in packed_entities:
			if typeof(row) == TYPE_ARRAY and row.size() in [4, 6]:
				var gobbler = {"gold": int(row[1]), "stage": int(row[2]), "seq": int(row[3])}
				if row.size() == 6:
					gobbler["target"] = _xy_to_dict(row[4], row[5])
				expanded.entities.append({"net_id": str(row[0]), "category": "enemy", "sync_mode": "host_target", "gobbler": gobbler})
				continue
			if typeof(row) != TYPE_ARRAY or row.size() < 15:
				continue
			var category = _compact_id_to_category(int(row[1]))
			var entity_state = {
				"net_id": str(row[0]),
				"category": category,
				"sync_mode": "host_motion",
				"entity_type": int(row[2]),
				"pos": _xy_to_dict(row[3], row[4]),
				"vel": _xy_to_dict(row[5], row[6]),
				"dead": int(row[7]) != 0,
				"health": int(row[8]),
				"max_health": int(row[9]),
				"speed": int(row[10]),
				"damage": int(row[11]),
				"armor": int(row[12]),
				"status_flags": {"cursed": int(row[13]) != 0},
				"player_index": int(row[14])
			}
			# The first 15 fields are unchanged; old Host rows have no lock state.
			if category == "boss" and row.size() >= 16:
				entity_state["move_locked"] = int(row[15]) != 0
			elif category == "pet" and row.size() >= 16:
				entity_state["fruits_eaten"] = int(row[15])
			expanded["entities"].append(entity_state)

	var packed_births = message.get("b", [])
	if typeof(packed_births) == TYPE_ARRAY:
		for row in packed_births:
			if typeof(row) != TYPE_ARRAY or row.size() < 9:
				continue
			var birth_state = {
				"net_id": str(row[0]),
				"category": "birth",
				"entity_type": int(row[1]),
				"scene_path": str(row[2]),
				"pos": _xy_to_dict(row[3], row[4]),
				"dead": false,
				"player_index": int(row[5]),
				"time_before_spawn": float(row[6]),
				"current_time_before_spawn": float(row[7]),
				"server_time_msec": int(row[8])
			}
			if row.size() >= 12:
				var spawn_net_id = str(row[9])
				birth_state["spawn_net_id"] = spawn_net_id
				birth_state["entity_net_id"] = spawn_net_id
				birth_state["spawn_category"] = _compact_id_to_category(int(row[10]))
				birth_state["spawn_sync_mode"] = "host_motion" if int(row[11]) != 0 else "birth_only"
				birth_state["spawn_scene_path"] = str(row[2])
			if row.size() >= 13:
				birth_state["data_path"] = str(row[12])
			expanded["births"].append(birth_state)

	var w = message.get("w", [])
	if typeof(w) == TYPE_ARRAY and w.size() >= 5:
		expanded["wave_timer_state"] = {
			"wave": int(w[0]),
			"wait_time": float(w[1]),
			"time_left": float(w[2]),
			"server_time_msec": int(w[3]),
			"running": int(w[4]) != 0
		}

	var ec = message.get("ec", [])
	if typeof(ec) == TYPE_ARRAY and ec.size() >= 2:
		var eco_players = []
		var packed_eco_players = ec[1]
		if typeof(packed_eco_players) == TYPE_ARRAY:
			for row in packed_eco_players:
				if typeof(row) != TYPE_ARRAY or row.size() < 8:
					continue
				eco_players.append({
					"player_index": int(row[0]),
					"materials": int(row[1]),
					"gold": int(row[2]),
					"xp": float(row[3]),
					"level": int(row[4]),
					"next_level_xp": float(row[5]),
					"hp": int(row[6]),
					"max_hp": int(row[7])
				})
		expanded["economy_state"] = {"server_time_msec": int(ec[0]), "players": eco_players}

	return expanded


func _handle_battle_terminal_state_from_host(message: Dictionary) -> void:
	_apply_host_retry_count_from_battle_message(message)
	var replica_manager = _get_battle_replica_manager()
	if replica_manager != null and replica_manager.has_method("receive_battle_terminal_state_from_host"):
		replica_manager.receive_battle_terminal_state_from_host(message)
	else:
		var snapshot = message.duplicate(true)
		snapshot["msg_type"] = "battle_snapshot"
		_handle_battle_snapshot_from_host(snapshot)


func _handle_battle_reliable_events_from_host(message: Dictionary) -> void:
	var replica_manager = _get_battle_replica_manager()
	if replica_manager != null and replica_manager.has_method("receive_battle_reliable_events_from_host"):
		replica_manager.receive_battle_reliable_events_from_host(message)
	return


func _handle_battle_snapshot_from_host(message: Dictionary) -> void:
	# the transport boundary so BattleReplicaManager can keep its normal schema.
	var now = OS.get_ticks_msec()
	_apply_host_retry_count_from_battle_message(message)
	var t_expand = OS.get_ticks_usec()
	var expanded = _expand_compact_battle_snapshot(message) if _safe_bool(message.get("compact", false)) else message
	_bo_net_diag_cost("expand_battle_snapshot", t_expand, "compact=" + str(message.get("compact", false)) + " tick=" + str(expanded.get("tick", message.get("t", 0))))

	_client_battle_snapshot_rx_count += 1
	var tick = int(expanded.get("tick", 0))

	var t_apply = OS.get_ticks_usec()
	var replica_manager = _get_battle_replica_manager()
	if replica_manager != null and replica_manager.has_method("receive_battle_snapshot_from_host"):
		replica_manager.receive_battle_snapshot_from_host(expanded)
	_bo_net_diag_cost("apply_battle_snapshot", t_apply, "tick=" + str(tick) + " players=" + str(_safe_array_size(expanded.get("players", []))) + " entities=" + str(_safe_array_size(expanded.get("entities", []))) + " removed=" + str(_safe_array_size(expanded.get("removed", []))))

	var should_log = _client_battle_snapshot_rx_count <= CLIENT_BATTLE_SNAPSHOT_LOG_FIRST_COUNT
	if now - _last_client_battle_snapshot_rx_log_msec >= CLIENT_BATTLE_SNAPSHOT_LOG_INTERVAL_MSEC:
		should_log = true
	if not should_log:
		_last_client_battle_snapshot_rx_tick = tick
		return

	_last_client_battle_snapshot_rx_log_msec = now
	var players = expanded.get("players", [])
	var entities = expanded.get("entities", [])
	var removed = expanded.get("removed", [])
	var events = expanded.get("events", [])
	var progression = expanded.get("progression_state", {})
	var progression_players = []
	if typeof(progression) == TYPE_DICTIONARY:
		progression_players = progression.get("players", [])
	var counts = expanded.get("counts", {})
	var delta_tick = tick - int(_last_client_battle_snapshot_rx_tick)
	_last_client_battle_snapshot_rx_tick = tick


func _apply_host_retry_count_from_battle_message(message: Dictionary) -> void:
	if typeof(message) != TYPE_DICTIONARY:
		return
	if message.has("r"):
		RunData.retries = int(message.get("r", RunData.retries))
	elif message.has("retries"):
		RunData.retries = int(message.get("retries", RunData.retries))


func _safe_bool(value) -> bool:
	if typeof(value) == TYPE_BOOL:
		return value
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_REAL:
		return int(value) != 0
	var s = str(value).to_lower()
	return s == "true" or s == "1" or s == "yes"


func _build_host_zone_sync_state() -> Dictionary:
	var current_zone = int(RunData.current_zone)
	var zone_selected = current_zone
	var zone_is_random = false
	if typeof(ProgressData.settings) == TYPE_DICTIONARY:
		zone_selected = int(ProgressData.settings.get("zone_selected", current_zone))
		zone_is_random = bool(ProgressData.settings.get("zone_is_random", false))
	# In vanilla random-zone mode, the concrete map is kept in settings.zone_selected
	# until CharacterSelection._on_selections_completed() calls _setup_zone(). Network
	# clients must receive the concrete map, not re-roll locally.
	if _is_in_active_online_run_scene() or _is_in_official_coop_resume_scene():
		if _is_in_game_scene() and is_instance_valid(ZoneService.current_zone):
			current_zone = ZoneService.current_zone.my_id
		zone_selected = current_zone
	elif zone_is_random:
		current_zone = zone_selected
	return {
		"current_zone": current_zone,
		"zone_selected": zone_selected,
		"zone_is_random": zone_is_random,
		"host_current_zone": current_zone,
		"host_zone_is_random": zone_is_random
	}


func _augment_run_config_with_host_zone(run_config: Dictionary) -> void:
	var zone_state = _build_host_zone_sync_state()
	for key in zone_state.keys():
		run_config[key] = zone_state[key]


func _augment_host_zone_sync_payload(payload: Dictionary) -> void:
	if typeof(payload) != TYPE_DICTIONARY:
		return
	var zone_state = _build_host_zone_sync_state()
	payload["zone_sync"] = zone_state.duplicate(true)
	for key in zone_state.keys():
		if not payload.has(key):
			payload[key] = zone_state[key]
	if payload.has("run_config") and typeof(payload.get("run_config")) == TYPE_DICTIONARY:
		_augment_run_config_with_host_zone(payload["run_config"])
	if payload.has("selection_state") and typeof(payload.get("selection_state")) == TYPE_DICTIONARY:
		var selection_state = payload["selection_state"]
		selection_state["zone_sync"] = zone_state.duplicate(true)
		for key in zone_state.keys():
			if not selection_state.has(key):
				selection_state[key] = zone_state[key]


func _extract_zone_sync_state(payload) -> Dictionary:
	if typeof(payload) != TYPE_DICTIONARY:
		return {}
	if payload.has("zone_sync") and typeof(payload.get("zone_sync")) == TYPE_DICTIONARY:
		return _normalize_zone_sync_state(payload.get("zone_sync"))
	if payload.has("run_config") and typeof(payload.get("run_config")) == TYPE_DICTIONARY:
		var run_config = payload.get("run_config")
		if _dict_has_zone_sync_fields(run_config):
			return _normalize_zone_sync_state(run_config)
	if payload.has("selection_state") and typeof(payload.get("selection_state")) == TYPE_DICTIONARY:
		var selection_state = payload.get("selection_state")
		if selection_state.has("zone_sync") and typeof(selection_state.get("zone_sync")) == TYPE_DICTIONARY:
			return _normalize_zone_sync_state(selection_state.get("zone_sync"))
		if selection_state.has("run_config") and typeof(selection_state.get("run_config")) == TYPE_DICTIONARY and _dict_has_zone_sync_fields(selection_state.get("run_config")):
			return _normalize_zone_sync_state(selection_state.get("run_config"))
		if _dict_has_zone_sync_fields(selection_state):
			return _normalize_zone_sync_state(selection_state)
	if _dict_has_zone_sync_fields(payload):
		return _normalize_zone_sync_state(payload)
	return {}


func _dict_has_zone_sync_fields(value) -> bool:
	if typeof(value) != TYPE_DICTIONARY:
		return false
	return value.has("current_zone") or value.has("zone_selected") or value.has("zone_is_random") or value.has("host_current_zone") or value.has("host_zone_is_random")


func _normalize_zone_sync_state(value) -> Dictionary:
	if typeof(value) != TYPE_DICTIONARY:
		return {}
	var current_zone = int(value.get("current_zone", value.get("host_current_zone", value.get("zone_selected", 0))))
	var zone_selected = int(value.get("zone_selected", current_zone))
	var host_current_zone = int(value.get("host_current_zone", current_zone))
	var zone_is_random = bool(value.get("zone_is_random", value.get("host_zone_is_random", false)))
	return {
		"current_zone": current_zone,
		"zone_selected": zone_selected,
		"zone_is_random": zone_is_random,
		"host_current_zone": host_current_zone,
		"host_zone_is_random": bool(value.get("host_zone_is_random", zone_is_random))
	}


func _has_local_zone_id(zone_id: int) -> bool:
	if zone_id < 0:
		return false
	if ZoneService.zones == null:
		return false
	for zone in ZoneService.zones:
		if zone != null and zone.my_id == zone_id:
			return true
	return false


func _get_local_zone_id_for_host_zone(host_zone_id: int) -> int:
	if _has_local_zone_id(host_zone_id):
		return host_zone_id
	if _has_local_zone_id(0):
		return 0
	return -1


func _apply_host_zone_sync_for_client(message: Dictionary, reason: String) -> void:
	if _is_game_host() or typeof(message) != TYPE_DICTIONARY:
		return
	var zone_state = _extract_zone_sync_state(message)
	if zone_state.empty():
		return
	var host_zone_id = int(zone_state.get("host_current_zone", zone_state.get("current_zone", 0)))
	var local_zone_id = _get_local_zone_id_for_host_zone(host_zone_id)
	if local_zone_id < 0:
		return
	var host_zone_available = local_zone_id == host_zone_id
	_sanitize_zone_sync_payload_for_local_client(message, local_zone_id, host_zone_id, host_zone_available)
	var old_zone = int(RunData.current_zone)
	RunData.current_zone = local_zone_id
	if typeof(ProgressData.settings) == TYPE_DICTIONARY:
		ProgressData.settings["zone_selected"] = local_zone_id
		# Never keep random-zone mode on clients. The host has already resolved the
		# concrete map; allowing clients to keep zone_is_random can re-roll locally.
		ProgressData.settings["zone_is_random"] = false
	if RunData.has_method("set_meta"):
		RunData.set_meta("brotato_online_host_current_zone", host_zone_id)
		RunData.set_meta("brotato_online_host_zone_available", host_zone_available)
	if old_zone != local_zone_id or not host_zone_available:
		pass
	_apply_zone_to_visible_character_selection_ui(local_zone_id, host_zone_id, host_zone_available, reason)


func _sanitize_zone_sync_payload_for_local_client(payload, local_zone_id: int, host_zone_id: int, host_zone_available: bool) -> void:
	if typeof(payload) != TYPE_DICTIONARY:
		return
	if _dict_has_zone_sync_fields(payload) or payload.has("zone_sync"):
		payload["host_current_zone"] = host_zone_id
		payload["host_zone_unavailable"] = not host_zone_available
		payload["current_zone"] = local_zone_id
		payload["zone_selected"] = local_zone_id
		payload["zone_is_random"] = false
		payload["host_zone_is_random"] = bool(payload.get("host_zone_is_random", false))
	if payload.has("zone_sync") and typeof(payload.get("zone_sync")) == TYPE_DICTIONARY:
		var zone_sync = payload.get("zone_sync")
		zone_sync["host_current_zone"] = host_zone_id
		zone_sync["host_zone_unavailable"] = not host_zone_available
		zone_sync["current_zone"] = local_zone_id
		zone_sync["zone_selected"] = local_zone_id
		zone_sync["zone_is_random"] = false
	if payload.has("run_config") and typeof(payload.get("run_config")) == TYPE_DICTIONARY:
		_sanitize_zone_sync_payload_for_local_client(payload.get("run_config"), local_zone_id, host_zone_id, host_zone_available)
	if payload.has("selection_state") and typeof(payload.get("selection_state")) == TYPE_DICTIONARY:
		_sanitize_zone_sync_payload_for_local_client(payload.get("selection_state"), local_zone_id, host_zone_id, host_zone_available)


func _apply_zone_to_visible_character_selection_ui(local_zone_id: int, host_zone_id: int, host_zone_available: bool, reason: String) -> void:
	var scene = get_tree().current_scene
	if not _is_live_node(scene):
		return
	var selection = scene
	if not selection.has_method("_setup_zone"):
		selection = scene.find_node("CharacterSelection", true, false) if scene.has_method("find_node") else null
	if not _is_live_node(selection) or not selection.has_method("_setup_zone"):
		return
	var zone_button = null
	if selection.has_method("get_node_or_null"):
		zone_button = selection.get_node_or_null("%ZoneSelectionButton")
	if not _is_live_node(zone_button):
		zone_button = selection.get("_zone_selection_button")
	if not _is_live_node(zone_button):
		return
	var zone_index = _find_zone_button_index_for_id(zone_button, local_zone_id)
	if zone_index < 0:
		# The local ownership-filtered menu may omit a loadable Host map.
		return
	if zone_button.has_method("select"):
		zone_button.select(zone_index)
	else:
		zone_button.set("selected", zone_index)
	selection.call("_setup_zone", zone_index)
	if not host_zone_available:
		pass


func _find_zone_button_index_for_id(zone_button, zone_id: int) -> int:
	if not _is_live_node(zone_button) or not zone_button.has_method("get_item_count"):
		return -1
	var count = int(zone_button.get_item_count())
	for index in range(count):
		if zone_button.has_method("get_item_id") and int(zone_button.get_item_id(index)) == zone_id:
			return index
	return -1


func _safe_array_size(value) -> int:
	if typeof(value) == TYPE_ARRAY:
		return value.size()
	return 0


func _safe_dict_get(value, key: String, fallback):
	if typeof(value) == TYPE_DICTIONARY:
		return value.get(key, fallback)
	return fallback


func _poll_and_send_host_phase_messages() -> void:
	if not _is_game_host() or not _session_active:
		return

	var now = OS.get_ticks_msec()
	if now - _last_host_phase_poll_msec < MENU_SCENE_BROADCAST_INTERVAL_MSEC:
		return
	_last_host_phase_poll_msec = now

	_send_host_phase_messages_to_all(false)


func _send_host_phase_messages_to_all(force: bool = false, except_steam_id: String = "") -> void:
	if not _is_game_host() or not _session_active:
		return

	for peer_key_value in _get_remote_ids_for_host_sync():
		var steam_id = str(peer_key_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		if except_steam_id != "" and steam_id == except_steam_id:
			continue
		_send_host_phase_setup_to_client(steam_id, force)


func _send_host_phase_setup_to_client(steam_id: String, force: bool = false) -> void:
	if not _is_game_host() or not _session_active:
		return
	if steam_id == "" or steam_id == _self_steam_id:
		return

	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("get_current_menu_screen"):
		return

	var connection = _connection_by_peer_key.get(steam_id, {})
	if connection.empty() and _session_remote_peer_keys.has(steam_id):
		return
	if connection.has("phase_recovery_pending"):
		if OS.get_ticks_msec() - int(connection.phase_recovery_pending) < GAME_START_RECOVERY_MAX_INTERVAL_MSEC:
			return
		# An older or one-way connection may never deliver a heartbeat before it needs our setup.
		connection.erase("phase_recovery_pending")
		_mark_full_item_list_scene_sync_required(steam_id, "session_recovery")
		force = true
	var screen = str(menu_sync.get_current_menu_screen())
	# A retry may still have the previous battle scene on screen until commit execution.
	if screen == "game" and not _pending_host_game_start.empty():
		return
	if screen == "game" and not force and not _should_force_full_item_list_for_scene_sync_to_client(steam_id):
		var start_id = _host_current_battle_start_id
		if start_id > 0 and (int(_host_unconfirmed_game_start_by_peer.get(steam_id, {}).get("start_id", 0)) == start_id or int(_host_game_start_ready_by_steam_id.get(steam_id, 0)) == start_id):
			return
	if screen == "shop" and _is_in_official_coop_resume_scene() and not _official_continue_players_ready():
		# Official CoopResume has not collected all saved-run players yet. Do not send
		# clients to CoopShop before the Host's vanilla Continue flow advances.
		return
	if screen == "character_selection":
		_send_host_character_setup_to_client(steam_id, force)
	elif screen == "weapon_selection":
		_send_host_weapon_setup_to_client(steam_id, force)
	elif screen == "difficulty_selection" or screen == "game" or screen == "shop":
		_send_host_scene_transition_to_client(steam_id, force)


func _send_host_character_setup_to_client(steam_id: String, force: bool = false) -> void:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("build_host_character_setup_state"):
		return

	var state = menu_sync.build_host_character_setup_state(steam_id, _self_steam_id)
	state[FEATURE_PLAYER_LIST_KEY] = true
	var current_scene = get_tree().current_scene
	state["host_scene_instance_id"] = current_scene.get_instance_id() if current_scene != null else 0
	_augment_host_zone_sync_payload(state)
	if str(state.get("screen", "")) != "character_selection":
		return

	var key = _get_host_phase_setup_stable_key(state)
	if not force and str(_sent_character_setup_key_by_steam_id.get(steam_id, "")) == key:
		return

	var send_ok = _send_p2p_json(steam_id, state, true)
	if send_ok:
		_sent_character_setup_key_by_steam_id[steam_id] = key
	else:
		_sent_character_setup_key_by_steam_id.erase(steam_id)


func _send_host_weapon_setup_to_client(steam_id: String, force: bool = false) -> void:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("build_host_weapon_setup_state"):
		return

	var state = menu_sync.build_host_weapon_setup_state(steam_id, _self_steam_id)
	state[FEATURE_PLAYER_LIST_KEY] = true
	var current_scene = get_tree().current_scene
	state["host_scene_instance_id"] = current_scene.get_instance_id() if current_scene != null else 0
	_augment_host_zone_sync_payload(state)
	if str(state.get("screen", "")) != "weapon_selection":
		return

	var key = _get_host_phase_setup_stable_key(state)
	if not force and str(_sent_weapon_setup_key_by_steam_id.get(steam_id, "")) == key:
		return

	var send_ok = _send_p2p_json(steam_id, state, true)
	if send_ok:
		_sent_weapon_setup_key_by_steam_id[steam_id] = key
	else:
		_sent_weapon_setup_key_by_steam_id.erase(steam_id)


func _get_stable_scene_run_config(config) -> Dictionary:
	if typeof(config) != TYPE_DICTIONARY:
		return {}
	return {
		"play_mode": int(config.get("play_mode", 0)),
		"is_coop_run": bool(config.get("is_coop_run", false)),
		"is_endless_run": bool(config.get("is_endless_run", config.get("endless_mode_toggled", false))),
		"endless_mode_toggled": bool(config.get("endless_mode_toggled", config.get("is_endless_run", false))),
		"player_count": int(config.get("player_count", 1)),
		"current_zone": int(config.get("current_zone", 0)),
		"current_difficulty": int(config.get("current_difficulty", 0)),
		"current_wave": int(config.get("current_wave", 0)),
		"zone_selected": int(config.get("zone_selected", 0)),
		"zone_is_random": bool(config.get("zone_is_random", false)),
		"active_dlc_stats": config.get("active_dlc_stats", null),
		"constant_projectile": int(config.get("constant_projectile", 0)),
		"nb_of_waves": int(config.get("nb_of_waves", 20)),
		"elites_spawn": config.get("elites_spawn", []),
		"bosses_spawn": config.get("bosses_spawn", []),
		"events_spawn": config.get("events_spawn", []),
		"events_fog_of_war": config.get("events_fog_of_war", []),
		"events_bullet_hell": config.get("events_bullet_hell", [])
	}


func _get_menu_scene_state_stable_key(state: Dictionary) -> String:
	var stable = state.duplicate()
	stable.erase("availability")
	stable.erase("selection_state")
	if stable.has("run_config"):
		# run_config contains full PlayerRunData, which changes during battle/shop and
		# made Host resend menu_scene_state constantly. Scene-state de-dup should only
		# track the phase identity; inventory/shop deltas are sent by dedicated packets.
		stable["run_config"] = _get_stable_scene_run_config(stable.get("run_config", {}))
	if str(stable.get("screen", "")) == "shop":
		stable.erase("shop_state")
	return to_json(stable)


func _is_complete_shop_scene_transition_state(state: Dictionary) -> bool:
	if str(state.get("screen", "")) != "shop":
		return true
	var shop_state = state.get("shop_state", {})
	if typeof(shop_state) != TYPE_DICTIONARY:
		return false
	var players = shop_state.get("players", [])
	if typeof(players) != TYPE_ARRAY:
		return false
	var run_config = state.get("run_config", {})
	var expected_player_count = 0
	if typeof(run_config) == TYPE_DICTIONARY:
		expected_player_count = int(run_config.get("player_count", 0))
	if expected_player_count <= 0 or players.size() < expected_player_count:
		return false
	var expected_shop_slot_count = int(ItemService.NB_SHOP_ITEMS)
	for player_index in range(expected_player_count):
		var player_state = players[player_index]
		if typeof(player_state) != TYPE_DICTIONARY:
			return false
		var shop_items = player_state.get("shop_items", [])
		if typeof(shop_items) != TYPE_ARRAY:
			return false
		if shop_items.size() < expected_shop_slot_count:
			return false
		if int(player_state.get("shop_slot_count", shop_items.size())) < expected_shop_slot_count:
			return false
	return true


func _send_host_scene_transition_to_client(steam_id: String, force: bool = false) -> void:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("build_menu_scene_state"):
		return

	var force_full_item_list = _should_force_full_item_list_for_scene_sync_to_client(steam_id)
	var state = menu_sync.build_menu_scene_state(false, false, force_full_item_list)
	state[FEATURE_PLAYER_LIST_KEY] = true
	_augment_host_zone_sync_payload(state)
	var screen = str(state.get("screen", ""))
	if screen == "" or screen == "none" or screen == "character_selection" or screen == "weapon_selection":
		return

	# Once a synced game start is pending, game_start_prepare/game_start_commit is the
	# authoritative transition path. Suppress old difficulty/shop scene-state packets;
	# otherwise reliable delivery can make the Client bounce back to the previous page
	# after it has already loaded main.tscn.
	if not _pending_host_game_start.empty() and screen != "game":
		return

	# For difficulty/game keep the existing scene-state message; no unlock catalog is needed here.
	if screen == "game" or screen.find("shop") != -1:
		if not _is_in_official_coop_resume_scene():
			_lock_online_run_slots("host_scene_transition:" + screen)
			_sync_slot_manager_lock_flag()
	if state.has("run_config") and typeof(state.get("run_config", {})) == TYPE_DICTIONARY:
		var key_run_config = state.get("run_config", {}).duplicate(true)
		_copy_current_host_wave_schedule_into_run_config(key_run_config)
		state["run_config"] = key_run_config
	state.erase("availability")
	var key = _get_menu_scene_state_stable_key(state)
	if _is_in_official_coop_resume_scene():
		key += ":resume:" + str(_current_scene_instance_id())
	if not force and not _full_item_list_scene_sync_required_by_steam_id.has(steam_id) and str(_sent_scene_transition_key_by_steam_id.get(steam_id, "")) == key:
		return

	var full_payload_cache_key = screen + "|" + key + "|full_items=" + str(force_full_item_list)
	var now = OS.get_ticks_msec()
	var loaded_from_payload_cache = false
	if not force and _host_scene_transition_payload_cache_key == full_payload_cache_key and now - int(_host_scene_transition_payload_cache_msec) <= MENU_SCENE_BROADCAST_INTERVAL_MSEC and typeof(_host_scene_transition_payload_cache_state) == TYPE_DICTIONARY and not _host_scene_transition_payload_cache_state.empty():
		state = _host_scene_transition_payload_cache_state.duplicate(true)
		loaded_from_payload_cache = true
	else:
		state = menu_sync.build_menu_scene_state(screen == "shop", true, force_full_item_list)
		state[FEATURE_PLAYER_LIST_KEY] = true
		_augment_host_zone_sync_payload(state)
		if state.has("run_config") and typeof(state.get("run_config", {})) == TYPE_DICTIONARY:
			var send_run_config = state.get("run_config", {}).duplicate(true)
			_copy_current_host_wave_schedule_into_run_config(send_run_config)
			state["run_config"] = send_run_config
		state.erase("availability")

	# CoopShop can already be detected as the current screen before every player's
	# visual sale slots have finished initializing. Do not send, cache, or mark this
	# transition as delivered until the authoritative shop_items arrays are complete.
	if screen == "shop" and not _is_complete_shop_scene_transition_state(state):
		if loaded_from_payload_cache:
			_host_scene_transition_payload_cache_key = ""
			_host_scene_transition_payload_cache_msec = 0
			_host_scene_transition_payload_cache_state = {}
		return

	if not force and not loaded_from_payload_cache:
		_host_scene_transition_payload_cache_key = full_payload_cache_key
		_host_scene_transition_payload_cache_msec = now
		_host_scene_transition_payload_cache_state = state.duplicate(true)

	var send_ok = _send_p2p_json(steam_id, state, true)
	if send_ok:
		_sent_scene_transition_key_by_steam_id[steam_id] = key
		if force_full_item_list:
			_clear_full_item_list_scene_sync_requirement_for_client(steam_id)
	else:
		_sent_scene_transition_key_by_steam_id.erase(steam_id)


func _get_host_phase_setup_stable_key(state: Dictionary) -> String:
	# Do not include focus/selected/ready in the setup de-dup key.
	# Setup messages are for slot layout + Host catalog; selection_state is sent separately.
	var stable = state.duplicate(true)
	stable.erase("selection_state")
	if stable.has("players"):
		var stable_players = []
		var players = stable.get("players", [])
		if typeof(players) == TYPE_ARRAY:
			for player in players:
				if typeof(player) != TYPE_DICTIONARY:
					continue
				stable_players.append({
					"player_index": int(player.get("player_index", -1)),
					"steam_id": str(player.get("steam_id", "")),
					"remote": bool(player.get("remote", false))
				})
		stable["players"] = stable_players
	return to_json(stable)


func _add_target_client_slot_to_selection_state(state: Dictionary, steam_id: String) -> void:
	if typeof(state) != TYPE_DICTIONARY:
		return
	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return
	state["target_client_steam_id"] = steam_id
	var player_index = -1
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_player_index_for_steam_id"):
		player_index = int(slot_manager.get_player_index_for_steam_id(steam_id))
	state["target_client_player_index"] = player_index
	state["client_player_index"] = player_index


func _send_selection_state_to_client(steam_id: String, _force: bool = false) -> void:
	if not _is_game_host() or not _session_active:
		return

	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("build_selection_state"):
		return
	if menu_sync.has_method("get_current_menu_screen"):
		var screen = str(menu_sync.get_current_menu_screen())
		if not _is_selection_state_broadcast_screen(screen):
			return

	var state = menu_sync.build_selection_state()
	state[FEATURE_PLAYER_LIST_KEY] = true
	_augment_host_zone_sync_payload(state)
	_add_target_client_slot_to_selection_state(state, steam_id)
	if str(state.get("screen", "")) == "none":
		return

	_send_p2p_json(steam_id, state, true)

func _poll_and_broadcast_selection_state() -> void:
	if not _is_game_host() or not _session_active:
		return

	var now = OS.get_ticks_msec()
	if now - _last_selection_broadcast_msec < SELECTION_BROADCAST_INTERVAL_MSEC:
		return
	_last_selection_broadcast_msec = now

	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("get_current_menu_screen"):
		return
	var screen = str(menu_sync.get_current_menu_screen())
	if not _is_selection_state_broadcast_screen(screen):
		_last_broadcast_selection_key = ""
		return

	_broadcast_selection_state(false)


func _broadcast_selection_state(force: bool = false) -> void:
	if not _is_game_host() or not _session_active:
		return

	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("build_selection_state"):
		return
	if menu_sync.has_method("get_current_menu_screen"):
		var screen = str(menu_sync.get_current_menu_screen())
		if not _is_selection_state_broadcast_screen(screen):
			_last_broadcast_selection_key = ""
			return

	var state = menu_sync.build_selection_state()
	state[FEATURE_PLAYER_LIST_KEY] = true
	_augment_host_zone_sync_payload(state)
	if str(state.get("screen", "")) == "none":
		return

	# Keep broadcast de-dup based on the shared selection payload. The per-client
	# target slot is added only to the duplicated packet below, so it does not make
	# the Host resend every tick.
	var key = to_json(state)
	if not force and key == _last_broadcast_selection_key:
		return

	_last_broadcast_selection_key = key
	for peer_key_value in _get_remote_ids_for_host_sync():
		var steam_id = str(peer_key_value)
		if steam_id == "" or steam_id == _self_steam_id:
			continue
		var targeted_state = state.duplicate(true)
		_add_target_client_slot_to_selection_state(targeted_state, steam_id)
		_send_p2p_json(steam_id, targeted_state, true)



func _prepare_steam_messages_session_with_peer(steam_id: String, reason: String = "") -> void:
	var connection = _connection_by_peer_key.get(steam_id, {})
	if typeof(connection) == TYPE_DICTIONARY and connection.get("transport", null) != null and connection.get("transport", null) != _steam_transport:
		return
	if _steam == null or steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return
	if _accepted_p2p_sessions.has(steam_id):
		return
	if not _steam_has_method("acceptSessionWithUser"):
		return
	var ok = _steam.acceptSessionWithUser(int(steam_id))
	_accepted_p2p_sessions[steam_id] = ok


func _reset_steam_messages_session_with_peer(steam_id: String, reason: String = "") -> void:
	var connection = _connection_by_peer_key.get(steam_id, {})
	if typeof(connection) == TYPE_DICTIONARY and connection.get("transport", null) != null and connection.get("transport", null) != _steam_transport:
		return
	if _steam == null or steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return
	_accepted_p2p_sessions.erase(steam_id)
	if _steam_has_method("closeSessionWithUser"):
		var closed = _steam.closeSessionWithUser(int(steam_id))
	if _steam_has_method("acceptSessionWithUser"):
		var ok = _steam.acceptSessionWithUser(int(steam_id))
		_accepted_p2p_sessions[steam_id] = ok


func _send_p2p_json(target_steam_id: String, message: Dictionary, reliable: bool = true) -> bool:
	if target_steam_id == "" or target_steam_id == "0":
		return false

	if not _connection_by_peer_key.has(target_steam_id) and (_session_remote_peer_keys.has(target_steam_id) or not _ensure_steam_ready()):
		return false

	_prepare_steam_messages_session_with_peer(target_steam_id, "send")

	var wire_message = _annotate_online_session_message(message)
	var msg_type = str(wire_message.get("msg_type", ""))
	if msg_type == "heartbeat":
		_add_game_start_heartbeat(target_steam_id, wire_message)
	var payload = to_json(wire_message).to_utf8()
	var latest_state = _is_latest_state_p2p_message(wire_message)
	# Continuous state must never join Steam's reliable backlog. Input/snapshot/state
	# heartbeats replace older samples, so retransmitting stale samples only creates
	# head-of-line blocking and can make an otherwise-live session stop being realtime.
	var effective_reliable = reliable or FORCE_ALL_STEAM_MESSAGES_RELIABLE
	if latest_state:
		effective_reliable = false
	var send_flags = STEAM_NETWORKING_SEND_RELIABLE if effective_reliable else (STEAM_NETWORKING_SEND_UNRELIABLE_NO_DELAY if latest_state else 0)
	var channel = _get_p2p_channel_for_message_type(msg_type)
	var coalesce_key = _get_p2p_send_queue_coalesce_key(target_steam_id, wire_message, channel)
	_bo_net_diag_log_large_or_queued_send(target_steam_id, msg_type, payload.size(), channel, effective_reliable, "large_payload", _pending_p2p_chunk_sends.size())

	# SteamNetworkingMessages can carry medium messages directly and only needs
	# application-level chunking for very large payloads. LAN uses Godot 3.x
	# NetworkedMultiplayerENet instead. Its put_packet() reports OK after handing the
	# packet to ENet even when ENet rejects that send internally, so a large direct LAN
	# packet cannot reliably fall back through the send-failed path below.
	var target_connection = _connection_by_peer_key.get(target_steam_id, {})
	var target_transport = target_connection.get("transport", null) if typeof(target_connection) == TYPE_DICTIONARY else null
	var is_lan_target = target_transport != null and target_transport == _lan_transport
	var should_prechunk = payload.size() > P2P_JSON_CHUNK_TRIGGER_BYTES
	if is_lan_target and payload.size() > LAN_P2P_JSON_CHUNK_RAW_BYTES:
		should_prechunk = true
	if should_prechunk:
		return _queue_p2p_json_chunks(target_steam_id, payload, msg_type, send_flags, channel, coalesce_key, latest_state)

	# Reliable commands/events preserve application ordering behind an already queued
	# packet for this peer/channel. Latest-state traffic intentionally bypasses that
	# queue: a fresh input/snapshot must not wait behind stale reliable traffic.
	if not latest_state and _has_pending_p2p_send_for_target_channel(target_steam_id, channel):
		_bo_net_diag_log_large_or_queued_send(target_steam_id, msg_type, payload.size(), channel, effective_reliable, "queued_behind_pending", _pending_p2p_chunk_sends.size())
		return _queue_p2p_json_direct_after_pending(target_steam_id, payload, msg_type, send_flags, channel, coalesce_key, false)

	var result = _send_transport_payload(target_steam_id, payload, channel, send_flags)
	var ok = _steam_networking_send_ok(result)
	if not ok:
		_bo_net_diag_log_large_or_queued_send(target_steam_id, msg_type, payload.size(), channel, effective_reliable, "send_failed", _pending_p2p_chunk_sends.size())
		if payload.size() > P2P_JSON_CHUNK_RAW_BYTES:
			return _queue_p2p_json_chunks(target_steam_id, payload, msg_type, send_flags, channel, coalesce_key, latest_state)
		# Reliable commands/events are accepted into the application retry queue instead
		# of being silently lost when Steam reports a full send buffer. Latest-state
		# packets are deliberately dropped here; the next heartbeat replaces them.
		if effective_reliable:
			return _queue_p2p_json_direct_after_pending(target_steam_id, payload, msg_type, send_flags, channel, coalesce_key, false)
	return ok


func _send_transport_payload(target_peer_key: String, payload: PoolByteArray, channel: int, send_flags: int) -> bool:
	var reliable = (send_flags & STEAM_NETWORKING_SEND_RELIABLE) != 0
	var connection = _connection_by_peer_key.get(target_peer_key, {})
	if typeof(connection) == TYPE_DICTIONARY and not connection.empty():
		var transport = connection.get("transport", null)
		if transport != null:
			if transport.has_method("send_packet_with_flags"):
				return bool(transport.send_packet_with_flags(connection.get("peer", target_peer_key), payload, channel, send_flags))
			if transport.has_method("send_packet"):
				return bool(transport.send_packet(connection.get("peer", target_peer_key), payload, channel, reliable))
	if _session_remote_peer_keys.has(target_peer_key):
		return false
	if _steam_transport != null and _steam_transport.is_available():
		if _steam_transport.has_method("send_packet_with_flags"):
			return bool(_steam_transport.send_packet_with_flags(target_peer_key, payload, channel, send_flags))
		return bool(_steam_transport.send_packet(target_peer_key, payload, channel, reliable))
	if _steam != null and _steam_has_method("sendMessageToUser"):
		return _steam_networking_send_ok(_steam.sendMessageToUser(int(target_peer_key), payload, send_flags, channel))
	return false


func _has_pending_p2p_send_for_target_channel(target_steam_id: String, channel: int) -> bool:
	for queued in _pending_p2p_chunk_sends:
		if typeof(queued) != TYPE_DICTIONARY:
			continue
		if str(queued.get("target_steam_id", "")) == target_steam_id and int(queued.get("channel", P2P_CHANNEL_MENU)) == channel:
			return true
	return false


func _is_latest_state_p2p_message(message: Dictionary) -> bool:
	if typeof(message) != TYPE_DICTIONARY or message.empty():
		return false
	var msg_type = str(message.get("msg_type", ""))
	if msg_type == "battle_input" or msg_type == "battle_aim" or msg_type == "battle_snapshot" or msg_type == "heartbeat":
		return true
	if msg_type == "player_state":
		return not bool(message.get("terminal", false)) and not bool(message.get("dead", false))
	return false


func _get_p2p_send_queue_coalesce_key(target_steam_id: String, message: Dictionary, channel: int) -> String:
	# Coalesce replaceable latest-state/UI packets when they must enter the application
	# queue. Reliable one-shot commands/events intentionally receive no key.
	if typeof(message) != TYPE_DICTIONARY or message.empty():
		return ""
	var msg_type = str(message.get("msg_type", ""))
	if msg_type == "battle_snapshot":
		return target_steam_id + ":" + str(channel) + ":battle_snapshot"
	if msg_type == "battle_input":
		return target_steam_id + ":" + str(channel) + ":battle_input:" + str(message.get("player_index", ""))
	if msg_type == "battle_aim":
		return target_steam_id + ":" + str(channel) + ":battle_aim:" + str(message.get("player_index", ""))
	if msg_type == "player_state" and not bool(message.get("terminal", false)) and not bool(message.get("dead", false)):
		return target_steam_id + ":" + str(channel) + ":player_state:" + str(message.get("player_index", ""))
	if msg_type == "menu_focus":
		return target_steam_id + ":" + str(channel) + ":menu_focus:" + str(message.get("screen", "")) + ":" + str(message.get("origin_steam_id", "")) + ":" + str(message.get("player_index", ""))
	if msg_type != "run_page_action_sync":
		return ""
	var action_type = str(message.get("action_type", ""))
	if action_type != "shop_focus" and action_type != "upgrade_focus":
		return ""
	var origin = str(message.get("origin_steam_id", ""))
	if origin == "":
		origin = _self_steam_id
	return target_steam_id + ":" + str(channel) + ":run_page_action_sync:" + action_type + ":" + str(message.get("screen", "")) + ":" + origin + ":" + str(message.get("player_index", ""))


func _drop_pending_p2p_coalesced_sends(coalesce_key: String, target_steam_id: String, channel: int) -> int:
	if coalesce_key == "":
		return 0
	var removed = 0
	var i = _pending_p2p_chunk_sends.size() - 1
	while i >= 0:
		var queued = _pending_p2p_chunk_sends[i]
		if typeof(queued) == TYPE_DICTIONARY and str(queued.get("coalesce_key", "")) == coalesce_key and str(queued.get("target_steam_id", "")) == target_steam_id and int(queued.get("channel", P2P_CHANNEL_MENU)) == channel:
			_pending_p2p_chunk_sends.remove(i)
			removed += 1
		i -= 1
	if removed > 0:
		_bo_net_diag_state_change("SEND_COALESCE", coalesce_key + ":" + str(removed), "removed=" + str(removed) + " key=" + coalesce_key, 500)
	return removed


func _get_p2p_chunk_raw_bytes_for_target(target_peer_key: String) -> int:
	var connection = _connection_by_peer_key.get(target_peer_key, {})
	if typeof(connection) == TYPE_DICTIONARY and connection.get("transport", null) == _lan_transport:
		return LAN_P2P_JSON_CHUNK_RAW_BYTES
	return P2P_JSON_CHUNK_RAW_BYTES


func _drop_pending_p2p_sends_for_target(target_peer_key: String) -> void:
	if target_peer_key == "":
		return
	var i = _pending_p2p_chunk_sends.size() - 1
	while i >= 0:
		var queued = _pending_p2p_chunk_sends[i]
		if typeof(queued) == TYPE_DICTIONARY and str(queued.get("target_steam_id", "")) == target_peer_key:
			_pending_p2p_chunk_sends.remove(i)
		i -= 1


func _queue_p2p_json_direct_after_pending(target_steam_id: String, payload: PoolByteArray, msg_type: String, send_flags: int, channel: int, coalesce_key: String = "", latest_state: bool = false) -> bool:
	if payload.size() <= 0:
		return false
	# A packet can be below the pre-chunk trigger but still too large for the
	# current transport. If it is queued behind chunks, split it now while
	# preserving ordering behind the already-pending sends.
	var chunk_raw_bytes = _get_p2p_chunk_raw_bytes_for_target(target_steam_id)
	if payload.size() > chunk_raw_bytes:
		return _queue_p2p_json_chunks(target_steam_id, payload, msg_type, send_flags, channel, coalesce_key, latest_state)
	_drop_pending_p2p_coalesced_sends(coalesce_key, target_steam_id, channel)
	var now = OS.get_ticks_msec()
	_pending_p2p_chunk_sends.append({
		"target_steam_id": target_steam_id,
		"payload": payload,
		"send_flags": send_flags,
		"channel": channel,
		"final_msg_type": msg_type,
		"direct": true,
		"chunk_id": "",
		"chunk_index": 0,
		"chunk_count": 1,
		"queued_msec": now,
		"next_send_msec": now,
		"retry_count": 0,
		"last_retry_log_msec": 0,
		"coalesce_key": coalesce_key,
		"latest_state": latest_state
	})
	return true


func _queue_p2p_json_chunks(target_steam_id: String, payload: PoolByteArray, msg_type: String, send_flags: int, channel: int, coalesce_key: String = "", latest_state: bool = false) -> bool:
	if payload.size() <= 0:
		return false
	var chunk_raw_bytes = _get_p2p_chunk_raw_bytes_for_target(target_steam_id)
	if chunk_raw_bytes <= 0:
		return false
	_p2p_chunk_seq += 1
	var now = OS.get_ticks_msec()
	var chunk_id = str(_self_steam_id) + ":" + str(_p2p_chunk_seq) + ":" + str(OS.get_ticks_usec()) + ":" + msg_type
	var chunk_count = int(ceil(float(payload.size()) / float(chunk_raw_bytes)))
	if chunk_count <= 1:
		return false
	_drop_pending_p2p_coalesced_sends(coalesce_key, target_steam_id, channel)
	_bo_net_diag_log_large_or_queued_send(target_steam_id, msg_type, payload.size(), channel, (send_flags & STEAM_NETWORKING_SEND_RELIABLE) != 0, "chunk_queue", _pending_p2p_chunk_sends.size() + chunk_count)
	for chunk_index in range(chunk_count):
		var start = chunk_index * chunk_raw_bytes
		var length = min(chunk_raw_bytes, payload.size() - start)
		var raw_chunk = payload.subarray(start, start + length - 1)
		var chunk_message = {
			"msg_type": "p2p_json_chunk",
			"chunk_id": chunk_id,
			"chunk_index": chunk_index,
			"chunk_count": chunk_count,
			"final_msg_type": msg_type,
			"original_bytes": payload.size(),
			"payload_b64": Marshalls.raw_to_base64(raw_chunk)
		}
		var chunk_wire = _annotate_online_session_message(chunk_message)
		var chunk_payload = to_json(chunk_wire).to_utf8()
		_pending_p2p_chunk_sends.append({
			"target_steam_id": target_steam_id,
			"payload": chunk_payload,
			"send_flags": send_flags,
			"channel": channel,
			"final_msg_type": msg_type,
			"chunk_id": chunk_id,
			"chunk_index": chunk_index,
			"chunk_count": chunk_count,
			"queued_msec": now,
			"next_send_msec": now,
			"retry_count": 0,
			"last_retry_log_msec": 0,
			"coalesce_key": coalesce_key,
			"latest_state": latest_state
		})
	return true


func _prune_stale_pending_p2p_sends(now: int) -> void:
	if _pending_p2p_chunk_sends.empty():
		return
	var stale_chunk_ids = {}
	var removed = 0
	var i = _pending_p2p_chunk_sends.size() - 1
	while i >= 0:
		var queued = _pending_p2p_chunk_sends[i]
		if typeof(queued) != TYPE_DICTIONARY:
			_pending_p2p_chunk_sends.remove(i)
			removed += 1
			i -= 1
			continue
		# Only replaceable realtime state is allowed to expire here. Reliable events and
		# commands stay queued until Steam accepts them; silently expiring those would
		# trade congestion for lost purchases/births/ready actions.
		if not bool(queued.get("latest_state", false)):
			i -= 1
			continue
		var queued_msec = int(queued.get("queued_msec", now))
		if now - queued_msec <= P2P_LATEST_STATE_QUEUE_TTL_MSEC:
			i -= 1
			continue
		var chunk_id = str(queued.get("chunk_id", ""))
		if chunk_id != "":
			stale_chunk_ids[chunk_id] = true
		else:
			_pending_p2p_chunk_sends.remove(i)
			removed += 1
		i -= 1
	if not stale_chunk_ids.empty():
		i = _pending_p2p_chunk_sends.size() - 1
		while i >= 0:
			var queued = _pending_p2p_chunk_sends[i]
			if typeof(queued) == TYPE_DICTIONARY and stale_chunk_ids.has(str(queued.get("chunk_id", ""))):
				_pending_p2p_chunk_sends.remove(i)
				removed += 1
			i -= 1
	if removed > 0:
		_bo_net_diag_state_change("SEND_QUEUE_PRUNE", str(removed) + ":" + str(_pending_p2p_chunk_sends.size()), "removed=" + str(removed) + " pending=" + str(_pending_p2p_chunk_sends.size()), 1000)


func _find_next_ready_pending_p2p_send_index(now: int) -> int:
	# Preserve FIFO ordering within each peer/channel, but do not let one connection
	# in retry backoff block queued traffic for every other peer/channel.
	var seen_peer_channels = {}
	for i in range(_pending_p2p_chunk_sends.size()):
		var queued = _pending_p2p_chunk_sends[i]
		if typeof(queued) != TYPE_DICTIONARY:
			return i
		var target_steam_id = str(queued.get("target_steam_id", ""))
		var channel = int(queued.get("channel", P2P_CHANNEL_MENU))
		var ordering_key = target_steam_id + ":" + str(channel)
		if seen_peer_channels.has(ordering_key):
			continue
		seen_peer_channels[ordering_key] = true
		if int(queued.get("next_send_msec", 0)) <= now:
			return i
	return -1


func _poll_pending_p2p_chunk_sends() -> void:
	if _pending_p2p_chunk_sends.empty():
		return
	var poll_start_usec = OS.get_ticks_usec()
	var now = OS.get_ticks_msec()
	_prune_stale_pending_p2p_sends(now)
	if _pending_p2p_chunk_sends.empty():
		return
	var sent = 0
	var attempts = 0
	var max_attempts = max(4, P2P_JSON_CHUNK_SENDS_PER_FRAME * 4)
	var head_age = 0
	if not _pending_p2p_chunk_sends.empty() and typeof(_pending_p2p_chunk_sends[0]) == TYPE_DICTIONARY:
		head_age = now - int(_pending_p2p_chunk_sends[0].get("queued_msec", now))
	if _pending_p2p_chunk_sends.size() >= BO_NET_DIAG_PENDING_QUEUE_WARN or head_age >= BO_NET_DIAG_PENDING_AGE_WARN_MSEC:
		_bo_net_diag_state_change("SEND_QUEUE", str(_pending_p2p_chunk_sends.size()) + ":" + str(head_age), "pending=" + str(_pending_p2p_chunk_sends.size()) + " head_age_ms=" + str(head_age), 1000)
	while sent < P2P_JSON_CHUNK_SENDS_PER_FRAME and attempts < max_attempts and not _pending_p2p_chunk_sends.empty():
		var queue_index = _find_next_ready_pending_p2p_send_index(now)
		if queue_index < 0:
			break
		attempts += 1
		var queued = _pending_p2p_chunk_sends[queue_index]
		if typeof(queued) != TYPE_DICTIONARY:
			_pending_p2p_chunk_sends.remove(queue_index)
			continue
		queued = _pending_p2p_chunk_sends[queue_index]
		_pending_p2p_chunk_sends.remove(queue_index)
		var target_steam_id = str(queued.get("target_steam_id", ""))
		if target_steam_id == "" or target_steam_id == "0":
			continue
		_prepare_steam_messages_session_with_peer(target_steam_id, "send_chunk")
		var payload = queued.get("payload", PoolByteArray())
		if typeof(payload) != TYPE_RAW_ARRAY:
			continue
		var send_flags = int(queued.get("send_flags", STEAM_NETWORKING_SEND_RELIABLE))
		var channel = int(queued.get("channel", P2P_CHANNEL_MENU))
		var result = _send_transport_payload(target_steam_id, payload, channel, send_flags)
		var ok = _steam_networking_send_ok(result)
		if not ok:
			var result_name = _steam_networking_result_name(result)
			var retry_count = int(queued.get("retry_count", 0)) + 1
			queued["retry_count"] = retry_count
			queued["last_result"] = result
			queued["last_result_name"] = result_name
			var delay_msec = P2P_JSON_CHUNK_RETRY_DELAY_MSEC << int(min(retry_count - 1, 4))
			queued["next_send_msec"] = now + int(min(delay_msec, P2P_JSON_CHUNK_MAX_RETRY_DELAY_MSEC))
			_pending_p2p_chunk_sends.insert(queue_index, queued)
			# Keep trying another peer/channel this frame instead of turning one
			# congested connection into a global queue barrier.
			continue
		sent += 1
	_bo_net_diag_cost("poll_pending_chunk_send_loop", poll_start_usec, "sent=" + str(sent) + " attempts=" + str(attempts) + " pending=" + str(_pending_p2p_chunk_sends.size()) + " head_age_ms=" + str(head_age))

func _receive_p2p_json_chunk(from_steam_id: String, message: Dictionary) -> Dictionary:
	var message_lobby_id = _get_message_lobby_id(message)
	var expected_session_id = _get_wire_session_id()
	if expected_session_id != "" and message_lobby_id != expected_session_id:
		return {}
	var chunk_id = str(message.get("chunk_id", ""))
	var chunk_index = int(message.get("chunk_index", -1))
	var chunk_count = int(message.get("chunk_count", 0))
	if chunk_id == "" or chunk_index < 0 or chunk_count <= 1 or chunk_index >= chunk_count:
		return {}
	var now = OS.get_ticks_msec()
	_prune_stale_p2p_json_chunks(now)
	var key = from_steam_id + ":" + chunk_id
	var entry = _incoming_p2p_chunks.get(key, {})
	if typeof(entry) != TYPE_DICTIONARY or entry.empty():
		entry = {
			"chunk_count": chunk_count,
			"final_msg_type": str(message.get("final_msg_type", "")),
			"original_bytes": int(message.get("original_bytes", 0)),
			"chunks": {},
			"created_msec": now,
			"last_msec": now
		}
		_incoming_p2p_chunks[key] = entry
	if int(entry.get("chunk_count", 0)) != chunk_count:
		return {}
	var chunks = entry.get("chunks", {})
	if typeof(chunks) != TYPE_DICTIONARY:
		chunks = {}
	var raw_chunk = Marshalls.base64_to_raw(str(message.get("payload_b64", "")))
	if raw_chunk.size() <= 0:
		return {}
	chunks[chunk_index] = raw_chunk
	entry["chunks"] = chunks
	entry["last_msec"] = now
	_incoming_p2p_chunks[key] = entry
	if chunks.size() < chunk_count:
		return {}
	var full_payload = PoolByteArray()
	for i in range(chunk_count):
		if not chunks.has(i):
			return {}
		var part = chunks[i]
		if typeof(part) != TYPE_RAW_ARRAY:
			return {}
		full_payload.append_array(part)
	_incoming_p2p_chunks.erase(key)
	var original_bytes = int(entry.get("original_bytes", 0))
	if original_bytes > 0 and full_payload.size() != original_bytes:
		return {}
	var text = full_payload.get_string_from_utf8()
	var parsed = parse_json(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func _prune_stale_p2p_json_chunks(now: int) -> void:
	var stale = []
	for key in _incoming_p2p_chunks.keys():
		var entry = _incoming_p2p_chunks.get(key, {})
		if typeof(entry) != TYPE_DICTIONARY:
			stale.append(key)
			continue
		var last_msec = int(entry.get("last_msec", entry.get("created_msec", now)))
		if now - last_msec > P2P_JSON_CHUNK_TTL_MSEC:
			stale.append(key)
	for key in stale:
		_incoming_p2p_chunks.erase(key)


func _steam_networking_send_ok(result) -> bool:
	if typeof(result) == TYPE_BOOL:
		return bool(result)
	if typeof(result) == TYPE_INT or typeof(result) == TYPE_REAL:
		return int(result) == 1
	if typeof(result) == TYPE_DICTIONARY:
		for key in ["result", "status", "code", "response"]:
			if result.has(key):
				var value = result[key]
				if typeof(value) == TYPE_BOOL:
					return bool(value)
				if typeof(value) == TYPE_INT or typeof(value) == TYPE_REAL:
					return int(value) == 1
		return false
	return false


func _steam_networking_result_name(result) -> String:
	if typeof(result) == TYPE_BOOL:
		return "bool_true" if bool(result) else "bool_false"
	if typeof(result) == TYPE_DICTIONARY:
		for key in ["result", "status", "code", "response"]:
			if result.has(key):
				return _steam_networking_result_name(result[key])
		return "dictionary_without_result"
	if typeof(result) != TYPE_INT and typeof(result) != TYPE_REAL:
		return "unknown_type"

	var code = int(result)
	var names = {
		0: "k_EResultNone",
		1: "k_EResultOK",
		2: "k_EResultFail",
		3: "k_EResultNoConnection",
		5: "k_EResultInvalidPassword",
		6: "k_EResultLoggedInElsewhere",
		7: "k_EResultInvalidProtocolVer",
		8: "k_EResultInvalidParam",
		9: "k_EResultFileNotFound",
		10: "k_EResultBusy",
		11: "k_EResultInvalidState",
		12: "k_EResultInvalidName",
		13: "k_EResultInvalidEmail",
		14: "k_EResultDuplicateName",
		15: "k_EResultAccessDenied",
		16: "k_EResultTimeout",
		17: "k_EResultBanned",
		18: "k_EResultAccountNotFound",
		19: "k_EResultInvalidSteamID",
		20: "k_EResultServiceUnavailable",
		21: "k_EResultNotLoggedOn",
		22: "k_EResultPending",
		23: "k_EResultEncryptionFailure",
		24: "k_EResultInsufficientPrivilege",
		25: "k_EResultLimitExceeded",
		26: "k_EResultRevoked",
		27: "k_EResultExpired",
		28: "k_EResultAlreadyRedeemed",
		29: "k_EResultDuplicateRequest",
		30: "k_EResultAlreadyOwned",
		31: "k_EResultIPNotFound",
		32: "k_EResultPersistFailed",
		33: "k_EResultLockingFailed",
		34: "k_EResultLogonSessionReplaced",
		35: "k_EResultConnectFailed",
		36: "k_EResultHandshakeFailed",
		37: "k_EResultIOFailure",
		38: "k_EResultRemoteDisconnect",
		39: "k_EResultShoppingCartNotFound",
		40: "k_EResultBlocked",
		41: "k_EResultIgnored",
		42: "k_EResultNoMatch",
		43: "k_EResultAccountDisabled",
		44: "k_EResultServiceReadOnly",
		45: "k_EResultAccountNotFeatured",
		46: "k_EResultAdministratorOK",
		47: "k_EResultContentVersion",
		48: "k_EResultTryAnotherCM",
		49: "k_EResultPasswordRequiredToKickSession",
		50: "k_EResultAlreadyLoggedInElsewhere",
		51: "k_EResultSuspended",
		52: "k_EResultCancelled",
		53: "k_EResultDataCorruption",
		54: "k_EResultDiskFull",
		55: "k_EResultRemoteCallFailed",
		56: "k_EResultPasswordUnset",
		57: "k_EResultExternalAccountUnlinked",
		58: "k_EResultPSNTicketInvalid",
		59: "k_EResultExternalAccountAlreadyLinked",
		60: "k_EResultRemoteFileConflict"
	}
	return str(names.get(code, "k_EResultUnknown_" + str(code)))


func _get_p2p_channel_for_message_type(msg_type: String) -> int:
	if msg_type == "lobby_ping_request" or msg_type == "lobby_ping_response":
		return P2P_CHANNEL_LOBBY_BROWSER
	if msg_type == "battle_input" or msg_type == "battle_aim" or msg_type == "battle_snapshot" or msg_type == "battle_reliable_events" or msg_type == "battle_terminal_state" or msg_type == "damage_claim_batch" or msg_type == "player_hp_state" or msg_type == "player_state" or msg_type == "entity_kill_claim" or msg_type == "boss_damage_report" or msg_type == "material_hit" or msg_type == "material_death" or msg_type == "dlc_pickups" or msg_type == "pickup_claim" or msg_type == "battle_entity_resync_request":
		return P2P_CHANNEL_BATTLE
	return P2P_CHANNEL_MENU


func _on_network_messages_session_request(remote_steam_id = 0) -> void:
	var steam_id = _extract_steam_id_value(remote_steam_id)
	if _steam != null and _steam_has_method("acceptSessionWithUser") and steam_id != "" and steam_id != "0":
		var ok = _steam.acceptSessionWithUser(int(steam_id))
		_accepted_p2p_sessions[steam_id] = ok


func _on_network_messages_session_failed(remote_steam_id = 0, session_error = 0, end_reason = 0, debug_message = "") -> void:
	# GodotSteam builds using ISteamNetworkingMessages can emit this signal with
	# either two or four arguments. Keep the signature wide enough so a failed
	# session does not throw and leave the Client stuck on the joining overlay.
	var steam_id = _extract_steam_id_value(remote_steam_id)
	if steam_id == "" and typeof(session_error) == TYPE_DICTIONARY:
		steam_id = _extract_steam_id_value(session_error)

	if steam_id == "" or steam_id == "0" or steam_id == _self_steam_id:
		return

	_reset_steam_messages_session_with_peer(steam_id, "session_failed")

	if not _session_active:
		return

	if _is_game_host():
		if _member_list_has_steam_id(steam_id):
			_remember_host_remote_id(steam_id)
			var connection = _connection_by_peer_key.get(steam_id, {})
			if not connection.empty() and connection.get("transport") == _steam_transport and not connection.has("phase_recovery_pending"):
				connection["phase_recovery_pending"] = OS.get_ticks_msec()
	else:
		var host_id = _get_game_host_steam_id()
		if host_id != "" and steam_id == host_id:
			_start_client_hello_retry()
			call_deferred("_send_client_hello_to_host")


func _poll_end_run_intercept() -> void:
	if not _has_active_online_session() or not _is_in_end_run_scene():
		_end_run_intercept_scene_id = 0
		_end_run_intercept_restart_button_id = 0
		_end_run_intercept_new_run_button_id = 0
		_end_run_intercept_exit_button_id = 0
		return
	if _is_game_host() and _retry_wave_ending_context_key != "":
		# A reliable End packet can arrive before a client's RetryWave is visible.
		# Repeat the final decision while results are open so that client can catch up.
		_broadcast_retry_wave_state(false)
	var scene = get_tree().current_scene
	if not _is_live_node(scene):
		return
	var restart_button = _get_end_run_button(scene, "RestartButton")
	var new_run_button = _get_end_run_button(scene, "NewRunButton")
	var exit_button = _get_end_run_button(scene, "ExitButton")
	var scene_id = scene.get_instance_id()
	var restart_id = restart_button.get_instance_id() if _is_live_node(restart_button) else 0
	var new_run_id = new_run_button.get_instance_id() if _is_live_node(new_run_button) else 0
	var exit_id = exit_button.get_instance_id() if _is_live_node(exit_button) else 0
	var changed = scene_id != _end_run_intercept_scene_id or restart_id != _end_run_intercept_restart_button_id or new_run_id != _end_run_intercept_new_run_button_id or exit_id != _end_run_intercept_exit_button_id
	if changed:
		_end_run_intercept_scene_id = scene_id
		_end_run_intercept_restart_button_id = restart_id
		_end_run_intercept_new_run_button_id = new_run_id
		_end_run_intercept_exit_button_id = exit_id

	# Restart repeats the same build without the synchronized character-selection
	# handshake, so it is intentionally unavailable online. Host gets New Run and
	# Return to Lobby; clients only get Return to Lobby.
	if _is_live_node(restart_button):
		restart_button.set("disabled", true)
		if restart_button is CanvasItem:
			restart_button.visible = false
		if restart_button is Control:
			restart_button.focus_mode = Control.FOCUS_NONE

	if _is_live_node(new_run_button):
		var host_can_start_new_run = _is_game_host()
		new_run_button.set("disabled", not host_can_start_new_run)
		if new_run_button is CanvasItem:
			new_run_button.visible = host_can_start_new_run
		if new_run_button is Control:
			new_run_button.focus_mode = Control.FOCUS_ALL if host_can_start_new_run else Control.FOCUS_NONE

	if _is_live_node(exit_button):
		_disable_custom_button_auto_translation(exit_button)
		exit_button.text = _ui_text("return_to_lobby")
		exit_button.set("disabled", false)
		if exit_button is CanvasItem:
			exit_button.visible = true
		if exit_button is Control:
			exit_button.focus_mode = Control.FOCUS_ALL
		if exit_button.is_connected("pressed", scene, "_on_ExitButton_pressed"):
			exit_button.disconnect("pressed", scene, "_on_ExitButton_pressed")
		if not exit_button.is_connected("pressed", self, "_on_online_end_run_exit_pressed"):
			exit_button.connect("pressed", self, "_on_online_end_run_exit_pressed")

	if changed and not _is_game_host() and _is_live_node(exit_button) and exit_button is Control:
		exit_button.call_deferred("grab_focus")


func _get_end_run_button(scene: Node, button_name: String) -> Node:
	if not _is_live_node(scene):
		return null
	var button = scene.find_node(button_name, true, false)
	return button if _is_live_node(button) else null


func _on_online_end_run_exit_pressed() -> void:
	var scene = get_tree().current_scene
	if not _is_live_node(scene) or not _is_in_end_run_scene():
		return
	leave_lobby()
	if _is_live_node(scene) and scene.has_method("_on_ExitButton_pressed"):
		scene._on_ExitButton_pressed()
		return
	RunData.reset()
	get_tree().change_scene(MenuData.title_screen_scene)


func _poll_online_flow_lifecycle() -> void:
	if not _session_active or not _online_flow_started:
		return

	var menu_sync = _get_menu_sync_manager()
	if menu_sync == null or not menu_sync.has_method("get_current_menu_screen"):
		return

	var screen = str(menu_sync.get_current_menu_screen())
	if _is_in_active_online_run_scene():
		_lock_online_run_slots("active_run_scene")
		_online_flow_left_since_msec = 0
		return

	if _is_in_end_run_scene():
		# Results are still part of the online session. Keep the lobby alive so the Host
		# can start a new run and restage all connected clients to character selection.
		_online_flow_left_since_msec = 0
		return

	if screen == "character_selection":
		_handle_online_character_selection_restage_after_new_run()
		_online_flow_left_since_msec = 0
		return

	var valid = screen == "weapon_selection" or screen == "difficulty_selection" or screen == "game" or screen.find("shop") != -1
	if valid:
		_online_flow_left_since_msec = 0
		return

	var now = OS.get_ticks_msec()
	if _online_run_slots_locked and not _is_scene_definitely_outside_online_run():
		_online_flow_left_since_msec = 0
		return

	if _online_flow_left_since_msec == 0:
		_online_flow_left_since_msec = now
		return

	if now - _online_flow_left_since_msec >= 1200:
		leave_lobby()


func _handle_online_character_selection_restage_after_new_run() -> void:
	# BaseEndRun._on_NewRunButton_pressed() calls RunData.reset(), which shrinks the
	# run back to SOLO/P1 before changing to CharacterSelection. During the previous
	# battle/shop we intentionally locked online slot mutation, so without this
	# restage pass the Host keeps the lock, never rebuilds P0/P2 from the Steam
	# lobby, and clients never receive a fresh character setup for the next run.
	if not _session_active:
		return

	if not _is_game_host():
		# Client layouts are rebuilt from the next host_character_setup. Make sure the
		# old battle/shop lock does not make OnlinePlayerSlotManager reject it.
		if _online_run_slots_locked:
			_unlock_online_run_slots()
			_sync_slot_manager_lock_flag()
		return

	var current = get_tree().current_scene
	var scene_id = current.get_instance_id() if current != null else 0
	var needs_restage = _online_run_slots_locked or _host_character_selection_slots_need_resync()
	if not needs_restage:
		return
	if scene_id != 0 and _last_online_character_selection_restage_scene_id == scene_id and not _online_run_slots_locked:
		return

	_unlock_online_run_slots()
	_sync_slot_manager_lock_flag()
	_reset_game_start_sync_state()
	_last_online_character_selection_restage_scene_id = scene_id
	_clear_retry_wave_sync_state("new_run_character_selection")
	_last_broadcast_selection_key = ""
	_sent_character_setup_key_by_steam_id.clear()
	_sent_weapon_setup_key_by_steam_id.clear()
	_sent_scene_transition_key_by_steam_id.clear()
	_last_battle_snapshot_send_msec = 0
	_last_battle_snapshot_sent_tick_by_steam_id.clear()
	_last_battle_reliable_sent_key_by_steam_id.clear()
	_last_battle_terminal_state_key_by_steam_id.clear()
	_last_battle_terminal_state_msec_by_steam_id.clear()

	# The slot layout can be stale even when Steam membership itself is unchanged.
	# Force one host-side sync so P0 and any remote placeholders are rebuilt.
	_refresh_lobby_members(true)
	_send_host_phase_messages_to_all(true)
	_broadcast_selection_state(true)


func _host_character_selection_slots_need_resync() -> bool:
	if not _is_game_host() or not _session_active:
		return false

	var remote_ids = _get_remote_ids_for_host_sync()
	var target_count = remote_ids.size() + max(1, _get_host_local_player_count_for_capacity())
	if RunData.get_player_count() < target_count:
		return true
	if CoopService.connected_players.size() < target_count:
		return true

	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("get_player_index_for_steam_id"):
		for steam_id_value in remote_ids:
			var steam_id = str(steam_id_value)
			if steam_id == "" or steam_id == "0":
				continue
			if int(slot_manager.get_player_index_for_steam_id(steam_id)) < 0:
				return true

	return false


func _is_game_host() -> bool:
	if _online_role == "host":
		return true
	if _online_role == "client":
		return false
	return _is_lobby_owner and (_game_host_steam_id == "" or _game_host_steam_id == _self_steam_id)


func _has_active_online_session() -> bool:
	return _session_active or _pending_lan_join or _pending_join_lobby_id != 0 or _client_join_requested_lobby_id != 0


func _update_online_session_runtime_flag() -> void:
	var tree = get_tree()
	if tree == null or tree.root == null:
		return
	tree.root.set_meta("brotato_online_session_active", _has_active_online_session())


func _get_game_host_steam_id() -> String:
	if _game_host_steam_id != "" and _game_host_steam_id != "0":
		return _game_host_steam_id
	var lobby_host = _read_lobby_game_host_steam_id()
	if lobby_host != "":
		_game_host_steam_id = lobby_host
		return _game_host_steam_id
	return _get_lobby_owner_id()


func _read_lobby_game_host_steam_id() -> String:
	if _steam == null or _lobby_id == 0 or not _steam_has_method("getLobbyData"):
		return ""
	var value = str(_steam.getLobbyData(_lobby_id, "host"))
	if value == "0":
		return ""
	return value


func _sync_slot_manager_lock_flag() -> void:
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("set_online_run_slots_locked"):
		slot_manager.set_online_run_slots_locked(_should_freeze_online_run_slots())


func _lock_online_run_slots(reason: String = "") -> void:
	if _online_run_slots_locked:
		return
	_online_run_slots_locked = true
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("set_online_run_slots_locked"):
		slot_manager.set_online_run_slots_locked(true)


func _unlock_online_run_slots() -> void:
	if not _online_run_slots_locked:
		var slot_manager_probe = _get_slot_manager()
		if slot_manager_probe != null and slot_manager_probe.has_method("set_online_run_slots_locked"):
			slot_manager_probe.set_online_run_slots_locked(false)
		return
	_online_run_slots_locked = false
	var slot_manager = _get_slot_manager()
	if slot_manager != null and slot_manager.has_method("set_online_run_slots_locked"):
		slot_manager.set_online_run_slots_locked(false)


func _should_freeze_online_run_slots() -> bool:
	if _is_in_official_coop_resume_scene():
		var identity = _get_identity_manager()
		if identity != null and identity.guards_resume(get_tree().current_scene):
			# Staging is mutable until the identity transaction commits. Afterwards
			# protect the final ordering during the deferred transition to the shop.
			return not identity.is_resume_pending() and _online_run_slots_locked
		return false
	return _online_run_slots_locked or _is_in_active_online_run_scene()


func _is_in_game_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	return str(current.filename) == "res://main.tscn"


func _clear_non_game_ui_button_refs() -> void:
	_lobby_toggle_button = null
	_lobby_toggle_panel = null
	_main_menu_online_button = null
	_main_menu_online_button_parent = null
	_character_invite_button = null
	_character_invite_button_parent = null
	_character_lobby_status_label = null
	_continue_invite_button = null
	_continue_invite_button_parent = null
	_continue_lobby_status_label = null
	_joining_overlay = null
	_joining_overlay_parent = null
	_joining_overlay_label = null
	_joining_overlay_active = false


func _is_selection_state_broadcast_screen(screen: String) -> bool:
	return screen == "character_selection" or screen == "weapon_selection" or screen == "difficulty_selection"


func _is_in_shop_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	if filename.find("/shop") != -1 or filename.find("shop/") != -1:
		return true
	if node_name.find("shop") != -1:
		return true
	return false


func _is_in_active_online_run_scene() -> bool:
	# coop_resume.tscn is still Brotato's official player-reconnect gate, not the
	# mutable online run/shop itself. Remote placeholders must still be insertable
	# there so the vanilla CoopResume scene can advance to CoopShop.
	return _is_in_game_scene() or (_is_in_shop_scene() and not _is_in_official_coop_resume_scene())


func _is_in_end_run_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	if filename.find("end_run") != -1 or filename.find("endrun") != -1:
		return true
	return node_name.find("endrun") != -1 or node_name.find("end_run") != -1


func _is_scene_definitely_outside_online_run() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	if filename.find("title_screen") != -1 or node_name.find("title") != -1:
		return true
	if filename.find("character_selection") != -1 or filename.find("weapon_selection") != -1 or filename.find("difficulty_selection") != -1:
		return true
	return false


func _current_scene_desc() -> String:
	var current = get_tree().current_scene
	if current == null:
		return "null"
	return str(current.name) + "|" + str(current.filename)


func _is_host_at_character_selection_for_lobby() -> bool:
	var menu_sync = _get_menu_sync_manager()
	if menu_sync != null and menu_sync.has_method("get_current_menu_screen"):
		if str(menu_sync.get_current_menu_screen()) == "character_selection":
			return true

	return _is_character_selection_scene()


func _is_character_selection_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	return filename.find("character_selection") != -1 or node_name.find("characterselection") != -1


func _get_character_run_options_panel(current: Node = null) -> Node:
	if current == null:
		current = get_tree().current_scene
	if current == null:
		return null
	if _lobby_toggle_panel != null and is_instance_valid(_lobby_toggle_panel) and _lobby_toggle_panel.is_inside_tree():
		return _lobby_toggle_panel
	return current.get_node_or_null("MarginContainer/VBoxContainer/DescriptionContainer/RunOptionsPanel")


func _get_character_run_options_container(panel: Node) -> Node:
	if panel == null:
		return null
	return panel.get_node_or_null("MarginContainer/VBoxContainer/VBoxContainer")


func _poll_joining_overlay() -> void:
	var now = OS.get_ticks_msec()
	if now - _last_joining_overlay_ui_poll_msec < 100:
		return
	_last_joining_overlay_ui_poll_msec = now
	_update_joining_overlay_state()


func _update_joining_overlay_state() -> void:
	var current = get_tree().current_scene
	if current == null or _is_in_game_scene():
		_remove_joining_overlay()
		return

	if not _should_show_joining_overlay():
		_remove_joining_overlay()
		return

	if _joining_overlay_parent != current or _joining_overlay == null or not is_instance_valid(_joining_overlay):
		_remove_joining_overlay()
		_ensure_joining_overlay(current)

	if _joining_overlay != null and is_instance_valid(_joining_overlay):
		_update_joining_overlay_layout(_joining_overlay)
		_joining_overlay.visible = true
		_joining_overlay_active = true
		if _joining_overlay_label != null and is_instance_valid(_joining_overlay_label):
			_joining_overlay_label.text = _get_joining_overlay_text()
		if _joining_overlay.get_parent() != null:
			_joining_overlay.get_parent().move_child(_joining_overlay, _joining_overlay.get_parent().get_child_count() - 1)
		if _joining_overlay is Control:
			var cancel_button = _joining_overlay.get_node_or_null("Center/Panel/VBox/Cancel")
			if cancel_button != null:
				cancel_button.visible = _joining_overlay_can_cancel()
				if cancel_button.visible and not cancel_button.has_focus():
					cancel_button.grab_focus()


func _should_show_joining_overlay() -> bool:
	if _is_in_game_scene() or _is_in_end_run_scene():
		# EndRun is a valid connected phase. Never cover its result controls with the
		# join/reconnect blocker, even if a stale hello-retry timer is still active.
		return false

	# Host path: main-menu 好友联机 just changed to character-selection and is still
	# creating/preparing the Steam lobby. Block the newly visible P1 selection UI.
	if _main_menu_online_start_pending:
		return true
	if _lobby_toggle_pending_create and not _lobby_toggle_close_after_create:
		return true

	# A saved-run assignment is a hard gate even if the client was previously
	# on a menu that would otherwise count as a usable online scene.
	if _client_is_waiting_for_resume_assignment():
		return true

	# Client path: Steam join was requested, or lobby was joined but host setup / scene
	# apply has not reached an online menu yet. Block the local main menu while waiting.
	if _pending_join_lobby_id != 0 or _client_join_requested_lobby_id != 0:
		return true
	if _online_role == "client" and _session_active:
		if _client_hello_retry_active:
			return true
		if not _is_client_in_usable_online_scene():
			return true

	return false


func _is_client_in_usable_online_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	if _is_in_game_scene():
		return true
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	if filename.find("character_selection") != -1 or node_name.find("characterselection") != -1:
		return true
	if filename.find("weapon_selection") != -1 or node_name.find("weaponselection") != -1:
		return true
	if filename.find("difficulty_selection") != -1 or node_name.find("difficultyselection") != -1:
		return true
	if filename.find("coop_resume") != -1 or node_name.find("coopresume") != -1 or node_name.find("coop_resume") != -1:
		return true
	if filename.find("shop") != -1 or node_name.find("shop") != -1:
		return true
	if _is_in_end_run_scene():
		return true
	return false


func _client_is_waiting_for_resume_assignment() -> bool:
	if not _session_active or _online_role != "client":
		return false
	if _client_resume_assignment_pending:
		return true
	if _lobby_id != 0 and _steam != null and _steam_has_method("getLobbyData"):
		return str(_steam.getLobbyData(_lobby_id, "resume_assignment_pending")) == "1"
	return false


func _joining_overlay_can_cancel() -> bool:
	return _online_role == "client" or _pending_join_lobby_id != 0 or _client_join_requested_lobby_id != 0 or _pending_lan_join


func _cancel_joining_overlay() -> void:
	if not _joining_overlay_can_cancel():
		return
	leave_lobby()
	_remove_joining_overlay()
	var scene = get_tree().current_scene
	if scene != null and str(scene.filename) != str(MenuData.title_screen_scene):
		get_tree().change_scene(MenuData.title_screen_scene)


func _get_joining_overlay_text() -> String:
	if _client_is_waiting_for_resume_assignment():
		return _ui_text("joining_overlay_assignment")
	if _online_role == "client" or _pending_join_lobby_id != 0 or _client_join_requested_lobby_id != 0:
		return _ui_text("joining_overlay_client")
	return _ui_text("joining_overlay_host")


func _ensure_joining_overlay(parent: Node) -> void:
	if parent == null:
		return

	var existing = parent.get_node_or_null("BrotatoOnlineJoiningOverlay")
	if existing != null and is_instance_valid(existing):
		_joining_overlay = existing
		_joining_overlay_parent = parent
		_joining_overlay_label = existing.get_node_or_null("Center/Panel/VBox/Label")
		return

	var overlay = Control.new()
	overlay.name = "BrotatoOnlineJoiningOverlay"
	overlay.pause_mode = Node.PAUSE_MODE_PROCESS
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.focus_mode = Control.FOCUS_ALL
	_update_joining_overlay_layout(overlay)

	var shade = ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0, 0, 0, 0.58)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.anchor_left = 0.0
	shade.anchor_top = 0.0
	shade.anchor_right = 1.0
	shade.anchor_bottom = 1.0
	shade.margin_left = 0
	shade.margin_top = 0
	shade.margin_right = 0
	shade.margin_bottom = 0
	overlay.add_child(shade)

	var center = CenterContainer.new()
	center.name = "Center"
	center.mouse_filter = Control.MOUSE_FILTER_STOP
	center.anchor_left = 0.0
	center.anchor_top = 0.0
	center.anchor_right = 1.0
	center.anchor_bottom = 1.0
	center.margin_left = 0
	center.margin_top = 0
	center.margin_right = 0
	center.margin_bottom = 0
	overlay.add_child(center)

	var panel = PanelContainer.new()
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.rect_min_size = Vector2(360, 165)
	center.add_child(panel)

	var vertical = VBoxContainer.new()
	vertical.name = "VBox"
	panel.add_child(vertical)

	var label = Label.new()
	label.name = "Label"
	label.text = _get_joining_overlay_text()
	label.align = Label.ALIGN_CENTER
	label.valign = Label.VALIGN_CENTER
	label.autowrap = true
	label.clip_text = false
	label.rect_min_size = Vector2(320, 100)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.focus_mode = Control.FOCUS_NONE
	label.hint_tooltip = ""
	if _main_menu_online_button != null and is_instance_valid(_main_menu_online_button) and _main_menu_online_button is Control:
		if _main_menu_online_button.has_font("font"):
			label.add_font_override("font", _main_menu_online_button.get_font("font"))
		if _main_menu_online_button.has_color("font_color"):
			label.add_color_override("font_color", _main_menu_online_button.get_color("font_color"))
	vertical.add_child(label)

	var cancel = Button.new()
	cancel.name = "Cancel"
	cancel.text = _ui_text("joining_overlay_cancel")
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.visible = _joining_overlay_can_cancel()
	cancel.connect("pressed", self, "_cancel_joining_overlay")
	vertical.add_child(cancel)

	parent.add_child(overlay)
	parent.move_child(overlay, parent.get_child_count() - 1)
	_joining_overlay = overlay
	_joining_overlay_parent = parent
	_joining_overlay_label = label
	_joining_overlay_active = true


func _update_joining_overlay_layout(overlay: Node) -> void:
	if overlay == null or not (overlay is Control):
		return
	overlay.anchor_left = 0.0
	overlay.anchor_top = 0.0
	overlay.anchor_right = 1.0
	overlay.anchor_bottom = 1.0
	overlay.margin_left = 0
	overlay.margin_top = 0
	overlay.margin_right = 0
	overlay.margin_bottom = 0


func _remove_joining_overlay() -> void:
	_joining_overlay_active = false
	if _joining_overlay != null and is_instance_valid(_joining_overlay):
		_joining_overlay.queue_free()
	_joining_overlay = null
	_joining_overlay_parent = null
	_joining_overlay_label = null


func _get_character_coop_button(panel: Node = null) -> Node:
	if panel == null:
		panel = _get_character_run_options_panel()
	if panel == null:
		return null
	return panel.get_node_or_null("MarginContainer/VBoxContainer/VBoxContainer/CoopButton")


func _get_continue_player_info_container(current: Node = null) -> Node:
	if current == null:
		current = get_tree().current_scene
	if current == null:
		return null
	return current.get_node_or_null("MarginContainer/VBoxContainer/MarginContainer/VBoxContainer/PlayerInfoContainer")


func _should_show_character_lobby_status_label() -> bool:
	# Character-selection status is intentionally hidden for normal local/solo entry.
	# Show it only after the user has started the online flow or the lobby state is actionable.
	return _main_menu_online_start_pending or _lobby_toggle_pending_create or _session_active or _online_role != "none" or _last_lobby_create_failed_result != 0


func _get_lobby_status_text() -> String:
	var creating = _lobby_toggle_pending_create and not _lobby_toggle_close_after_create
	if creating and not _session_active:
		return _ui_text("status_creating_steam")

	if _main_menu_online_start_pending and not _session_active:
		return _ui_text("status_preparing")

	if _lobby_toggle_pending_create and _lobby_toggle_close_after_create:
		return _ui_text("status_close_after_creation")

	if _session_active:
		var count = get_session_member_count()
		var text = _ui_text("status_open") % [count, MAX_LOBBY_MEMBERS]
		return text

	if _last_lobby_create_failed_result != 0:
		if _last_lobby_create_failed_result == -1:
			return _ui_text("status_failed_steam_not_ready")
		if _last_lobby_create_failed_result == -2:
			return _ui_text("status_failed_api_unavailable")
		return _ui_text("status_failed_code") % _last_lobby_create_failed_result

	return _ui_text("status_closed")


func _setup_lobby_status_label(label: Label, visual_source: Control = null) -> void:
	if label == null:
		return
	label.focus_mode = Control.FOCUS_NONE
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = false
	label.autowrap = true
	label.align = Label.ALIGN_RIGHT
	label.valign = Label.VALIGN_CENTER
	label.rect_min_size = Vector2(320, 44)
	label.hint_tooltip = ""
	if visual_source != null and is_instance_valid(visual_source):
		if visual_source.has_font("font"):
			label.add_font_override("font", visual_source.get_font("font"))
		if visual_source.has_color("font_color"):
			label.add_color_override("font_color", visual_source.get_color("font_color"))


func _ensure_character_lobby_status_label(parent: Node) -> void:
	if parent == null:
		return

	# This label is injected as a direct child of the current character-selection scene.
	# Do not recursively scan the scene tree here; the UI poll already has the scene root.
	var existing = parent.get_node_or_null("BrotatoOnlineSteamLobbyStatusLabel")

	if existing != null and is_instance_valid(existing):
		if existing is Label:
			_character_lobby_status_label = existing
			_setup_lobby_status_label(_character_lobby_status_label, _character_invite_button)
		return

	var label = Label.new()
	label.name = "BrotatoOnlineSteamLobbyStatusLabel"
	_setup_lobby_status_label(label, _character_invite_button)
	parent.add_child(label)
	_character_lobby_status_label = label
	_update_character_lobby_status_label_layout(parent)
	_update_character_lobby_status_label_state()


func _update_character_lobby_status_label_layout(parent: Node) -> void:
	if parent == null or _character_lobby_status_label == null or not is_instance_valid(_character_lobby_status_label):
		return
	if not (_character_lobby_status_label is Control):
		return

	var label = _character_lobby_status_label
	label.anchor_left = 1.0
	label.anchor_right = 1.0
	label.anchor_top = 0.0
	label.anchor_bottom = 0.0
	label.margin_left = -365
	label.margin_right = -25
	label.margin_top = 30
	label.margin_bottom = 86

	if _character_invite_button != null and is_instance_valid(_character_invite_button) and _character_invite_button is Control:
		label.margin_bottom = _character_invite_button.margin_top - 6
		label.margin_top = label.margin_bottom - 56


func _update_character_lobby_status_label_state() -> void:
	if _character_lobby_status_label == null or not is_instance_valid(_character_lobby_status_label):
		return
	if not _should_show_character_lobby_status_label():
		_character_lobby_status_label.visible = false
		_character_lobby_status_label.hint_tooltip = ""
		return
	_character_lobby_status_label.text = _get_lobby_status_text()
	_character_lobby_status_label.visible = true
	_character_lobby_status_label.hint_tooltip = ""


func _ensure_continue_lobby_status_label(parent: Node) -> void:
	if parent == null:
		return

	# This label is injected as a direct child of the current coop-resume scene.
	# Do not recursively scan the scene tree here; the UI poll already has the scene root.
	var existing = parent.get_node_or_null("BrotatoOnlineSteamContinueLobbyStatusLabel")

	if existing != null and is_instance_valid(existing):
		if existing is Label:
			_continue_lobby_status_label = existing
			_setup_lobby_status_label(_continue_lobby_status_label, _continue_invite_button)
		return

	var label = Label.new()
	label.name = "BrotatoOnlineSteamContinueLobbyStatusLabel"
	_setup_lobby_status_label(label, _continue_invite_button)
	parent.add_child(label)
	_continue_lobby_status_label = label
	_update_continue_lobby_status_label_layout(parent)
	_update_continue_lobby_status_label_state()


func _update_continue_lobby_status_label_layout(parent: Node) -> void:
	if parent == null or _continue_lobby_status_label == null or not is_instance_valid(_continue_lobby_status_label):
		return
	if not (_continue_lobby_status_label is Control):
		return

	var label = _continue_lobby_status_label
	label.anchor_left = 1.0
	label.anchor_right = 1.0
	label.anchor_top = 0.0
	label.anchor_bottom = 0.0
	label.margin_left = -365
	label.margin_right = -25
	label.margin_top = 154
	label.margin_bottom = 210

	if _continue_invite_button != null and is_instance_valid(_continue_invite_button) and _continue_invite_button is Control:
		label.margin_top = _continue_invite_button.margin_bottom + 6
		label.margin_bottom = label.margin_top + 56


func _update_continue_lobby_status_label_state() -> void:
	if _continue_lobby_status_label == null or not is_instance_valid(_continue_lobby_status_label):
		return
	_continue_lobby_status_label.text = _get_lobby_status_text()
	_continue_lobby_status_label.visible = true
	_continue_lobby_status_label.hint_tooltip = ""


func _poll_character_invite_button() -> void:
	var now = OS.get_ticks_msec()
	if now - _last_character_invite_button_ui_poll_msec < 250:
		return
	_last_character_invite_button_ui_poll_msec = now

	var current = get_tree().current_scene
	if current == null or not _is_character_selection_scene():
		_character_invite_button = null
		_character_invite_button_parent = null
		_character_lobby_status_label = null
		return

	var should_show_status = _should_show_character_lobby_status_label()
	if _character_invite_button_parent != current or _character_invite_button == null or not is_instance_valid(_character_invite_button):
		_character_invite_button_parent = current
		_ensure_character_invite_button(current)

	if should_show_status and (_character_lobby_status_label == null or not is_instance_valid(_character_lobby_status_label)):
		_ensure_character_lobby_status_label(current)

	_update_character_invite_button_layout(current)
	if _character_lobby_status_label != null and is_instance_valid(_character_lobby_status_label):
		_update_character_lobby_status_label_layout(current)
	_update_character_invite_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_invite_button_state()
	_update_continue_lobby_status_label_state()


func _ensure_character_invite_button(parent: Node) -> void:
	if parent == null:
		return

	# The injected invite button is a direct child of the character-selection scene.
	# Avoid recursive lookup on every scene re-entry.
	var existing = parent.get_node_or_null("BrotatoOnlineSteamInviteButton")

	if existing != null and is_instance_valid(existing):
		existing.hint_tooltip = ""
		_disable_custom_button_auto_translation(existing)
		_character_invite_button = existing
		if not _character_invite_button.is_connected("pressed", self, "_on_character_invite_button_pressed"):
			_character_invite_button.connect("pressed", self, "_on_character_invite_button_pressed")
		return

	var button = Button.new()
	button.name = "BrotatoOnlineSteamInviteButton"
	button.text = _ui_text("invite_friend")
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.hint_tooltip = ""
	button.clip_text = true
	button.align = 1
	button.rect_min_size = Vector2(190, 58)
	_disable_custom_button_auto_translation(button)

	var style_source = _get_character_coop_button(_get_character_run_options_panel(parent))
	if style_source != null and is_instance_valid(style_source):
		if style_source.has_font("font"):
			button.add_font_override("font", style_source.get_font("font"))
		if style_source.has_stylebox("hover_pressed"):
			button.add_stylebox_override("hover_pressed", style_source.get_stylebox("hover_pressed"))
		if style_source.has_stylebox("pressed"):
			button.add_stylebox_override("pressed", style_source.get_stylebox("pressed"))
		if style_source.has_stylebox("hover"):
			button.add_stylebox_override("hover", style_source.get_stylebox("hover"))
		if style_source.has_stylebox("normal"):
			button.add_stylebox_override("normal", style_source.get_stylebox("normal"))
		if style_source.has_color("font_color"):
			button.add_color_override("font_color", style_source.get_color("font_color"))

	parent.add_child(button)
	button.connect("pressed", self, "_on_character_invite_button_pressed")
	_character_invite_button = button
	_update_character_invite_button_layout(parent)
	_update_character_invite_button_state()
	_update_continue_invite_button_state()


func _update_character_invite_button_layout(parent: Node) -> void:
	if parent == null or _character_invite_button == null or not is_instance_valid(_character_invite_button):
		return
	if not (_character_invite_button is Control):
		return

	var button = _character_invite_button
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0
	button.margin_left = -245
	button.margin_right = -25
	button.margin_top = 92
	button.margin_bottom = 150

	var panel = _get_character_run_options_panel(parent)
	if panel != null and is_instance_valid(panel) and panel is Control:
		var y = panel.rect_global_position.y - 74
		if y > 80:
			button.margin_top = y
			button.margin_bottom = y + 58


func _update_character_invite_button_state() -> void:
	if _character_invite_button == null or not is_instance_valid(_character_invite_button):
		return
	_character_invite_button.hint_tooltip = ""
	if _lobby_toggle_pending_create:
		_character_invite_button.text = _ui_text("creating")
		_character_invite_button.disabled = true
	elif _session_active and _lobby_id == 0 and not _is_game_host():
		_character_invite_button.text = _ui_text("lan_room_active")
		_character_invite_button.disabled = true
	else:
		_character_invite_button.text = _ui_text("invite_friend")
		_character_invite_button.disabled = false


func _on_character_invite_button_pressed() -> void:
	if _lobby_id != 0:
		open_invite_overlay()
		return

	if _lobby_toggle_pending_create:
		_open_invite_overlay_after_create = true
		return

	if not _is_host_at_character_selection_for_lobby():
		return

	create_lobby_and_invite(true)


func _poll_continue_invite_button() -> void:
	var now = OS.get_ticks_msec()
	if now - _last_continue_invite_button_ui_poll_msec < 250:
		return
	_last_continue_invite_button_ui_poll_msec = now

	var current = get_tree().current_scene
	if current == null or not _is_in_official_coop_resume_scene():
		_continue_invite_button = null
		_continue_invite_button_parent = null
		_continue_lobby_status_label = null
		return

	if _continue_invite_button_parent != current or _continue_invite_button == null or not is_instance_valid(_continue_invite_button):
		_continue_invite_button_parent = current
		_ensure_continue_invite_button(current)
		_ensure_continue_lobby_status_label(current)

	_update_continue_invite_button_layout(current)
	_update_continue_lobby_status_label_layout(current)
	_update_continue_invite_button_state()
	_update_continue_lobby_status_label_state()


func _ensure_continue_invite_button(parent: Node) -> void:
	if parent == null:
		return

	# The injected continue invite button is a direct child of the coop-resume scene.
	# Avoid recursive lookup on every scene re-entry.
	var existing = parent.get_node_or_null("BrotatoOnlineSteamContinueInviteButton")

	if existing != null and is_instance_valid(existing):
		existing.hint_tooltip = ""
		_disable_custom_button_auto_translation(existing)
		_continue_invite_button = existing
		if not _continue_invite_button.is_connected("pressed", self, "_on_continue_invite_button_pressed"):
			_continue_invite_button.connect("pressed", self, "_on_continue_invite_button_pressed")
		return

	var button = Button.new()
	button.name = "BrotatoOnlineSteamContinueInviteButton"
	button.text = _ui_text("invite_friend")
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.hint_tooltip = ""
	button.clip_text = true
	button.align = 1
	button.rect_min_size = Vector2(190, 58)
	_disable_custom_button_auto_translation(button)

	if _character_invite_button != null and is_instance_valid(_character_invite_button):
		_copy_button_visuals(_character_invite_button, button)
	else:
		var info_panel = _get_continue_player_info_container(parent)
		if info_panel != null and is_instance_valid(info_panel):
			if info_panel.has_stylebox("panel"):
				button.add_stylebox_override("normal", info_panel.get_stylebox("panel"))

	parent.add_child(button)
	button.connect("pressed", self, "_on_continue_invite_button_pressed")
	_continue_invite_button = button
	_update_continue_invite_button_layout(parent)
	_update_continue_invite_button_state()


func _copy_button_visuals(source: Control, target: Control) -> void:
	if source == null or target == null:
		return
	if source.has_font("font"):
		target.add_font_override("font", source.get_font("font"))
	if source.has_stylebox("hover_pressed"):
		target.add_stylebox_override("hover_pressed", source.get_stylebox("hover_pressed"))
	if source.has_stylebox("pressed"):
		target.add_stylebox_override("pressed", source.get_stylebox("pressed"))
	if source.has_stylebox("hover"):
		target.add_stylebox_override("hover", source.get_stylebox("hover"))
	if source.has_stylebox("normal"):
		target.add_stylebox_override("normal", source.get_stylebox("normal"))
	if source.has_color("font_color"):
		target.add_color_override("font_color", source.get_color("font_color"))


func _update_continue_invite_button_layout(parent: Node) -> void:
	if parent == null or _continue_invite_button == null or not is_instance_valid(_continue_invite_button):
		return
	if not (_continue_invite_button is Control):
		return

	var button = _continue_invite_button
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0
	button.margin_left = -245
	button.margin_right = -25
	button.margin_top = 92
	button.margin_bottom = 150

	var player_info = _get_continue_player_info_container(parent)
	if player_info != null and is_instance_valid(player_info) and player_info is Control:
		var y = player_info.rect_global_position.y - 100
		if y > 80:
			button.margin_top = y
			button.margin_bottom = y + 58


func _update_continue_invite_button_state() -> void:
	if _continue_invite_button == null or not is_instance_valid(_continue_invite_button):
		return

	_continue_invite_button.hint_tooltip = ""
	var creating = _lobby_toggle_pending_create and not _lobby_toggle_close_after_create
	_continue_invite_button.visible = true
	if creating:
		_continue_invite_button.text = _ui_text("creating")
		_continue_invite_button.disabled = true
	elif _lobby_id != 0:
		_continue_invite_button.text = _ui_text("invite_friend")
		_continue_invite_button.disabled = false
	elif _session_active:
		_continue_invite_button.text = _ui_text("invite_friend") if _is_game_host() else _ui_text("lan_room_active")
		_continue_invite_button.disabled = not _is_game_host()
	elif _last_lobby_create_failed_result != 0:
		_continue_invite_button.text = _ui_text("recreate_lobby")
		_continue_invite_button.disabled = false
	else:
		_continue_invite_button.text = _ui_text("create_lobby")
		_continue_invite_button.disabled = false


func _on_continue_invite_button_pressed() -> void:
	if _lobby_id != 0:
		open_invite_overlay()
		return

	if _lobby_toggle_pending_create:
		_open_invite_overlay_after_create = true
		return

	if not _is_host_in_official_coop_continue_resume_scene():
		return

	create_lobby_and_invite(true)


func _poll_lobby_toggle_button() -> void:
	var now = OS.get_ticks_msec()
	if now - _last_lobby_toggle_ui_poll_msec < 250:
		return
	_last_lobby_toggle_ui_poll_msec = now

	var current = get_tree().current_scene
	if current == null or not _is_character_selection_scene():
		_lobby_toggle_button = null
		_lobby_toggle_panel = null
		return

	var panel = _get_character_run_options_panel(current)
	if panel == null:
		_lobby_toggle_button = null
		_lobby_toggle_panel = null
		return

	if _lobby_toggle_panel != panel or _lobby_toggle_button == null or not is_instance_valid(_lobby_toggle_button):
		_lobby_toggle_panel = panel
		_ensure_lobby_toggle_button(panel)

	_update_lobby_toggle_button_state()


func _ensure_lobby_toggle_button(panel: Node) -> void:
	var existing = panel.get_node_or_null("BrotatoOnlineSteamLobbyButton")

	if existing != null and is_instance_valid(existing):
		existing.hint_tooltip = ""
		_disable_custom_button_auto_translation(existing)
		_lobby_toggle_button = existing
		if not _lobby_toggle_button.is_connected("toggled", self, "_on_lobby_toggle_button_toggled"):
			_lobby_toggle_button.connect("toggled", self, "_on_lobby_toggle_button_toggled")
		return

	var coop_button = _get_character_coop_button(panel)
	var parent = null
	if coop_button != null:
		parent = coop_button.get_parent()
	if parent == null:
		parent = _get_character_run_options_container(panel)
	if parent == null:
		return

	var button = CheckButton.new()
	button.name = "BrotatoOnlineSteamLobbyButton"
	button.text = _ui_text("friend_join_toggle")
	button.clip_text = true
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.hint_tooltip = ""
	button.rect_min_size = Vector2(260, 70)
	_disable_custom_button_auto_translation(button)

	if coop_button != null and is_instance_valid(coop_button):
		button.rect_min_size = coop_button.rect_min_size
		button.size_flags_horizontal = coop_button.size_flags_horizontal
		button.size_flags_vertical = coop_button.size_flags_vertical
		if coop_button.has_font("font"):
			button.add_font_override("font", coop_button.get_font("font"))
		if coop_button.has_stylebox("hover_pressed"):
			button.add_stylebox_override("hover_pressed", coop_button.get_stylebox("hover_pressed"))
		if coop_button.has_stylebox("pressed"):
			button.add_stylebox_override("pressed", coop_button.get_stylebox("pressed"))
		if coop_button.has_stylebox("hover"):
			button.add_stylebox_override("hover", coop_button.get_stylebox("hover"))
		if coop_button.has_stylebox("normal"):
			button.add_stylebox_override("normal", coop_button.get_stylebox("normal"))
		if coop_button.has_color("font_color"):
			button.add_color_override("font_color", coop_button.get_color("font_color"))

	parent.add_child(button)
	if coop_button != null and coop_button.get_parent() == parent:
		var target_index = coop_button.get_index() + 1
		parent.move_child(button, target_index)

	button.connect("toggled", self, "_on_lobby_toggle_button_toggled")
	_lobby_toggle_button = button
	_update_lobby_toggle_button_state()


func _on_lobby_toggle_button_toggled(button_pressed: bool) -> void:
	if _lobby_toggle_signal_guard:
		return

	if button_pressed:
		if _lobby_id != 0:
			_setup_join_presence()
			_update_lobby_toggle_button_state()
			return
		_lobby_toggle_close_after_create = false
		create_lobby_and_invite()
		return

	if _lobby_toggle_pending_create:
		_lobby_toggle_close_after_create = true
		_update_lobby_toggle_button_state()
		_update_character_lobby_status_label_state()
		_update_continue_lobby_status_label_state()
		return

	if _lobby_id != 0 or _has_active_online_session():
		leave_lobby()
	else:
		_clear_join_presence()
	_update_lobby_toggle_button_state()
	_update_character_lobby_status_label_state()
	_update_continue_lobby_status_label_state()


func _update_lobby_toggle_button_state() -> void:
	if _lobby_toggle_button == null or not is_instance_valid(_lobby_toggle_button):
		return

	_lobby_toggle_signal_guard = true
	_lobby_toggle_button.pressed = (_session_active or _lobby_toggle_pending_create) and not _lobby_toggle_close_after_create
	_lobby_toggle_button.disabled = false
	_lobby_toggle_button.text = _ui_text("friend_join_toggle")
	_lobby_toggle_button.hint_tooltip = ""
	_lobby_toggle_signal_guard = false


func _get_main_menu_root(current: Node = null) -> Node:
	if current == null:
		current = get_tree().current_scene
	if current == null:
		return null

	# Running the MainMenu scene directly in the editor uses MainMenu itself as
	# current_scene. A normal game boot keeps it below the persistent menu root.
	if str(current.name).to_lower() == "mainmenu":
		return current

	var nested_main_menu = current.get_node_or_null("Menus/MainMenu")
	if nested_main_menu != null and is_instance_valid(nested_main_menu):
		return nested_main_menu

	# Keep one additional fixed-layout compatibility path for menu wrappers.
	nested_main_menu = current.get_node_or_null("MainMenu")
	if nested_main_menu != null and is_instance_valid(nested_main_menu):
		return nested_main_menu

	return null


func _is_main_menu_scene(current: Node = null) -> bool:
	return _get_main_menu_root(current) != null


func _poll_main_menu_online_button() -> void:
	var now = OS.get_ticks_msec()
	if now - _last_main_menu_online_ui_poll_msec < 250:
		return
	_last_main_menu_online_ui_poll_msec = now

	var current = get_tree().current_scene
	var main_menu = _get_main_menu_root(current)
	if main_menu == null:
		_main_menu_online_button = null
		_main_menu_online_button_parent = null
		return

	var start_button = main_menu.get_node_or_null("MarginContainer/VBoxContainer/HBoxContainer/ButtonsLeft/StartButton")
	if start_button == null or not is_instance_valid(start_button):
		_main_menu_online_button = null
		_main_menu_online_button_parent = null
		return

	var parent = start_button.get_parent()
	if parent == null or str(parent.name) != "ButtonsLeft":
		_main_menu_online_button = null
		_main_menu_online_button_parent = null
		return

	if _main_menu_online_button_parent != parent or _main_menu_online_button == null or not is_instance_valid(_main_menu_online_button):
		_main_menu_online_button_parent = parent
		_ensure_main_menu_online_button(start_button)

	_update_main_menu_online_button_state()


func _ensure_main_menu_online_button(start_button: Node) -> void:
	if start_button == null:
		return
	var parent = start_button.get_parent()
	if parent == null:
		return

	var existing = parent.get_node_or_null("BrotatoOnlineMainMenuOnlineButton")
	if existing != null and is_instance_valid(existing):
		existing.hint_tooltip = ""
		_disable_custom_button_auto_translation(existing)
		_main_menu_online_button = existing
		if not _main_menu_online_button.is_connected("pressed", self, "_on_main_menu_online_button_pressed"):
			_main_menu_online_button.connect("pressed", self, "_on_main_menu_online_button_pressed")
		_update_main_menu_online_button_layout(parent, start_button, existing)
		return

	var button = Button.new()
	button.name = "BrotatoOnlineMainMenuOnlineButton"
	button.text = _ui_text("main_menu_online")
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = start_button.size_flags_horizontal
	button.size_flags_vertical = start_button.size_flags_vertical
	button.rect_min_size = Vector2(start_button.rect_min_size.x, 65)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.hint_tooltip = ""
	button.clip_text = true
	button.align = 0
	button.expand_icon = true
	_disable_custom_button_auto_translation(button)

	if start_button.get_script() != null:
		button.set_script(start_button.get_script())
	if start_button.has_font("font"):
		button.add_font_override("font", start_button.get_font("font"))
	if start_button.has_stylebox("hover_pressed"):
		button.add_stylebox_override("hover_pressed", start_button.get_stylebox("hover_pressed"))
	if start_button.has_stylebox("pressed"):
		button.add_stylebox_override("pressed", start_button.get_stylebox("pressed"))
	if start_button.has_stylebox("hover"):
		button.add_stylebox_override("hover", start_button.get_stylebox("hover"))
	if start_button.has_stylebox("normal"):
		button.add_stylebox_override("normal", start_button.get_stylebox("normal"))
	if start_button.has_color("font_color"):
		button.add_color_override("font_color", start_button.get_color("font_color"))

	parent.add_child(button)
	parent.move_child(button, start_button.get_index() + 1)
	button.connect("pressed", self, "_on_main_menu_online_button_pressed")
	_main_menu_online_button = button
	_update_main_menu_online_button_layout(parent, start_button, button)
	_update_main_menu_online_button_state()


func _update_main_menu_online_button_layout(parent: Node, start_button: Node, online_button: Node) -> void:
	if parent == null or start_button == null or online_button == null:
		return
	if parent.has_method("add_constant_override"):
		parent.add_constant_override("separation", 6)

	for child in parent.get_children():
		if not (child is Control):
			continue
		if str(child.name) == "empty_space":
			child.hide()
			child.rect_min_size = Vector2(0, 0)
			continue
		var min_size = child.rect_min_size
		if min_size.y > 65:
			min_size.y = 65
		child.rect_min_size = min_size

	var profile_button = parent.get_node_or_null("ProfileButton")
	var browser_button = parent.get_node_or_null("BrotatoOnlinePublicLobbyBrowserButton")
	var continue_button = parent.get_node_or_null("ContinueButton")
	var quit_button = parent.get_node_or_null("QuitButton")

	if start_button is Control:
		start_button.focus_neighbour_bottom = start_button.get_path_to(online_button)
		if continue_button != null and continue_button is Control and continue_button.visible:
			start_button.focus_neighbour_top = start_button.get_path_to(continue_button)
	if online_button is Control:
		online_button.focus_neighbour_top = online_button.get_path_to(start_button)
		if browser_button != null and browser_button is Control:
			online_button.focus_neighbour_bottom = online_button.get_path_to(browser_button)
		elif profile_button != null and profile_button is Control:
			online_button.focus_neighbour_bottom = online_button.get_path_to(profile_button)
		online_button.focus_neighbour_left = start_button.focus_neighbour_left
		online_button.focus_neighbour_right = start_button.focus_neighbour_right
	if browser_button != null and browser_button is Control:
		browser_button.focus_neighbour_top = browser_button.get_path_to(online_button)
		browser_button.focus_neighbour_left = online_button.focus_neighbour_left
		browser_button.focus_neighbour_right = online_button.focus_neighbour_right
		if profile_button != null and profile_button is Control:
			browser_button.focus_neighbour_bottom = browser_button.get_path_to(profile_button)
	if profile_button != null and profile_button is Control:
		if browser_button != null and browser_button is Control:
			profile_button.focus_neighbour_top = profile_button.get_path_to(browser_button)
		else:
			profile_button.focus_neighbour_top = profile_button.get_path_to(online_button)
	if continue_button != null and continue_button is Control:
		continue_button.focus_neighbour_bottom = start_button.get_path()
	if quit_button != null and quit_button is Control:
		if continue_button != null and continue_button is Control and continue_button.visible:
			quit_button.focus_neighbour_bottom = continue_button.get_path()
		else:
			quit_button.focus_neighbour_bottom = start_button.get_path()


func _update_main_menu_online_button_state() -> void:
	if _main_menu_online_button == null or not is_instance_valid(_main_menu_online_button):
		return

	if _lobby_toggle_pending_create:
		_main_menu_online_button.text = _ui_text("creating")
		_main_menu_online_button.hint_tooltip = ""
	elif _session_active:
		_main_menu_online_button.text = _ui_text("main_menu_online")
		_main_menu_online_button.hint_tooltip = ""
	else:
		_main_menu_online_button.text = _ui_text("main_menu_online")
		_main_menu_online_button.hint_tooltip = ""

	_main_menu_online_button.disabled = false


func _on_main_menu_online_button_pressed() -> void:
	_main_menu_online_start_pending = true
	_main_menu_online_start_deadline_msec = OS.get_ticks_msec() + 6000

	if MusicManager != null:
		MusicManager.tween(-5)
	ProgressData.start_activity()
	var _error = get_tree().change_scene(MenuData.character_selection_scene)


func _poll_main_menu_online_start_pending() -> void:
	if not _main_menu_online_start_pending:
		return

	var now = OS.get_ticks_msec()
	if now > _main_menu_online_start_deadline_msec:
		_main_menu_online_start_pending = false
		return

	if not _is_character_selection_scene():
		return

	_ensure_character_selection_coop_enabled()

	if not _is_host_at_character_selection_for_lobby():
		return

	if _session_active:
		_setup_join_presence()
		_main_menu_online_start_pending = false
		_update_lobby_toggle_button_state()
		return

	if not _lobby_toggle_pending_create:
		create_lobby_and_invite()
	_main_menu_online_start_pending = false


func _ensure_character_selection_coop_enabled() -> void:
	var current = get_tree().current_scene
	if current == null:
		return

	var coop_button = _get_character_coop_button(_get_character_run_options_panel(current))
	if coop_button != null and is_instance_valid(coop_button) and bool(coop_button.pressed):
		return

	if current.has_method("_play_mode_init"):
		current.call("_play_mode_init", RunData.PlayMode.COOP, false)
	elif coop_button != null and is_instance_valid(coop_button):
		coop_button.pressed = true
		if coop_button.has_signal("toggled"):
			coop_button.emit_signal("toggled", true)

	if coop_button != null and is_instance_valid(coop_button):
		coop_button.pressed = true

func _poll_official_continue_auto_lobby() -> void:
	if not AUTO_CREATE_LOBBY_ON_OFFICIAL_COOP_CONTINUE:
		return
	var identity = _get_identity_manager()
	if identity != null and identity.wants_offline_resume(get_tree().current_scene):
		return
	if _session_active or _lobby_toggle_pending_create or _online_role == "client":
		_official_continue_auto_lobby_armed = false
		_official_continue_auto_lobby_first_seen_msec = 0
		return
	if not _is_host_in_official_coop_continue_resume_scene():
		_official_continue_auto_lobby_armed = false
		_official_continue_auto_lobby_first_seen_msec = 0
		return

	var current = get_tree().current_scene
	var scene_id = current.get_instance_id() if current != null else 0
	if scene_id != 0 and scene_id == _official_continue_auto_lobby_done_for_scene_id:
		return

	if not _official_continue_auto_lobby_armed:
		_official_continue_auto_lobby_armed = true
		_official_continue_auto_lobby_first_seen_msec = OS.get_ticks_msec()
		return

	if OS.get_ticks_msec() - _official_continue_auto_lobby_first_seen_msec < OFFICIAL_COOP_CONTINUE_AUTO_LOBBY_DELAY_MSEC:
		return

	_official_continue_auto_lobby_done_for_scene_id = scene_id
	_official_continue_auto_lobby_armed = false
	_official_continue_auto_lobby_first_seen_msec = 0
	create_lobby_and_invite(false)


func _can_create_lobby_from_current_scene() -> bool:
	if _is_host_at_character_selection_for_lobby():
		return true
	if _is_host_in_official_coop_continue_resume_scene():
		return true
	return false


func _is_host_in_official_coop_continue_resume_scene() -> bool:
	if _online_role == "client":
		return false
	if RunData == null or not bool(RunData.is_coop_run):
		return false
	var current = get_tree().current_scene
	if current == null:
		return false
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	if filename == "res://ui/menus/shop/coop_resume.tscn" or filename.find("coop_resume") != -1:
		return true
	return node_name.find("coopresume") != -1 or node_name.find("coop_resume") != -1


func _is_in_official_coop_resume_scene() -> bool:
	var current = get_tree().current_scene
	if current == null:
		return false
	var filename = str(current.filename).to_lower()
	var node_name = str(current.name).to_lower()
	return filename == "res://ui/menus/shop/coop_resume.tscn" or filename.find("coop_resume") != -1 or node_name.find("coopresume") != -1 or node_name.find("coop_resume") != -1


func _official_continue_players_ready() -> bool:
	var identity = _get_identity_manager()
	if identity != null and identity.is_resume_pending():
		return false
	if RunData == null or CoopService == null:
		return true
	var required = int(RunData.get_player_count())
	if required <= 1:
		return true
	return CoopService.connected_players.size() >= required


func _find_node_recursive(root: Node, node_name: String) -> Node:
	if root == null:
		return null
	if root.name == node_name:
		return root
	for child in root.get_children():
		if child is Node:
			var found = _find_node_recursive(child, node_name)
			if found != null:
				return found
	return null


func _handle_shortcuts() -> void:
	var now = OS.get_ticks_msec()
	if now - _last_key_time < 500:
		return

	# Only F6 is kept as a user-facing shortcut.
	# Non-F6 debug shortcuts and modifier variants are intentionally disabled.
	if Input.is_key_pressed(KEY_F6):
		_last_key_time = now
		create_lobby_and_invite()
		return


func _check_launch_join_args() -> void:
	if _checked_launch_args:
		return
	_checked_launch_args = true

	var args = OS.get_cmdline_args()
	var parsed_lobby_id = _parse_lobby_id_from_args(args)
	if parsed_lobby_id == 0:
		return

	join_lobby(parsed_lobby_id)


func _poll_startup_main_menu_ready() -> void:
	if _startup_main_menu_ready:
		return

	var tree = get_tree()
	if tree == null:
		return
	var current = tree.current_scene
	if current == null:
		return

	var start_button = _find_node_recursive(current, "StartButton")
	if start_button == null or not is_instance_valid(start_button):
		return
	var parent = start_button.get_parent()
	if parent == null or str(parent.name) != "ButtonsLeft":
		return

	# This is a one-way boot barrier. Do not close it again when leaving the main
	# menu, otherwise an invite received from another game screen would be blocked.
	_startup_main_menu_ready = true


func _consume_startup_join_if_ready() -> void:
	if not _startup_main_menu_ready or _startup_pending_join_lobby_id == 0:
		return

	var lobby_to_join = _startup_pending_join_lobby_id
	_startup_pending_join_lobby_id = 0
	join_lobby(lobby_to_join)


func _consume_pending_join_if_ready() -> void:
	if _pending_join_lobby_id == 0:
		return

	if not _ensure_steam_ready():
		return

	var lobby_to_join = _pending_join_lobby_id
	_pending_join_lobby_id = 0
	join_lobby(lobby_to_join)


func _parse_lobby_id_from_args(args: Array) -> int:
	for i in range(args.size()):
		var arg = str(args[i]).strip_edges()
		if arg == "+connect_lobby" and i + 1 < args.size():
			return _normalize_lobby_id(args[i + 1])

		# Only explicit lobby arguments may trigger a launch join. Other launchers
		# pass unrelated parameters containing digits that Godot int() also accepts.
		if not arg.begins_with(LOBBY_CONNECT_PREFIX) and not arg.begins_with("connect_lobby:") and not arg.begins_with("lobby:"):
			continue

		var parsed_from_arg = _parse_lobby_id_from_connect_string(arg)
		if parsed_from_arg != 0:
			return parsed_from_arg

	return 0


func _parse_lobby_id_from_connect_string(connect_string: String) -> int:
	var s = connect_string.strip_edges()
	if s == "":
		return 0

	if s.begins_with(LOBBY_CONNECT_PREFIX):
		return _normalize_lobby_id(s.substr(LOBBY_CONNECT_PREFIX.length(), s.length()))

	if s.begins_with("connect_lobby:"):
		return _normalize_lobby_id(s.substr("connect_lobby:".length(), s.length()))

	if s.begins_with("lobby:"):
		return _normalize_lobby_id(s.substr("lobby:".length(), s.length()))

	if s.find("+connect_lobby") != -1:
		var parts = s.split(" ", false)
		for i in range(parts.size()):
			if parts[i] == "+connect_lobby" and i + 1 < parts.size():
				return _normalize_lobby_id(parts[i + 1])

	return _normalize_lobby_id(s)


func _make_lobby_connect_string(lobby_id) -> String:
	return LOBBY_CONNECT_PREFIX + str(lobby_id)


func _normalize_lobby_id(value) -> int:
	var s = str(value).strip_edges()
	if s == "" or s == "0":
		return 0

	# Godot 3 int is 64-bit on the target builds used by Brotato/GodotSteam.
	# If this ever truncates on a specific build, keep lobby_id as String and pass String to joinLobby instead.
	return int(s)


func _get_steam_const(name: String, fallback: int) -> int:
	if _steam == null:
		return fallback

	if name == "LOBBY_TYPE_PRIVATE":
		return 0
	if name == "LOBBY_TYPE_FRIENDS_ONLY":
		return 1
	if name == "LOBBY_TYPE_PUBLIC":
		return 2

	return fallback


func _get_menu_sync_manager() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineMenuSyncManager")


func _get_slot_manager() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineOnlinePlayerSlotManager")


func _get_online_input_manager() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineOnlineInputManager")


func _get_brotato_online_api() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineAPI")


func _get_quick_chat_manager() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineQuickChatWheel")


func _local_custom_quick_chat_disabled() -> bool:
	var parent = get_parent()
	if parent == null:
		return false
	var settings = parent.get_node_or_null("BrotatoOnlineModSettingsManager")
	if settings != null and settings.has_method("get_disable_custom_quick_chat_enabled"):
		return bool(settings.call("get_disable_custom_quick_chat_enabled"))
	return false


func _get_state_snapshot_manager() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineStateSnapshot")


func _get_battle_replica_manager() -> Node:
	var parent = get_parent()
	if parent == null:
		return null
	return parent.get_node_or_null("BrotatoOnlineBattleReplicaManager")


func _get_player_removal_manager() -> Node:
	return get_parent().get_node_or_null("BrotatoOnlinePlayerRemovalManager")


func detach_kicked_peer(peer_key: String, rejection: Dictionary = {}) -> void:
	if not _is_game_host() or not _session_remote_peer_keys.has(peer_key):
		return
	_host_unconfirmed_game_start_by_peer.erase(peer_key)
	_host_game_start_recovery_sent_msec.erase(peer_key)
	_host_game_start_recovery_attempts_by_peer.erase(peer_key)
	_host_pending_battle_catchup_by_peer.erase(peer_key)
	_drop_pending_p2p_sends_for_target(peer_key)
	var notice = rejection.duplicate()
	notice["msg_type"] = "player_kicked"
	_send_p2p_json(peer_key, notice, true)
	var connection = _connection_by_peer_key.get(peer_key, {}).duplicate()
	_kicked_departing_peer_keys[peer_key] = true
	_session_remote_peer_keys.erase(peer_key)
	_host_known_remote_ids.erase(peer_key)
	_accepted_p2p_sessions.erase(peer_key)
	_remove_player_connection(peer_key)
	_pending_received_menu_focus_by_sender.erase(peer_key)
	_pending_received_menu_focus_order.erase(peer_key)
	_seen_client_hello_by_steam_id.erase(peer_key)
	_player_list_enabled_by_peer_key.erase(peer_key)
	_host_game_start_ack_by_steam_id.erase(peer_key)
	_host_game_start_ready_by_steam_id.erase(peer_key)
	_retry_wave_ready_by_steam_id.erase(peer_key)
	if not _pending_host_game_start.empty():
		var remotes = _pending_host_game_start.get("remote_ids", [])
		remotes.erase(peer_key)
	# Give reliable notice time to flush; never close a newer connection on rejoin.
	get_tree().create_timer(1.0).connect("timeout", self, "_finish_kicked_peer_disconnect", [peer_key, connection, _online_session_generation], CONNECT_ONESHOT)
	_publish_session_metadata()


func _finish_kicked_peer_disconnect(peer_key: String, connection: Dictionary, generation: int) -> void:
	if generation != _online_session_generation or not _kicked_departing_peer_keys.has(peer_key):
		return
	var current = _connection_by_peer_key.get(peer_key, {})
	if current.get("transport", null) != connection.get("transport", null) or current.get("peer", null) != connection.get("peer", null):
		return
	var transport = connection.get("transport", null)
	var peer = connection.get("peer", null)
	if transport != null and is_instance_valid(transport):
		_connection_by_peer_key.erase(peer_key)
		_peer_key_by_connection.erase(_connection_lookup_key(transport, peer))
		_drop_pending_p2p_sends_for_target(peer_key)
		transport.close_peer(peer)
		if transport == _lan_transport:
			_kicked_departing_peer_keys.erase(peer_key)


func reset_after_player_roster_change() -> void:
	_reset_game_start_sync_state()
	_reset_battle_transient_caches_for_scene_restart("player_removed")
	_pending_p2p_chunk_sends.clear()
	_incoming_p2p_chunks.clear()
	_pending_received_menu_focus_by_sender.clear()
	_pending_received_menu_focus_order.clear()
	_last_broadcast_selection_key = ""
	_sent_character_setup_key_by_steam_id.clear()
	_sent_weapon_setup_key_by_steam_id.clear()
	_sent_scene_transition_key_by_steam_id.clear()
	_host_scene_transition_payload_cache_key = ""
	_host_scene_transition_payload_cache_state = {}
	_connections.clear()
	for peer_key in _session_remote_peer_keys:
		_refresh_player_connection(str(peer_key))
		_mark_full_item_list_scene_sync_required(str(peer_key), "player_removed")
