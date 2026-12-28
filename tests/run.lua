-- Run from the root of the repository: lua tests/run.lua
dofile("tests/fake_remote.lua")

local CODECS = "Remote/Codecs/Lua Codecs/Arturia/"
local failed, count = 0, 0

local function equal(actual, expected, label)
	count = count + 1
	if actual ~= expected then
		failed = failed + 1
		print("FAILED " .. label .. ": expected [" .. tostring(expected) .. "], got [" .. tostring(actual) .. "]")
	end
end

local function control() return new_host(CODECS .. "Keylab61 Essential Control.lua") end
local function keyboard() return new_host(CODECS .. "Keylab61 Essential.lua") end

local function led(events)
	for _, event in ipairs(events) do
		if event[7] == 0x02 and event[10] == 0x5e then return event[11] end
	end
end

-- Pause/play follows the state of Reason
local host = control()
host:map("play", "Play", 0)
host:refresh()
equal(host:midi(0x90, 0x5e, 0x7f), "play=1", "play when stopped")
host:map("play", "Play", 1)
equal(led(host:refresh()), 127, "led on when playing")
equal(host:midi(0x90, 0x5e, 0x7f), "stop=1", "pause when playing")
host:map("play", "Play", 0)
equal(led(host:refresh()), 16, "led dimmed when paused")
equal(host:midi(0x90, 0x5e, 0x7f), "play=1", "play when paused")
host:map("play", "Play", 1)
host:refresh()
host:map("play", "Play", 0)	-- stopped with the mouse, or play started by record
equal(led(host:refresh()), 0, "led off when stopped from Reason")
equal(host:midi(0x90, 0x5e, 0x7f), "play=1", "play after a stop from Reason")

-- Loop locators and encoders keep the speed of the rotation
equal(host:midi(0xb0, 0x3c, 0x01), "left-loop=15360", "slow wheel")
equal(host:midi(0xb0, 0x3c, 0x02), "left-loop=30720", "fast wheel")
equal(host:midi(0xb0, 0x3c, 0x42), "left-loop=-30720", "fast wheel to the left")
equal(host:midi(0xb0, 0x10, 0x03), "encoder-1=3", "fast encoder")
equal(host:midi(0xb0, 0x17, 0x41), "encoder-8=-1", "slow encoder to the left")

-- Pickup on the mixer
host:map("fader-1", "Channel 1 Level", 100)
host:refresh()
equal(host:midi(0xe0, 0x00, 40), "", "ignored below the value")
equal(lcd(host:refresh()), "Channel 1 Level|100", "LCD shows the value to reach")
equal(host:midi(0xe0, 0x00, 99), "fader-1=99", "picked up")
host:map("fader-1", "Channel 1 Level", 99)
host:refresh()
equal(host:midi(0xe0, 0x00, 60), "fader-1=60", "free after pickup")
host:refresh(1000)
host:map("fader-1", "Channel 1 Level", 10)	-- next 8 channels
host:refresh()
equal(host:midi(0xe0, 0x00, 61), "", "ignored after a bank change")
equal(host:midi(0xe0, 0x00, 5), "fader-1=5", "picked up when crossing the value")
equal(host:midi(0xe8, 0x7f, 0x7f), "master-fader=127", "master fader at maximum")

-- LCD
host = keyboard()
host:map("lcd-1", "x", nil, "Europa")
host:map("lcd-2", "Patch Name", nil, "Été chaud")
equal(lcd(host:refresh()), "Europa|?t? chaud", "accents are replaced")
equal(lcd(host:refresh()), nil, "nothing sent without change")
host:map("pan-1", "Filter Freq", 64, "440 Hz")
host:midi(0xb0, 0x4a, 64)
equal(lcd(host:refresh()), "Filter Freq|440 Hz", "parameter feedback")
equal(lcd(host:refresh(2000)), "Europa|?t? chaud", "device name is back")
host:midi(0xb0, 0x4a, 65)
host:map("lcd-1", "x", nil, "Thor")
equal(lcd(host:refresh()), "Thor|?t? chaud", "device change hides the feedback")

