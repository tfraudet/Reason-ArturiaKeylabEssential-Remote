--[[
	Surface:	Keyboard Arturia Keylab 61 Essential
	Developer:	Thierry Fraudet
	Version:	1.6
	Date:		28/12/2026

]]

-- Settings
PICKUP_ENABLED = true		-- true: a fader is ignored until it reaches the current value in Reason. false: the value jumps
PICKUP_TOLERANCE = 2		-- distance (0-127) under which a fader is considered to have reached the value
PICKUP_GRACE_MS = 500		-- value changes received this soon after a move are the echo of that move
FEEDBACK_MS = 2000			-- how long the parameter name and value stay on the LCD, 0 to disable

g_lcd_line1_index = 1
g_lcd_line2_index = 2
g_lcd_line1_new_text = ""
g_lcd_line2_new_text = ""
g_preset_jog_wheel_index = 36
g_cat_jog_wheel_index = 43
g_quartet_effect_selected = ""
g_sweeper_effect_selected = ""

-- Note: Reason runs codecs with Lua 5.0, so the operators # and % are not available.

-- Index of each control surface item by name, filled by remote_init
g_index = {}

function build_index(items)
	for i,item in ipairs(items) do
		g_index[item.name] = i
	end
end

-- ---------------------------------------------------------------------------
-- Pickup: the faders are not motorized, so after a device change their position doesn't match the
-- value in Reason. Moves are ignored until the fader reaches or crosses that value.
-- ---------------------------------------------------------------------------
g_pickup = {}
g_fader_position = {}		-- last known position by fader name, several items can depend on the same fader

function pickup_register(name, fader)
	g_pickup[g_index[name]] = { picked = false, fader = fader, moved_at = -PICKUP_GRACE_MS, name = nil }
end

-- Is the fader already at the value of the item in Reason?
function pickup_in_place(item_index)
	local position = g_fader_position[g_pickup[item_index].fader]
	return position ~= nil and math.abs(position - remote.get_item_value(item_index)) <= PICKUP_TOLERANCE
end

-- Called for each fader move, return true if the move must be ignored
function pickup_blocks(item_index, value)
	local control = g_pickup[item_index]
	if not PICKUP_ENABLED or control == nil then
		return false
	end

	local previous = g_fader_position[control.fader]
	g_fader_position[control.fader] = value
	if not remote.is_item_enabled(item_index) then
		control.picked = false
		return false
	end

	if not control.picked then
		local target = remote.get_item_value(item_index)
		local reached = math.abs(value - target) <= PICKUP_TOLERANCE
		local crossed = previous ~= nil and (previous - target) * (value - target) <= 0
		control.picked = reached or crossed
	end

	if control.picked then
		control.moved_at = remote.get_time_ms()
		return false
	end
	remote_on_auto_input(item_index)	-- show the value to reach on the LCD
	return true
end

-- Called when Reason reports a change on a fader item: new device, new channel bank, automation...
function pickup_host_change(item_index)
	local control = g_pickup[item_index]
	if control == nil then
		return
	end
	if not remote.is_item_enabled(item_index) then
		control.picked = false
		control.name = nil
		return
	end

	local name = remote.get_item_name(item_index)
	local is_echo = name == control.name and (remote.get_time_ms() - control.moved_at) < PICKUP_GRACE_MS
	control.name = name
	if not is_echo then
		control.picked = pickup_in_place(item_index)
	end
end

-- ---------------------------------------------------------------------------
-- LCD: lcd-1 and lcd-2 texts, temporarily replaced by the name and value of the last moved control
-- ---------------------------------------------------------------------------
g_feedback_items = {}
g_last_input_time = 0
g_last_input_item = nil

g_base_line1 = ""
g_base_line2 = ""
g_display_line1 = ""
g_display_line2 = ""
g_delivered_line1 = ""
g_delivered_line2 = ""

function remote_on_auto_input(item_index)
	if g_feedback_items[item_index] then
		g_last_input_time = remote.get_time_ms()
		g_last_input_item = item_index
	end
end

