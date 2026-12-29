--[[
	Surface:	DAW Command Center of Arturia Keylab 61 Essential
	Developer:	Thierry Fraudet
	Version:	1.6
	Date:		28/12/2026

]]

-- Settings
PICKUP_ENABLED = true		-- true: a fader is ignored until it reaches the current value in Reason. false: the value jumps
PICKUP_TOLERANCE = 2		-- distance (0-127) under which a fader is considered to have reached the value
PICKUP_GRACE_MS = 500		-- value changes received this soon after a move are the echo of that move
FEEDBACK_MS = 2000			-- how long the parameter name and value stay on the LCD, 0 to disable

-- init globals variables
g_is_playing = false		-- playback state reported by Reason
g_is_paused = false			-- playback has been stopped with the pause/play button
g_delivered_play_led = 0
g_active_loop_locator = "left"
g_pause_play_button_index = 3
g_stop_button_index = 2
g_left_loop_index = 12
g_right_loop_index = 13

g_lcd_line1_index = 35
g_lcd_line2_index = 36
g_lcd_line1_new_text = ""
g_lcd_line2_new_text = ""

g_part1_index = 15
g_part2_index = 16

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

function pickup_register(name)
	g_pickup[g_index[name]] = { picked = false, position = nil, moved_at = -PICKUP_GRACE_MS, name = nil }
end

-- Called for each fader move, return true if the move must be ignored
function pickup_blocks(item_index, value)
	local control = g_pickup[item_index]
	if not PICKUP_ENABLED or control == nil then
		return false
	end

	local previous = control.position
	control.position = value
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
		control.picked = control.position ~= nil
			and math.abs(control.position - remote.get_item_value(item_index)) <= PICKUP_TOLERANCE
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

function remote_init(manufacturer, model)
	local items = {
		{name="record", input="button", output="value"},
		{name="stop", input="button", output="value"},
		{name="play", input="button", output="value",  modes={"Play", "Pause"}}, 
		{name="loop", input="button", output="value"},
		{name="rew", input="button", output="value"},
		{name="fwd", input="button", output="value"},
		{name="save", input="button", output="value"},
		{name="punch", input="button", output="value"},
		{name="undo", input="button", output="value"},
		{name="metro", input="button", output="value"},
		{name="master-fader", input="value", output="value", min=0, max=127},
		{name="left-loop", input="delta"},
		{name="right-loop", input="delta"},
		{name="tempo", input="delta"},

		{name="part1", input="button", output="value"},
		{name="part2", input="button", output="value"},
		{name="next", input="button"},
		{name="prev", input="button"},
		
		{name="fader-1", input="value", output="value", min=0, max=127},
		{name="fader-2", input="value", output="value", min=0, max=127},
		{name="fader-3", input="value", output="value", min=0, max=127},
		{name="fader-4", input="value", output="value", min=0, max=127},
		{name="fader-5", input="value", output="value", min=0, max=127},
		{name="fader-6", input="value", output="value", min=0, max=127},
		{name="fader-7", input="value", output="value", min=0, max=127},
		{name="fader-8", input="value", output="value", min=0, max=127},

		{name="encoder-1", input="delta", output="value", min=0, max=127},
		{name="encoder-2", input="delta", output="value", min=0, max=127},
		{name="encoder-3", input="delta", output="value", min=0, max=127},
		{name="encoder-4", input="delta", output="value", min=0, max=127},
		{name="encoder-5", input="delta", output="value", min=0, max=127},
		{name="encoder-6", input="delta", output="value", min=0, max=127},
		{name="encoder-7", input="delta", output="value", min=0, max=127},
		{name="encoder-8", input="delta", output="value", min=0, max=127},

		{name="lcd-1", output="text"},
		{name="lcd-2", output="text"},
	}
	remote.define_items(items)

	build_index(items)
	pickup_register("master-fader")
	g_feedback_items[g_index["master-fader"]] = true
	for i=1,8 do
		pickup_register("fader-"..i)
		g_feedback_items[g_index["fader-"..i]] = true
		g_feedback_items[g_index["encoder-"..i]] = true
	end

	local inputs = {
		{pattern="9? 5F xx", name="record", value="x"},
		{pattern="9? 5D xx", name="stop", value="x"},
		{pattern="9? 5E xx", name="play", value="x"},
		{pattern="9? 5B xx", name="rew", value="x"},
		{pattern="9? 5C xx", name="fwd", value="x"},
		{pattern="9? 56 xx", name="loop", value="x"},
		{pattern="9? 50 xx", name="save", value="x"},
		{pattern="9? 58 xx", name="punch", value="x"},
		{pattern="9? 51 xx", name="undo", value="x"},
		{pattern="9? 59 xx", name="metro", value="x"},
		{pattern="E8 ?? xx", name="master-fader", value="x"},
		{pattern="9? 63 7f", name="tempo", value="1000"},
		{pattern="9? 62 7f", name="tempo", value="-1000"},

		{pattern="9? 31 xx", name="part1", value="x"},
		{pattern="9? 30 xx", name="part2", value="x"},

		{pattern="9? 2f xx", name="next", value="x"},
		{pattern="9? 2e xx", name="prev", value="x"},

		{pattern="E0 ?? xx", name="fader-1", value="x"},
		{pattern="E1 ?? xx", name="fader-2", value="x"},
		{pattern="E2 ?? xx", name="fader-3", value="x"},
		{pattern="E3 ?? xx", name="fader-4", value="x"},
		{pattern="E4 ?? xx", name="fader-5", value="x"},
		{pattern="E5 ?? xx", name="fader-6", value="x"},
		{pattern="E6 ?? xx", name="fader-7", value="x"},
		{pattern="E7 ?? xx", name="fader-8", value="x"},

		{pattern="b? 10 <0y??>x", name="encoder-1", value="x*(1-2*y)"},
		{pattern="b? 11 <0y??>x", name="encoder-2", value="x*(1-2*y)"},
		{pattern="b? 12 <0y??>x", name="encoder-3", value="x*(1-2*y)"},
		{pattern="b? 13 <0y??>x", name="encoder-4", value="x*(1-2*y)"},
		{pattern="b? 14 <0y??>x", name="encoder-5", value="x*(1-2*y)"},
		{pattern="b? 15 <0y??>x", name="encoder-6", value="x*(1-2*y)"},
		{pattern="b? 16 <0y??>x", name="encoder-7", value="x*(1-2*y)"},
		{pattern="b? 17 <0y??>x", name="encoder-8", value="x*(1-2*y)"},
	}
	remote.define_auto_inputs(inputs)

	--Auto outputs
	local outputs = {
		{name="record", pattern="90 5F 0x"},
		-- the play led is handled in remote_deliver_midi
		{name="stop", pattern="90 5D xx"},
		{name="rew", pattern="90 5B xx"},
		{name="fwd", pattern="90 5C xx"},
		{name="save", pattern="90 50 xx"},
		{name="punch", pattern="90 58 xx"},
		{name="undo", pattern="90 51 xx"},
		{name="metro", pattern="90 59 xx"},
		{name="loop", pattern="90 56 xx"},
	}
	remote.define_auto_outputs(outputs)
