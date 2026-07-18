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