function update_display()
	-- a new device or patch name has priority over the feedback
	if g_lcd_line1_new_text ~= g_base_line1 or g_lcd_line2_new_text ~= g_base_line2 then
		g_base_line1 = g_lcd_line1_new_text
		g_base_line2 = g_lcd_line2_new_text
		g_last_input_item = nil
	end

	g_display_line1 = g_base_line1
	g_display_line2 = g_base_line2
	if g_last_input_item ~= nil then
		if (remote.get_time_ms() - g_last_input_time) >= FEEDBACK_MS then
			g_last_input_item = nil
		elseif remote.is_item_enabled(g_last_input_item) then
			local name = remote.get_item_name(g_last_input_item)
			if name ~= nil and name ~= "" then
				g_display_line1 = name
				g_display_line2 = remote.get_item_text_value(g_last_input_item) or ""
			end
		end
	end
end

function deliver_display(ret_events)
	if g_display_line1 ~= g_delivered_line1 or g_display_line2 ~= g_delivered_line2 then
		g_delivered_line1 = g_display_line1
		g_delivered_line2 = g_display_line2
		table.insert(ret_events, make_lcd_midi_message(g_display_line1, g_display_line2))
	end
end

-- ---------------------------------------------------------------------------
-- Bassline Generator: the faders and encoders follow the pattern selected in Reason. Each of them has one
-- item by pattern ("fader-1-p1" to "fader-1-p8"...) and the codec uses the one of the selected pattern.
-- This is active when the item "pattern" is mapped. Its value is 1 to 8, or 0 if no pattern is selected.
-- The master encoder also changes it: Reason refuses a map with two items for the same parameter.
-- ---------------------------------------------------------------------------
PATTERN_COUNT = 8
g_pattern_selected = 0
g_pattern_edited = 1		-- the last selected pattern, still edited when no pattern is selected
g_pattern_moved_at = {}		-- time of the last move by control name
g_pattern_to_send = {}		-- names of the controls whose value must be sent to the keyboard
g_pattern_items = {}		-- item index -> { control name, pattern }

-- Control change number of each control
g_pattern_cc = {
	[73] = "fader-1", [75] = "fader-2", [79] = "fader-3", [72] = "fader-4",
	[80] = "fader-5", [81] = "fader-6", [82] = "fader-7", [83] = "fader-8",
	[74] = "pan-1", [71] = "pan-2", [76] = "pan-3", [77] = "pan-4",
	[93] = "pan-5", [18] = "pan-6", [19] = "pan-7", [16] = "pan-8",
}

function pattern_item(name, pattern)
	return g_index[name.."-p"..pattern]
end

function pattern_add_items(items)
	table.insert(items, {name="pattern", input="value", output="value", min=0, max=PATTERN_COUNT})
	for pattern=1,PATTERN_COUNT do
		for cc,name in pairs(g_pattern_cc) do
			table.insert(items, {name=name.."-p"..pattern, input="value", output="value", min=0, max=127})
		end
	end
end

function pattern_register()
	for pattern=1,PATTERN_COUNT do
		for cc,name in pairs(g_pattern_cc) do
			local item_index = pattern_item(name, pattern)
			g_feedback_items[item_index] = true
			g_pattern_items[item_index] = { name = name, pattern = pattern }
			if g_fader_cc[cc] ~= nil then
				pickup_register(name.."-p"..pattern, name)
			end
		end
	end
end

function pattern_is_active()
	return remote.is_item_enabled(g_index["pattern"])
end

-- Ask to send the value of a control to the keyboard, except if it is the echo of a move: it would hold back
-- an encoder on a parameter with few values
function pattern_send(name)
	local moved_at = g_pattern_moved_at[name]
	if moved_at == nil or remote.get_time_ms() - moved_at >= PICKUP_GRACE_MS then
		g_pattern_to_send[name] = true
	end
end

-- A pattern has been selected, from the keyboard or in Reason
function pattern_set(value)
	g_pattern_selected = value
	if value >= 1 and value <= PATTERN_COUNT then
		g_pattern_edited = value
	end
	pattern_send("master-pan")
	for cc,name in pairs(g_pattern_cc) do
		g_pattern_moved_at[name] = nil
		g_pattern_to_send[name] = true
		local item_index = pattern_item(name, g_pattern_edited)
		if g_pickup[item_index] ~= nil then
			g_pickup[item_index].picked = pickup_in_place(item_index)
		end
	end
end

function pattern_select(event, pattern)
	remote.handle_input({ time_stamp=event.time_stamp, item=g_index["pattern"], value=pattern })
	pattern_set(pattern)
end