end

-- Sysex to color transport leds: F0 00 20 6B 7F 42 02 00 10 xx yy F7
-- where:
--   xx is the button
-- 		56 is save button
--		57 is undo button
--		58 i punch button
--		59 is Metro button
--		5a is loop button
--		5b is rwd button
--		5c is fwd button
--		5d is stop button
--		5e is pause/play button
--		5f is record button
-- 	 yy is intensity of the led from 00 to 7F , 00 the led is off
--
-- ref: https://forum.renoise.com/t/tool-development-arturia-keylab-mkii-49-61-mcu-midi-messages/57343/9
--
-- to set button off
-- send 90 xx 00
--
function remote_probe(manufacturer,model,prober)
	-- Arturia Manufacturer SysEx ID Numbers is: 00 20 6b

	-- Auto-detection is not reliable: the keyboard gives the same answer on its 'MIDI' and 'DAW' ports, and
	-- the prober only knows port indexes. For hardware with multiple ports see the Remote SDK, section 6.3.5
	assert(model == "Keylab61 Essential Control")
	local controlRequest="f0 7e 7f 06 01 f7"  -- sysex de demande d'identification
	local controlResponse="F0 7E 7F 06 02 00 20 6B 02 00 05 54 3D 02 01 01 F7"
	return {
		request=controlRequest,
		response=controlResponse
	}

end

function toggle_loop_locator()
	if g_active_loop_locator == "left" then
		g_active_loop_locator = "right" 
	else
		g_active_loop_locator = "left"
	end
	return g_active_loop_locator
end

