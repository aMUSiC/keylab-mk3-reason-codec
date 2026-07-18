-- ===== BEGIN 00M_Header.lua =====
--[[
	Surface:	Arturia KeyLab mk3 - MIDI
	Developer:	Sotiris "aMUSiC" Varotsis
	Version:	1.0
	Date:		2026/04/09
]]
-- ===== END 00M_Header.lua =====

-- ===== BEGIN 10M_State.lua =====
--[[ STATE ]]
-- ===== END 10M_State.lua =====

-- ===== BEGIN 20M_ItemsAndInputs.lua =====
local ITEMS = {
    {name="Keyboard", input="keyboard"},
    {name="Channel Pressure", input="value", min=0, max=127},
    {name="Mod Wheel", input="value", min=0, max=127},
    {name="Pitch Bend", input="value", min=0, max=16384},
    {name="Expression", input="value", min=0, max=127},
    {name="Breath", input="value", min=0, max=127},
    {name="Damper Pedal", input="value", min=0, max=127},    
}

for i=0,127 do
    local item_name="MIDI CC " .. i
    table.insert(ITEMS,{name=item_name,input="value",output="value",min=0,max=127})
end

local INPUTS = {
    {pattern="e? xx yy", name="Pitch Bend", value="y*128 + x"},
    {pattern="b? 01 xx", name="Mod Wheel"},
    {pattern="b? 0b xx", name="Expression"},
    {pattern="b? 02 xx", name="Breath"},
    {pattern="d? xx", name="Channel Pressure"},
    {pattern="b? 40 xx", name="Damper Pedal"},
    {pattern="<100x>? yy zz", name="Keyboard"},    
}

for i=0,127 do
    local pattern_data = "b? " .. string.format("%02x", i) .. " xx"
    local item_name = "MIDI CC " .. i
    table.insert(INPUTS, { pattern = pattern_data, name = item_name })
end
-- ===== END 20M_ItemsAndInputs.lua =====

-- ===== BEGIN 30M_DefaultsAndMappings.lua =====
--[[ DEFAULTS ]]
-- ===== END 30M_DefaultsAndMappings.lua =====

-- ===== BEGIN 40M_Utils.lua =====
--[[UTILS]]
-- ===== END 40M_Utils.lua =====

-- ===== BEGIN 50M_MidiBuilders.lua =====
--[[MIDI BUILDERS]]
-- ===== END 50M_MidiBuilders.lua =====

-- ===== BEGIN 60M_OutputLogic.lua =====
--[[OUTPUT LOGIC]]
-- ===== END 60M_OutputLogic.lua =====

-- ===== BEGIN 70M_RemoteCallbacks.lua =====
function remote_init(manufacturer, model)
	remote.define_items(ITEMS)
	remote.define_auto_inputs(INPUTS)
end

function remote_probe(manufacturer, model, prober)
	assert(manufacturer == "Arturia")
	assert(model == "KeyLab 88 mk3 MIDI" or model == "KeyLab 61 mk3 MIDI")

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
-- ===== END 70M_RemoteCallbacks.lua =====