-- Handle the Part1/Part2 buttons, the faders and the encoders. Return true if the event has been used
function pattern_process_midi(event)
	if event[2] == 22 or event[2] == 23 then	-- 16 and 17, Part1/Next and Part2/Prev
		if event[3] > 0 then
			local pattern = g_pattern_selected + 1
			if event[2] == 23 then
				pattern = g_pattern_selected - 1
			end
			if pattern > PATTERN_COUNT then
				pattern = 1
			elseif pattern < 1 then
				pattern = PATTERN_COUNT
			end
			g_pattern_moved_at["master-pan"] = nil
			pattern_select(event, pattern)
		end
		return true
	end
	if event[2] == 17 then	-- 11, master-pan
		g_pattern_moved_at["master-pan"] = remote.get_time_ms()
		local pattern = math.floor(event[3] * PATTERN_COUNT / 127 + 0.5)
		if pattern ~= g_pattern_selected then
			pattern_select(event, pattern)
		end
		return true
	end

	local name = g_pattern_cc[event[2]]
	if name == nil then
		return false
	end
	local item_index = pattern_item(name, g_pattern_edited)
	if not pickup_blocks(item_index, event[3]) then
		g_pattern_moved_at[name] = remote.get_time_ms()
		remote.handle_input({ time_stamp=event.time_stamp, item=item_index, value=event[3] })
		remote_on_auto_input(item_index)
	end
	return true
end

-- Called for each change reported by Reason
function pattern_host_change(item_index)
	if item_index == g_index["pattern"] then
		if pattern_is_active() then
			pattern_set(remote.get_item_value(item_index))
		end
		return
	end
	local control = g_pattern_items[item_index]
	if control ~= nil and control.pattern == g_pattern_edited then
		pattern_send(control.name)
	end
end

-- Send the values of the pattern to the keyboard, as the auto outputs do for the other devices
function pattern_deliver(ret_events)
	if pattern_is_active() then
		if g_pattern_to_send["master-pan"] then
			local position = math.floor(g_pattern_selected * 127 / PATTERN_COUNT + 0.5)
			table.insert(ret_events, remote.make_midi("b0 11 xx", { x=position }))
		end
		for cc,name in pairs(g_pattern_cc) do
			local item_index = pattern_item(name, g_pattern_edited)
			if g_pattern_to_send[name] and remote.is_item_enabled(item_index) then
				table.insert(ret_events, remote.make_midi(string.format("b0 %02x xx", cc), { x=remote.get_item_value(item_index) }))
			end
		end
	end
	g_pattern_to_send = {}
end

