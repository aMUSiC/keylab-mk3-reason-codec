--[ REMOTE FUNCTIONS ]--

-- Registers all Remote items and auto-input patterns, then builds lookup maps
-- used by the rest of the codec during runtime.
function remote_init(manufacturer, model)
	remote.define_items(ITEMS)
	remote.define_auto_inputs(INPUTS)
	build_index_maps()
	build_local_momentary_led_map()
end

-- Probes MIDI ports to find a KeyLab mk3 DAW port pair by sending a standard
-- identity request and matching Arturia's identity reply.
function remote_probe(manufacturer, model, prober)
	assert(manufacturer == "Arturia")
	assert(model == "KeyLab 88 mk3 DAW" or model == "KeyLab 61 mk3 DAW")

	local request_events = {
		remote.make_midi("f0 7e 7f 06 01 f7")
	}

	local response_mask = "f0 7e ?? 06 02 00 20 6b 02 00 0a 08 7f 7f 7f 7f f7"

	local function match_events(mask, events)
		for _, event in ipairs(events) do
			if remote.match_midi(mask, event) ~= nil then
				return true
			end
		end
		return false
	end

	local results = {}
	local used_in_ports = {}

	for out_port_index = 1, prober.out_ports do
		prober.midi_send_function(out_port_index, request_events)
		prober.wait_function(50)

		for in_port_index = 1, prober.in_ports do
			local events = prober.midi_receive_function(in_port_index)

			if match_events(response_mask, events) and not used_in_ports[in_port_index] then
				results[#results + 1] = {
					in_ports = { in_port_index },
					out_ports = { out_port_index }
				}
				used_in_ports[in_port_index] = true
			end
		end
	end

	return results
end

-- Resets all runtime-only codec state at the beginning of a session.
local function reset_runtime_state()
	STATE.state = copy_table(DEFAULT_STATE)
	STATE.sent = copy_table(DEFAULT_SENT_STATE)
	init_local_led_state()

	STATE.bank_offset = 0
	STATE.focused_strip = 1
	STATE.screen_dirty = true
	STATE.soft_buttons_dirty = true

	STATE.popup_visible = false
	STATE.popup_expires_at = 0
	STATE.popup_line1 = ""
	STATE.popup_line2 = ""
	STATE.popup_mode = "text"
	STATE.popup_hw_value = 0
	POPUP_ICON = ICON.FADERS

	STATE.selected_channel = 1
	STATE.selected_track_name = ""
	STATE.context_mode = "transport"
	STATE.selected_device = ""
	STATE.target_mode = ""
	STATE.mixer_page = "fader"
	STATE.device_page = 1
	STATE.bank_hint_until = 0
	STATE.deferred_soft_action = nil
	STATE.deferred_soft_context = nil
	STATE.last_popup_input_ms = 0	
end

-- Called by Reason when the codec becomes active for a surface instance.
function remote_prepare_for_use()
	reset_runtime_state()

	return {
		remote.make_midi("f0 00 20 6b 7f 42 00 02 05 01 f7"),
		make_screen_icon_event(
			BOOT_LINE_1,
			BOOT_LINE_2,
			BOOT_ICON,
			1, COLOR.WHITE,
			1, COLOR.GREEN
		)
	}
end

function remote_release_from_use()
	return {
		remote.make_midi("f0 00 20 6b 7f 42 00 02 05 00 f7"),
		make_screen_icon_event(
			BOOT_LINE_1,
			DISCONNECT_LINE,
			BOOT_ICON,
			1, COLOR.WHITE,
			1, COLOR.RED
		)
	}
end

