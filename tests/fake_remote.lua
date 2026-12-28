-- Minimal simulation of the Reason Remote host, used to test the codecs without Reason.
-- Usage: local host = new_host("path/to/codec.lua")

local compile = loadstring or load

local function hex_to_bits(char)
	local value, bits = tonumber(char, 16), ""
	for _, weight in ipairs({ 8, 4, 2, 1 }) do
		if value >= weight then
			bits = bits .. "1"
			value = value - weight
		else
			bits = bits .. "0"
		end
	end
	return bits
end

-- Convert a MIDI mask into a string with one character per bit
local function mask_to_bits(mask)
	local bits, in_bits = "", false
	for char in string.gmatch(mask, "[^%s]") do
		if char == "<" then
			in_bits = true
		elseif char == ">" then
			in_bits = false
		elseif in_bits then
			bits = bits .. char
		elseif string.find(char, "[xyz%?]") then
			bits = bits .. string.rep(char, 4)
		else
			bits = bits .. hex_to_bits(char)
		end
	end
	return bits
end

local function match_midi(mask, event)
	local mask_bits, event_bits = mask_to_bits(mask), ""
	for _, byte in ipairs(event) do
		event_bits = event_bits .. mask_to_bits(string.format("%02x", byte))
	end
	if string.len(mask_bits) ~= string.len(event_bits) then
		return nil
	end
	local result = { x = 0, y = 0, z = 0 }
	for i = 1, string.len(mask_bits) do
		local expected, actual = string.sub(mask_bits, i, i), string.sub(event_bits, i, i)
		if result[expected] then
			result[expected] = result[expected] * 2 + tonumber(actual)
		elseif expected ~= "?" and expected ~= actual then
			return nil
		end
	end
	return result
end

local function make_midi(mask, params)
	params = params or {}
	mask = string.gsub(mask, "%s", "")
	for _, name in ipairs({ "x", "y", "z" }) do
		if params[name] then
			mask = string.gsub(mask, name .. name, string.format("%02x", params[name]))
		end
	end
	local event = {}
	for byte in string.gmatch(mask, "..") do
		table.insert(event, (assert(tonumber(byte, 16), "invalid MIDI byte " .. byte)))
	end
	-- in a sysex, everything between F0 and F7 must be a data byte
	for i = 2, #event - 1 do
		assert(event[i] < 128, "invalid sysex data byte")
	end
	return event
end

function new_host(path)
	local host = { time = 10000, items = {}, sent = {}, mapped = {}, changed = {} }
	local index, inputs = {}, {}

	remote = {
		define_items = function(items)
			host.items = items
			for i, item in ipairs(items) do index[item.name] = i end
		end,
		define_auto_inputs = function(list) inputs = list end,
		define_auto_outputs = function(list)
			for _, output in ipairs(list) do assert(index[output.name], output.name) end
		end,
		match_midi = match_midi,
		make_midi = make_midi,
		trace = function() end,
		get_time_ms = function() return host.time end,
		-- seen in Reason 13: false for a mapped item without output
		is_item_enabled = function(i) return host.mapped[i] ~= nil and host.items[i].output ~= nil end,
		get_item_name = function(i) return host.mapped[i] and host.mapped[i].name or "" end,
		get_item_value = function(i)
			assert(host.items[i].output == "value", "no output value for " .. host.items[i].name)
			return host.mapped[i] and host.mapped[i].value or 0
		end,
		get_item_text_value = function(i)
			local item = host.mapped[i]
			return item and (item.text or tostring(item.value)) or ""
		end,
		handle_input = function(msg)
			assert(host.items[msg.item], "unknown item")
			table.insert(host.sent, { name = host.items[msg.item].name, value = msg.value })
		end,
	}
	dofile(path)
	remote_init("Arturia", "test")
	for _, input in ipairs(inputs) do assert(index[input.name], input.name) end

	-- Map an item to a remotable, or change its value. Applied by the next refresh
	function host:map(name, remotable, value, text)
		self.mapped[index[name]] = { name = remotable, value = value, text = text }
		table.insert(self.changed, index[name])
	end

	-- Receive a MIDI message, return the messages sent to Reason as a string
	function host:midi(...)
		local event = { ... }
		event.time_stamp, event.port = 0, 1
		self.sent = {}
		if not remote_process_midi(event) then
			for _, input in ipairs(inputs) do
				local vars = match_midi(input.pattern, event)
				if vars then
					local value = compile("local x,y,z = ... return " .. (input.value or "x"))(vars.x, vars.y, vars.z)
					table.insert(self.sent, { name = input.name, value = value })
					remote_on_auto_input(index[input.name])
					break
				end
			end
		end
		local text = {}
		for _, msg in ipairs(self.sent) do
			table.insert(text, msg.name .. "=" .. string.format("%d", msg.value))
		end
		return table.concat(text, " ")
	end

	-- One host cycle, return the MIDI events sent to the keyboard
	function host:refresh(elapsed)
		self.time = self.time + (elapsed or 20)
		table.sort(self.changed)
		local changed = self.changed
		self.changed = {}
		remote_set_state(changed)
		return remote_deliver_midi(1000, 1)
	end

	return host
end

-- Return the two lines of the last LCD message, or nil
function lcd(events)
	for i = #events, 1, -1 do
		local event = events[i]
		if event[7] == 0x04 then
			local lines, line = { "", "" }, 1
			for j = 11, #event - 2 do
				if event[j] == 0 then
					line = 2
				elseif event[j] >= 32 then
					lines[line] = lines[line] .. string.char(event[j])
				end
			end
			return lines[1] .. "|" .. lines[2]
		end
	end
end