function remote_init(manufacturer, model)
	local items = {
		{name="lcd-1", output="text"},
		{name="lcd-2", output="text"},

		{name="Keyboard", input="keyboard"},
		{name="Channel Pressure", input="value", min=0, max=127},
		{name="Mod Wheel", input="value", min=0, max=127},
		{name="Pitch Bend", input="value", min=0, max=16383},
		{name="Expression", input="value", min=0, max=127},
		{name="Breath", input="value", min=0, max=127},
		{name="Damper Pedal", input="value", min=0, max=127},

		{name="pad-1", input="button"},
		{name="pad-2", input="button"},
		{name="pad-3", input="button"},
		{name="pad-4", input="button"},
		{name="pad-5", input="button"},
		{name="pad-6", input="button"},
		{name="pad-7", input="button"},
		{name="pad-8", input="button"},

		{name="fader-1", input="value", output="value", min=0, max=127},
		{name="fader-2", input="value", output="value", min=0, max=127},
		{name="fader-3", input="value", output="value", min=0, max=127},
		{name="fader-4", input="value", output="value", min=0, max=127},
		{name="fader-5", input="value", output="value", min=0, max=127},
		{name="fader-6", input="value", output="value", min=0, max=127},
		{name="fader-7", input="value", output="value", min=0, max=127},
		{name="fader-8", input="value", output="value", min=0, max=127},

		{name="pan-1", input="value", output="value", min=0, max=127},
		{name="pan-2", input="value", output="value", min=0, max=127},
		{name="pan-3", input="value", output="value", min=0, max=127},
		{name="pan-4", input="value", output="value", min=0, max=127},
		{name="pan-5", input="value", output="value", min=0, max=127},
		{name="pan-6", input="value", output="value", min=0, max=127},
		{name="pan-7", input="value", output="value", min=0, max=127},
		{name="pan-8", input="value", output="value", min=0, max=127},

		{name="master-pan", input="value", output="value", min=0, max=127},
		{name="master-volume", input="value", output="value", min=0, max=127},

		-- index 36
		{name="preset-jog-wheel", input="delta", output="value", min=0, max=127},
		{name="preset-jog-wheel-button", input="button"},
		{name="preset-prev", input="button"},
		{name="preset-next", input="button"},

		{name="part1-next", input="button"},
		{name="part2-prev", input="button"},
		{name="live-bank", input="button"},

		{name="cat-jog-wheel", input="delta", output="value", min=0, max=127},
		{name="cat-jog-wheel-button", input="button"},
		{name="cat-prev", input="button"},
		{name="cat-next", input="button"},

		{name="left-arrow", input="button"},
		{name="right-arrow", input="button"},

		-- index is 49
		{name="pan-1-var-a", input="value", output="value", min=0, max=127},
		{name="pan-2-var-a", input="value", output="value", min=0, max=127},
		{name="pan-3-var-a", input="value", output="value", min=0, max=127},
		{name="pan-4-var-a", input="value", output="value", min=0, max=127},
		{name="pan-5-var-a", input="value", output="value", min=0, max=127},
		{name="pan-6-var-a", input="value", output="value", min=0, max=127},
		{name="pan-7-var-a", input="value", output="value", min=0, max=127},
		{name="pan-8-var-a", input="value", output="value", min=0, max=127},
		{name="master-pan-var-a", input="value", output="value", min=0, max=127},

		-- index is 58
		{name="pan-1-var-b", input="value", output="value", min=0, max=127},
		{name="pan-2-var-b", input="value", output="value", min=0, max=127},
		{name="pan-3-var-b", input="value", output="value", min=0, max=127},
		{name="pan-4-var-b", input="value", output="value", min=0, max=127},
		{name="pan-5-var-b", input="value", output="value", min=0, max=127},
		{name="pan-6-var-b", input="value", output="value", min=0, max=127},
		{name="pan-7-var-b", input="value", output="value", min=0, max=127},
		{name="pan-8-var-b", input="value", output="value", min=0, max=127},
		{name="master-pan-var-b", input="value", output="value", min=0, max=127},
		
		-- index is 67
		{name="pan-1-var-c", input="value", output="value", min=0, max=127},
		{name="pan-2-var-c", input="value", output="value", min=0, max=127},
		{name="pan-3-var-c", input="value", output="value", min=0, max=127},
		{name="pan-4-var-c", input="value", output="value", min=0, max=127},
		{name="pan-5-var-c", input="value", output="value", min=0, max=127},
		{name="pan-6-var-c", input="value", output="value", min=0, max=127},
		{name="pan-7-var-c", input="value", output="value", min=0, max=127},
		{name="pan-8-var-c", input="value", output="value", min=0, max=127},
		{name="master-pan-var-c", input="value", output="value", min=0, max=127},

		-- index is 76
		{name="pan-1-var-d", input="value", output="value", min=0, max=127},
		{name="pan-2-var-d", input="value", output="value", min=0, max=127},
		{name="pan-3-var-d", input="value", output="value", min=0, max=127},
		{name="pan-4-var-d", input="value", output="value", min=0, max=127},
		{name="pan-5-var-d", input="value", output="value", min=0, max=127},
		{name="pan-6-var-d", input="value", output="value", min=0, max=127},
		{name="pan-7-var-d", input="value", output="value", min=0, max=127},
		{name="pan-8-var-d", input="value", output="value", min=0, max=127},
		{name="master-pan-var-d", input="value", output="value", min=0, max=127},

	}
	table.insert(items, {name="variation", output="text"})	-- active keyboard shortcut variation: "1/2"
	pattern_add_items(items)
	remote.define_items(items)

	build_index(items)
	for cc,name in pairs(g_fader_cc) do
		pickup_register(name, name)
		g_feedback_items[g_index[name]] = true
	end
	for i,suffix in ipairs({"", "-var-a", "-var-b", "-var-c", "-var-d"}) do
		for encoder=1,8 do
			g_feedback_items[g_index["pan-"..encoder..suffix]] = true
		end
		g_feedback_items[g_index["master-pan"..suffix]] = true
	end
	pattern_register()

	local inputs = {
		{pattern="e? xx yy", name="Pitch Bend", value="y*128 + x"},
		{pattern="b0 01 xx", name="Mod Wheel"},
		{pattern="b0 0b xx", name="Expression"},
		{pattern="b0 02 xx", name="Breath"},
		{pattern="d0 xx", name="Channel Pressure"},
		{pattern="b0 40 xx", name="Damper Pedal"},
		{pattern="<100x>0 yy zz", name="Keyboard"},

		{pattern="<100y>0 24 xx", name="pad-1"},
		{pattern="<100y>0 25 xx", name="pad-2"},
		{pattern="<100y>0 26 xx", name="pad-3"},
		{pattern="<100y>0 27 xx", name="pad-4"},
		{pattern="<100y>0 28 xx", name="pad-5"},
		{pattern="<100y>0 29 xx", name="pad-6"},
		{pattern="<100y>0 2a xx", name="pad-7"},
		{pattern="<100y>0 2b xx", name="pad-8"},

		{pattern="b? 49 xx", name="fader-1", value="x"},
		{pattern="b? 4b xx", name="fader-2", value="x"},
		{pattern="b? 4f xx", name="fader-3", value="x"},
		{pattern="b? 48 xx", name="fader-4", value="x"},
		{pattern="b? 50 xx", name="fader-5", value="x"},
		{pattern="b? 51 xx", name="fader-6", value="x"},
		{pattern="b? 52 xx", name="fader-7", value="x"},
		{pattern="b? 53 xx", name="fader-8", value="x"},

		{pattern="b? 4a xx", name="pan-1", value="x"},
		{pattern="b? 47 xx", name="pan-2", value="x"},
		{pattern="b? 4c xx", name="pan-3", value="x"},
		{pattern="b? 4d xx", name="pan-4", value="x"},
		{pattern="b? 5d xx", name="pan-5", value="x"},
		{pattern="b? 12 xx", name="pan-6", value="x"},
		{pattern="b? 13 xx", name="pan-7", value="x"},
		{pattern="b? 10 xx", name="pan-8", value="x"},

		{pattern="b? 11 xx", name="master-pan", value="x"},
		{pattern="b? 55 xx", name="master-volume", value="x"},

		{pattern="b? 72 xx", name="preset-jog-wheel", value="x-64"},  -- when "Preset" is selected, 41 is +1, 3f is -1
		{pattern="b? 73 xx", name="preset-jog-wheel-button", value="x"},	-- When "Preset" is selected
		-- preset-prev and preset-next are handled in remote_process_midi

		{pattern="b? 70 xx", name="cat-jog-wheel", value="x-64"},  -- when "Cat" is selected, 41 is +1, 3f is -1
		{pattern="b? 71 xx", name="cat-jog-wheel-button", value="x"},	-- when "Cat" is selected
		-- cat-prev and cat-next are handled in remote_process_midi

		{pattern="b? 16 xx", name="part1-next", value="x"},
		{pattern="b? 17 xx", name="part2-prev", value="x"},

		{pattern="b? 18 xx", name="live-bank", value="x"},

		{pattern="b? 1c xx", name="left-arrow", value="x"},
		{pattern="b? 1d xx", name="right-arrow", value="x"},
	}
	remote.define_auto_inputs(inputs)

	--Auto outputs
	local outputs = {
		{name="pan-1", pattern="b? 4a xx"},
		{name="pan-2", pattern="b? 47 xx"},
		{name="pan-3", pattern="b? 4c xx"},
		{name="pan-4", pattern="b? 4d xx"},
		{name="pan-5", pattern="b? 5d xx"},
		{name="pan-6", pattern="b? 12 xx"},
		{name="pan-7", pattern="b? 13 xx"},
		{name="pan-8", pattern="b? 10 xx"},

		{name="fader-1", pattern="b? 49 xx"},
		{name="fader-2", pattern="b? 4b xx"},
		{name="fader-3", pattern="b? 4f xx"},
		{name="fader-4", pattern="b? 48 xx"},
		{name="fader-5", pattern="b? 50 xx"},
		{name="fader-6", pattern="b? 51 xx"},
		{name="fader-7", pattern="b? 52 xx"},
		{name="fader-8", pattern="b? 53 xx"},
	}
	remote.define_auto_outputs(outputs)