-- Pickup on the keyboard faders
host:map("fader-1", "Volume", 50)
host:refresh()
equal(host:midi(0xb0, 0x49, 80), "", "ignored above the value")
equal(host:midi(0xb0, 0x49, 45), "fader-1=45", "picked up when crossing")
host:map("fader-1", "Volume", 40)	-- late echo with a stepped parameter
host:refresh(100)
equal(host:midi(0xb0, 0x49, 47), "fader-1=47", "echo does not release the fader")
host:map("fader-1", "Decay", 100)	-- other device, right after a move
host:refresh()
equal(host:midi(0xb0, 0x49, 48), "", "ignored after a device change")
equal(host:midi(0xb0, 0x55, 48), "master-volume=48", "unmapped fader is not filtered")

-- Jog wheel
equal(host:midi(0xb0, 0x72, 0x41), "preset-jog-wheel=1", "wheel as delta")
equal(host:midi(0xb0, 0x72, 0x3e), "preset-jog-wheel=-2", "fast wheel as delta")
host:map("preset-prev", "Select Previous Sound", 0)
host:map("preset-next", "Select Next Sound", 0)
host:map("cat-prev", "Select Previous Category", 0)
host:map("cat-next", "Select Next Category", 0)
equal(host:midi(0xb0, 0x72, 0x41), "preset-next=1 preset-next=0", "wheel as next button")
equal(host:midi(0xb0, 0x72, 0x3f), "preset-prev=1 preset-prev=0", "wheel as previous button")
equal(host:midi(0xb0, 0x70, 0x3f), "cat-prev=1 cat-prev=0", "category wheel")

-- Quartet
host = keyboard()
host:map("lcd-1", "x", nil, "Quartet (-)")
host:refresh()
equal(host:midi(0xb0, 0x4a, 64), "pan-1=64", "no effect selected")
local first = { Chorus = "a", BBD = "b", FFT = "c", Grain = "d" }
for effect, suffix in pairs(first) do
	host:map("cat-jog-wheel", "Effect Select", 0, effect)
	host:refresh()
	equal(host:midi(0xb0, 0x47, 64), "pan-2-var-" .. suffix .. "=64", effect)
	equal(host:midi(0xb0, 0x11, 64), "master-pan-var-" .. suffix .. "=64", effect .. " master")
end

-- Matrix and RV-7
for text, expected in pairs({ ["0"] = "Bank A / Pat. 1", ["31"] = "Bank D / Pat. 8", ["-"] = "Bank - / Pat. -", ["32"] = "Bank - / Pat. -" }) do
	host = keyboard()
	host:map("lcd-1", "x", nil, "Matrix")
	host:map("preset-jog-wheel", "Pattern Select", 0, text)
	equal(lcd(host:refresh()), "Matrix|" .. string.sub(expected, 1, 16), "matrix pattern " .. text)
end
host = keyboard()
host:map("lcd-1", "x", nil, "RV-7 (reverb)")
host:map("preset-jog-wheel", "Algorithm", 2)
equal(lcd(host:refresh()), "RV-7 (reverb)|Hall 2", "RV-7 algorithm")

-- Notes and pitch bend still go through the auto inputs
equal(host:midi(0x90, 60, 100), "Keyboard=1", "note on")
equal(host:midi(0xe0, 0x7f, 0x7f), "Pitch Bend=16383", "pitch bend")

-- Settings, connection messages and release
for _, new in ipairs({ control, keyboard }) do
	host = new()
	PICKUP_ENABLED = false
	host:map("fader-1", "Volume", 100)
	host:refresh()
	local message = { 0xb0, 0x49, 10 }
	if new == control then message = { 0xe0, 0x00, 10 } end
	equal(host:midi(message[1], message[2], message[3]), "fader-1=10", "pickup disabled")
	assert(lcd(remote_prepare_for_use()))
	assert(lcd(remote_release_from_use()))
end

print((count - failed) .. "/" .. count .. " tests passed (" .. _VERSION .. ")")
if failed > 0 then os.exit(1) end