-- Called when Reason auto-feeds the current mapped item value back to the codec.
-- Used here only for popup feedback, not for primary state synchronization.
function remote_on_auto_input(item_index)
	if item_index >= STATE.idx["fader_1"] and item_index <= STATE.idx["fader_8"] then
		local strip = item_index - STATE.idx["fader_1"] + 1
		if STATE.context_mode == "device" then
			show_device_mapped_popup("fader_" .. tostring(strip), STATE.state["fader_" .. tostring(strip)] or 0, true)
		else
			show_fader_popup(strip, STATE.state["fader_" .. tostring(strip)] or 0)
		end
		return
	end

	if item_index == STATE.idx["fader_9"] then
		show_fader_popup(9, STATE.state["fader_9"] or 0)
		return
	end

	if item_index >= STATE.idx["device_encoder_1"] and item_index <= STATE.idx["device_encoder_8"] then
		local strip = item_index - STATE.idx["device_encoder_1"] + 1
		if STATE.context_mode == "device" then
			show_device_mapped_popup("device_encoder_" .. tostring(strip), STATE.state["device_encoder_" .. tostring(strip)] or 0, false)
		else
			show_encoder_popup(strip)
		end
		return
	end

	if item_index == STATE.idx["encoder_9"] then
		show_encoder_popup(9)
		return
	end
end

local function apply_selected_device_name(device_name)
	STATE.selected_device = device_name or ""

	local order = get_device_page_order(STATE.selected_device)
	set_device_page(order[1] or 1, nil)
end

-- Mirrors host state changes into the codec's local cache and updates derived UI
-- state such as focus, context, and current device page.
function remote_set_state(changed_items)
	local should_refresh_screen = false
	local target_mode_changed = false

	local popup_should_be_visible = (now_ms() - (STATE.last_popup_input_ms or 0)) < POPUP_DURATION_MS
	if popup_should_be_visible ~= STATE.popup_visible then
		STATE.popup_visible = popup_should_be_visible
		should_refresh_screen = true
	end

	for _, item_index in ipairs(changed_items) do
		local value_key = VALUE_INDEX_TO_KEY[item_index]
		if value_key ~= nil then
			local value = remote.get_item_value(item_index)
			STATE.state[value_key] = value

			if value_key == "screen_button_5"
					or value_key == "screen_button_6"
					or value_key == "screen_button_7"
					or value_key == "any_track_solo"
					or string.match(value_key, "^mixer_mute_%d$")
					or string.match(value_key, "^mixer_solo_%d$") then
				mark_soft_buttons_dirty()
			end

			if string.match(value_key, "^encoder_%d$")
				or string.match(value_key, "^send_level_%d$")
				or value_key == "mix_level"
				or value_key == "mix_pan"
				or value_key == "mix_width"
				or string.match(value_key, "^eq_")
				or string.match(value_key, "^dyn_")
				or value_key == "input_gain" then
				should_refresh_screen = true

			elseif value_key == "focused_channel" then
				local focused_channel = math.floor(value or 1)
				if focused_channel < 1 then
					focused_channel = 1
				end
				if focused_channel > MAX_FOCUS_CHANNEL then
					focused_channel = MAX_FOCUS_CHANNEL
				end

				local zero_based = focused_channel - 1
				STATE.bank_offset = math.floor(zero_based / 8) * 8
				STATE.focused_strip = (zero_based % 8) + 1
				STATE.selected_channel = focused_channel
				should_refresh_screen = true
				mark_soft_buttons_dirty()
			end
		else
			local text_key = TEXT_INDEX_TO_KEY[item_index]
			if text_key ~= nil then
				STATE.state[text_key] = remote.get_item_text_value(item_index)
				should_refresh_screen = true
			end

			if text_key == "selected_track_name" then
				STATE.selected_track_name = STATE.state[text_key] or ""

			elseif text_key == "device_name" then
				apply_selected_device_name(STATE.state[text_key])

			elseif text_key == "target_mode" then
				STATE.target_mode = STATE.state[text_key] or ""
				target_mode_changed = true
				mark_soft_buttons_dirty()
			end
		end
	end

	STATE.target_mode = STATE.state["target_mode"] or STATE.target_mode or ""
	if target_mode_changed then
		sync_context_from_target_mode(nil)
	end

	if should_refresh_screen then
		mark_screen_dirty()
	end
end