end

-- Control change number of each fader
g_fader_cc = {
	[73] = "fader-1",	-- 49
	[75] = "fader-2",	-- 4b
	[79] = "fader-3",	-- 4f
	[72] = "fader-4",	-- 48
	[80] = "fader-5",	-- 50
	[81] = "fader-6",	-- 51
	[82] = "fader-7",	-- 52
	[83] = "fader-8",	-- 53
	[85] = "master-volume",	-- 55
}

encoder_patterns = {
	"b? 4a xx", -- pan-1
	"b? 47 xx", -- pan-2
	"b? 4c xx", -- pan-3
	"b? 4d xx", -- pan-4

	"b? 5d xx", -- pan-5
	"b? 12 xx", -- pan-6
	"b? 13 xx", -- pan-7
	"b? 10 xx", -- pan-8

	"b? 11 xx", -- master pan
}

-- Return the encoder that has been activated (1 to 8 and 9 for the master-pan) or -1 if any
function incomingMidiMessageFromEncoder(event)
	for key,value in ipairs(encoder_patterns) do
		local ret = remote.match_midi(value,event)
		if ret~=nil then
			return key
		end
	end
	return -1
end

-- First item to use for each Quartet effect
g_quartet_first_item = {
	Chorus = "pan-1-var-a",
	BBD = "pan-1-var-b",
	FFT = "pan-1-var-c",
	Grain = "pan-1-var-d",
}