function remote_process_midi(event)  -- handle incoming midi event
	-- faders and master fader send pitch bend on channels 1 to 9
	if event[1] >= 224 and event[1] <= 232 then
		local name = "master-fader"
		if event[1] < 232 then
			name = "fader-"..(event[1] - 223)
		end
		return pickup_blocks(g_index[name], event[3])
	end

	-- test if pause/play is pressed: the action depends on the playback state in Reason
	local ret = remote.match_midi("9? 5e 7f",event)
	if ret~=nil then
		local item_index = g_pause_play_button_index
		g_is_paused = false
		if remote.get_item_value(g_pause_play_button_index) > 0 then
			item_index = g_stop_button_index
			g_is_paused = true
		end
		remote.handle_input({ time_stamp=event.time_stamp, item=item_index, value=1 })
		return true
	end

	--test if stop is pressed
	ret = remote.match_midi("9? 5d 7f",event)
	if ret~=nil then
		g_is_paused = false
		local msg={ time_stamp=event.time_stamp, item=g_stop_button_index, value=1}
		remote.handle_input(msg)
		return true
	end

	-- In DAW mode, if jog-wheel is pressed then toogle active loop locator
	ret = remote.match_midi("9? 54 7f",event)
	if ret~=nil then
		g_active_loop_locator = toggle_loop_locator()
		return true
	end

	--test if jog-wheel is turned
	ret = remote.match_midi("B0 3C <0y??>x",event)
	if ret~=nil then
		if g_active_loop_locator == "left" then
			local msg={ time_stamp=event.time_stamp, item=g_left_loop_index, value=ret.x*(1-2*ret.y)*15360 }
			remote.handle_input(msg)
		else
			local msg={ time_stamp=event.time_stamp, item=g_right_loop_index, value=ret.x*(1-2*ret.y)*15360 }
			remote.handle_input(msg)
		end
		return true
	end

	return false
end

function remote_set_state(changed_items) --handle incoming changes sent by Reason
	for i,item_index in ipairs(changed_items) do
		if item_index==g_lcd_line1_index then
			g_lcd_line1_new_text=remote.get_item_text_value(item_index)
		end

		if item_index==g_lcd_line2_index or item_index==g_part1_index or item_index==g_part2_index then
			g_lcd_line2_new_text=remote.get_item_text_value(item_index)
		end

		if item_index==g_pause_play_button_index then
			g_is_playing = remote.get_item_value(item_index) > 0
			if g_is_playing then
				g_is_paused = false
			end
		end

		pickup_host_change(item_index)
	end
	update_display()
end

function remote_deliver_midi(max_bytes, port)
	local ret_events={}
	deliver_display(ret_events)

	-- pause/play led: on when playing, dimmed when paused, off when stopped
	local play_led = 0
	if g_is_playing then
		play_led = 127
	elseif g_is_paused then
		play_led = 16
	end
	if play_led ~= g_delivered_play_led then
		g_delivered_play_led = play_led
		table.insert(ret_events, remote.make_midi("f0 00 20 6b 7f 42 02 00 10 5e xx f7", { x=play_led }))
	end
	return ret_events
end

function remote_prepare_for_use()
	local retEvents={
		-- set to Mackie controle mode
		remote.make_midi("f0 00 20 6b 7f 42 02 00  40 51 00 F7"),

		-- switch off all the button's leds
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('56',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('57',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('58',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('59',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('5a',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('5b',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('5c',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('5e',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('5d',16), y=0, port=1} ),
		remote.make_midi("f0 00 20 6b 7f 42 02 00 10 xx yy f7", { x=tonumber('5f',16), y=0, port=1} ),

		-- Display message on LCD
		make_lcd_midi_message("Reason DAW CC", "connected"),
	}
	return retEvents
end

function remote_release_from_use()
	local retEvents={
		-- Display message on LCD
		make_lcd_midi_message("Reason DAW CC", "disconnected"),
	}
	return retEvents
end

-- Sysexe to send something to the display: F0 00 20 6B 7F 42 04 00 60 01 xx xx 00 02 yy yy 00 F7 where xx is on the first line and yy on the 2nd
--   ex: send abcdefghigklmnop
--      f0 00 20 6b 7f 42 04 00 60 01 61 62 63 64 65 66 67 68 69 6a 6b 6c 6d 6e 6f 70 00 F7 
--   ex: send abcdefgh ET aabcdefghi
--      f0 00 20 6b 7f 42 04 00 60 01 61 62 63 64 65 66 67 68 00 02 61 61 62 63 64 65 66 67 68 69 00 F7 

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

function trace_event(event)
	local result = "Event: "
	result = result .. "port " .. event.port .. ", "
	result = result .. (event.timestamp and ("timestamp " .. event.timestamp .. ", ") or "")
	result = result .. (event.hi and ("hi " .. event.hi .. ", ") or "")
	result = result .. (event.lo and ("lo " .. event.lo .. ", ") or "")
	result = result .. (event.size and ("size " .. event.size .. ", ") or "")

	result = result .. "data {"
	for i=1,event.size do
		result = result .. event[i] .. ", "
	end
	result = result .. "}, "

	remote.trace(result)
end