-- Called by Reason whenever the codec may emit outbound MIDI to the surface.
-- This is the single flush point for LEDs, soft buttons, and LCD rendering.
function remote_deliver_midi(max_bytes, port)
	local ret = {}

	append_led_updates(ret)
	append_local_momentary_led_updates(ret)

	if STATE.soft_buttons_dirty then
		append_active_page_soft_buttons(ret)
		STATE.soft_buttons_dirty = false
	end

	if STATE.bank_hint_until ~= 0 and now_ms() >= STATE.bank_hint_until then
		STATE.bank_hint_until = 0
		mark_screen_dirty()
	end

	if STATE.screen_dirty then
		if popup_active() then
			ret[#ret + 1] = render_popup_screen()
		else
			ret[#ret + 1] = render_main_screen()
		end
		STATE.screen_dirty = false
	end

	return ret
end

local function handle_soft_button_midi(event)
	local soft = remote.match_midi("b0 xx ?<???y>", event)
	if soft == nil then
		return false
	end

	local button_id = SOFT_BUTTON_CC_TO_ID[soft.x]
	if button_id == nil then
		return false
	end

	handle_soft_button(button_id, event, soft.y > 0)
	return true
end

local function handle_local_momentary_led_midi(event)
	for _, key in ipairs(LOCAL_MOMENTARY_LED_ORDER) do
		local cfg = LOCAL_MOMENTARY_LED_MAP[key]
		local match = remote.match_midi(string.format("b0 %02x ?<???x>", cfg.cc), event)
		if match ~= nil then
			STATE.local_led_state[key] = (match.x > 0) and 1 or 0
			return true
		end
	end

	return false
end

local function handle_touch_midi(event)
	local touch = remote.match_midi("b0 xx ?<???y>", event)
	if touch == nil or touch.y <= 0 then
		return false
	end

	local strip = TOUCH_CC_TO_STRIP[touch.x]
	if strip == nil then
		return false
	end

	focus_strip(strip, event)
	sync_reason_document_target_group(event)

	if STATE.context_mode == "device" then
		if is_encoder_touch_cc(touch.x) and strip <= 8 then
			show_device_mapped_popup("device_encoder_" .. tostring(strip), STATE.state["device_encoder_" .. tostring(strip)] or 0, false)
			return true
		elseif is_fader_touch_cc(touch.x) then
			show_device_mapped_popup("fader_" .. tostring(strip), STATE.state["fader_" .. tostring(strip)] or 0, true)
			return true
		end
	end

	if is_encoder_touch_cc(touch.x) then
		if strip == 9 then
			show_encoder_popup(9)
		else
			show_encoder_popup(strip)
		end
		return true
	elseif is_fader_touch_cc(touch.x) then
		if strip == 9 then
			show_fader_popup(9, STATE.state["fader_9"] or 0)
		else
			show_fader_popup(strip, STATE.state["fader_" .. tostring(strip)] or 0)
		end
		return true
	end

	return true
end

local function handle_main_encoder_turn_midi(event)
	local main_turn = remote.match_midi("b0 74 xx", event)
	if main_turn == nil then
		return false
	end

	sync_reason_document_target_group(event)

	local delta = main_turn.x - 64
	if delta > 0 then
		emit_button_press("target_next_track", event, true)
	elseif delta < 0 then
		emit_button_press("target_prev_track", event, true)
	end

	return true
end

local function handle_main_encoder_push_midi(event)
	local main_push = remote.match_midi("b0 75 ?<???x>", event)
	if main_push == nil then
		return false
	end

	return true
end

local FADER_INPUT_HANDLERS = {
	route_master_level = function(strip, cc_value, event)
		emit_virtual_control("fader_" .. tostring(strip), cc_value, event)
	end,

	mix_level = function(strip, cc_value, event)
		local scaled = math.floor((cc_value / 127) * 1000 + 0.5)
		emit_virtual_control("mix_level", scaled, event)
	end,

	eq_lmf_freq = function(strip, cc_value, event)
		local scaled = math.floor((cc_value / 127) * 1000 + 0.5)
		emit_virtual_control("eq_lmf_freq", scaled, event)
	end,

	eq_lmf_q = function(strip, cc_value, event)
		local scaled = math.floor((cc_value / 127) * 100 + 0.5)
		emit_virtual_control("eq_lmf_q", scaled, event)
	end,
}

local ENCODER_INPUT_HANDLERS = {
	tempo = function(strip, delta, event)
		emit_virtual_control("encoder_9", delta, event)
	end,

	route_master_pan = function(strip, delta, event)
		emit_virtual_control("encoder_" .. tostring(strip), delta, event)
	end,

	mix_pan = function(strip, delta, event)
		emit_virtual_control("mix_pan", delta, event)
	end,

	mix_width = function(strip, delta, event)
		emit_virtual_control("mix_width", delta, event)
	end,

	input_gain = function(strip, delta, event)
		emit_virtual_control("input_gain", delta, event)
	end,
}

-- Routes a physical fader movement to the currently active virtual control and
-- updates popup feedback immediately using the raw hardware value.
local function handle_fader_input(strip, cc_value, event)
	local route = get_fader_input_route(strip)
	if route == nil then
		return
	end

	if STATE.context_mode == "device" and string.match(route, "^fader_%d+$") then
		show_device_mapped_popup(route, cc_value, true)
		emit_virtual_control(route, cc_value, event)
		return
	end

	show_fader_popup(strip, cc_value)

	local handler = FADER_INPUT_HANDLERS[route]
	if handler ~= nil then
		handler(strip, cc_value, event)
	end
end

-- Routes a physical encoder turn to the currently active virtual control and
-- handles both absolute-style predicted popups and delta-based host input.
local function handle_encoder_input(strip, delta, event)
	local route = get_encoder_input_route(strip)
	if route == nil then
		return
	end

	if string.match(route, "^send_level_%d+$") then
		show_encoder_delta_popup(strip, delta)
		local current_value = STATE.state[route] or 0
		local new_value = clamp(current_value + delta, 0, 127)
		emit_virtual_control(route, new_value, event)
		return
	end

	if STATE.context_mode == "device" and string.match(route, "^device_encoder_%d+$") then
		local current_value = STATE.state[route] or 0
		local predicted = clamp(current_value + delta, 0, 127)
		show_device_mapped_popup(route, predicted, false)
		emit_virtual_control(route, delta, event)
		return
	end

	show_encoder_delta_popup(strip, delta)

	local handler = ENCODER_INPUT_HANDLERS[route]
	if handler ~= nil then
		handler(strip, delta, event)
	end
end

local function handle_cc_value_midi(event)
	local cc_value = remote.match_midi("b0 xx yy", event)
	if cc_value == nil then
		return false
	end

	local fader_strip = FADER_CC_TO_STRIP[cc_value.x]
	if fader_strip ~= nil then
		handle_fader_input(fader_strip, cc_value.y, event)
		return true
	end

	local encoder_strip = ENCODER_CC_TO_STRIP[cc_value.x]
	if encoder_strip ~= nil then
		handle_encoder_input(encoder_strip, cc_value.y - 64, event)
		return true
	end

	return false
end

-- Main MIDI entry point. Returns true only for events that should continue
-- through Remote's default processing path.
function remote_process_midi(event)
	if STATE.deferred_soft_action ~= nil then
		emit_button_press(STATE.deferred_soft_action, event, true)
		emit_button_press(STATE.deferred_soft_action, event, false)
		STATE.deferred_soft_action = nil
		STATE.deferred_soft_context = nil
		return false
	end	
	if handle_soft_button_midi(event) then
		return false
	end

	if handle_local_momentary_led_midi(event) then
		return false
	end

	if handle_touch_midi(event) then
		return false
	end

	if handle_main_encoder_turn_midi(event) then
		return true
	end

	if handle_main_encoder_push_midi(event) then
		return true
	end

	if handle_cc_value_midi(event) then
		return false
	end

	return false
end