-- Send a button press for each jog wheel step, for devices where the wheel is mapped to a previous/next
-- pair of buttons. remote.is_item_enabled can't tell if they are mapped: it is always false for these items,
-- which have no output. So the press is always sent, and the auto inputs then send the delta: Reason ignores
-- the one that is not mapped. A scope of the map must not use both for the same wheel.
function jog_wheel_as_buttons(event, value, prev_name, next_name)
	if value == 64 then
		return
	end
	local item_index = g_index[next_name]
	if value < 64 then
		item_index = g_index[prev_name]
	end
	remote.handle_input({ time_stamp=event.time_stamp, item=item_index, value=1 })
	remote.handle_input({ time_stamp=event.time_stamp, item=item_index, value=0 })
end

-- Return true if there is no variation after (Part1/Next) or before (Part2/Prev) the active one. The press must then
-- be ignored: Reason would count it, and as many presses on the other button would be needed to come back.
function variation_blocks(event)
	if event[3] == 0 or not remote.is_item_enabled(g_index["variation"]) then
		return false
	end
	local text = remote.get_item_text_value(g_index["variation"]) or ""
	local first, last, active, total = string.find(text, "^(%d+)/(%d+)$")
	if first == nil then
		return false
	end
	if event[2] == 22 then		-- 16, Part1/Next
		return tonumber(active) >= tonumber(total)
	end
	return tonumber(active) <= 1
end

function remote_process_midi(event)  -- handle incoming midi event
	-- only control changes need a specific processing
	if event[1] < 176 or event[1] > 191 then
		return false
	end

	if pattern_is_active() and pattern_process_midi(event) then
		return true
	end

	if event[2] == 22 or event[2] == 23 then	-- 16 and 17, Part1/Next and Part2/Prev
		return variation_blocks(event)
	end

	local fader = g_fader_cc[event[2]]
	if fader ~= nil then
		return pickup_blocks(g_index[fader], event[3])
	end

	if event[2] == 114 then		-- 72, jog wheel when "Preset" is selected
		jog_wheel_as_buttons(event, event[3], "preset-prev", "preset-next")
		return false
	end
	if event[2] == 112 then		-- 70, jog wheel when "Cat" is selected
		jog_wheel_as_buttons(event, event[3], "cat-prev", "cat-next")
		return false
	end

	-- on Quartet, the parameters controlled by the encoders depend on the selected effect
	if string.starts(g_lcd_line1_new_text,"Quartet") then
		local encoder_number = incomingMidiMessageFromEncoder(event)
		local first_item = g_quartet_first_item[g_quartet_effect_selected]
		if encoder_number > 0 and first_item ~= nil then
			local item_index = g_index[first_item] + encoder_number - 1
			remote.handle_input({ time_stamp=event.time_stamp, item=item_index, value=event[3] })
			remote_on_auto_input(item_index)
			return true
		end
	end
	return false
end


g_rv7_algorithms = { "Hall", "Large Hall", "Hall 2", "Large Room", "Medium Room", "Small Room", "Gated", "Low Density" ,"Stereo Echoes" , "Pan Room"}
g_matrix_bank = { "A", "B", "C", "D"}

function remote_set_state(changed_items) --handle incoming changes sent by Reason
	for i,item_index in ipairs(changed_items) do
		if item_index==g_lcd_line1_index then
			g_lcd_line1_new_text=remote.get_item_text_value(item_index)
		end

		if item_index==g_lcd_line2_index then
			g_lcd_line2_new_text=remote.get_item_text_value(item_index)
		end

		if item_index==g_preset_jog_wheel_index then
			local position = tonumber(remote.get_item_text_value(item_index))
			if g_lcd_line1_new_text == "RV-7 (reverb)" and position ~= nil then
				g_lcd_line2_new_text = g_rv7_algorithms[position+1] or ""
			end

			if g_lcd_line1_new_text == "Matrix" then
				local bank = nil
				if position ~= nil then
					bank = math.floor(position / 8) + 1
				end
				if bank == nil or g_matrix_bank[bank] == nil then
					g_lcd_line2_new_text = "Bank - / Pat. -"
				else
					g_lcd_line2_new_text = "Bank "..g_matrix_bank[bank].." / Pat. "..(position - (bank-1)*8 + 1)
				end
			end

			if g_lcd_line1_new_text == "Audiomatic" then
				g_lcd_line2_new_text = remote.get_item_text_value(item_index)
			end
		end

		if string.starts(g_lcd_line1_new_text,"Quartet") then
			if item_index==g_cat_jog_wheel_index then
				g_quartet_effect_selected = remote.get_item_text_value(item_index)
				g_lcd_line1_new_text = "Quartet ("..g_quartet_effect_selected..")"
			end
		end

		if string.starts(g_lcd_line1_new_text,"Sweeper") then
			if item_index==g_cat_jog_wheel_index then
				g_sweeper_effect_selected = remote.get_item_text_value(item_index)
				g_lcd_line1_new_text = "Sweeper("..g_sweeper_effect_selected..")"
			end
		end

		pickup_host_change(item_index)
		pattern_host_change(item_index)
	end

	if string.starts(g_lcd_line1_new_text,"Bassline") and pattern_is_active() then
		g_lcd_line1_new_text = "Bassline (P"..g_pattern_edited..")"
	end
	update_display()
end

function remote_deliver_midi(max_bytes, port)
	local ret_events={}
	pattern_deliver(ret_events)
	deliver_display(ret_events)
	return ret_events
end

function remote_probe(manufacturer,model,prober)
	-- Arturia Manufacturer SysEx ID Numbers is: 00 20 6b

	-- Auto-detection is not reliable: the keyboard gives the same answer on its 'MIDI' and 'DAW' ports, and
	-- the prober only knows port indexes. For hardware with multiple ports see the Remote SDK, section 6.3.5
	assert(model == "Keylab61 Essential")
	local controlRequest="f0 7e 7f 06 01 f7"  -- sysex de demande d'identification
	local controlResponse="F0 7E 7F 06 02 00 20 6B 02 00 05 54 3D 02 01 01 F7"
	return {
		request=controlRequest,
		response=controlResponse
	}
end

function remote_prepare_for_use()
	local retEvents={
		-- Display message on LCD
		make_lcd_midi_message("Reason Remote", "connected"),
	}
	return retEvents
end

function remote_release_from_use()
	local retEvents={
		-- Display message on LCD
		make_lcd_midi_message("Reason Remote", "disconnected"),
	}
	return retEvents
end

-- SysEx data bytes must stay below 0x80: replace each non printable or non ASCII (UTF-8) character by '?'
function lcd_text(text)
	text = string.gsub(text or "", "[\128-\191]", "")
	text = string.gsub(text, "[^\32-\126]", "?")
	return string.sub(text, 1, 16)
end

-- Return the bytes of the text in hexadecimal, each one preceded by a space
function stringToHex(text)
	local hexStringToReturn = ""
	for i=1, string.len(text) do
		hexStringToReturn = hexStringToReturn .. string.format(" %02X", string.byte(text,i))
	end
	return hexStringToReturn
end

function make_lcd_midi_message(line1, line2)
	local sysex = "f0 00 20 6b 7f 42 04 00 60 01" .. stringToHex(lcd_text(line1)) .. " 00 02" .. stringToHex(lcd_text(line2)) .. " 00 f7"
	return remote.make_midi(sysex)
end

function string.starts(String,Start)
	return string.sub(String,1,string.len(Start)) == Start
end
