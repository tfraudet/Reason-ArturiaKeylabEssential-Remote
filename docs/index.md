---
description: Reason Studio remote scripts for Arturia Keylab Essential installation and configuration
---
# Reason remote scripts for Arturia Keylab Essential

Remote is the Propellerheadʼs protocol for communication between hardware control surfaces and Reason Studio application. This project provides Reason remote scripts for the **DAW Command Center** surface of the Arturia Keylab Essential keyboard and the **keyboard** itself (pads, encoders and faders sections).

![Arturia Keylab Essential Logo](https://medias.arturia.net/images/products/keylab-essential/keylab-essential-image.png)

## Differences with the control surface included in Reason

Recent versions of Reason include their own `KeyLab 49/61/88 Essential` control surface. This project is independent (its surfaces are named `Keylab61 Essential` and `Keylab61 Essential Control`) and adds:

* control of the Master Section by groups of 8 channels, and of the FX returns
* loop locators and tempo on the jog wheel and its arrow buttons
* mapping of third-party Rack Extensions and keyboard shortcut variations
* pickup mode on the faders

Use one or the other, not both at the same time on the same MIDI ports.

## Installation

### :one: Install the scripts

#### With the macOS installer

Quit Reason, then open the `.pkg` file available in the [releases](https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases) (from version 1.5).

The installer is not signed, so macOS blocks it the first time: right-click the file and select `Open`. On macOS 15 and above, use `System Settings > Privacy & Security > Open Anyway`.

To uninstall:

```bash
cd "/Library/Application Support/Propellerhead Software/Remote"
sudo rm "Codecs/Lua Codecs/Arturia/Keylab61 Essential"*.lua* "Codecs/Lua Codecs/Arturia/KEYLAB61ESSENTIAL.png" "Maps/Arturia/Keylab61 Essential"*.remotemap
sudo pkgutil --forget com.github.tfraudet.keylab-essential-remote
```

#### Manually

To install the Remote scripts in your environment, the files in the `Remote` directory should be copied to your Propellerhead installation directory:

* On MacOS

```bash
/Library/Application Support/Propellerhead Software/Remote
```

* On Window 7 and above

```bash
C:/ProgramData/Propellerhead Software/Remote
```

### :two: Setup the Arturia Keylab61 Essential DAW Command Center as a control surface in Reason

* Open the Preferences dialog and click the Control Surfaces tab.

<img src="./images/OpenControlSurfaceTab.png" width="400">

* To add manually the control surface, click the “Add manually” button. This brings up a new dialog.
* Select "Arturia Keylab 61 Essential Control" from the Model pop-up menu. Select `Arturia KeyLab 61 Essential DAW In` for `In Port` attribute and `Arturia Keylab Essential DAW Out` for `Out Port` attribute.

<img src="./images/ControlSurfaceSelection.png" width="400">

### :three: Setup the Arturia Keylab61 Essential keyboard as a control surface in Reason

* Open the Preferences dialog and click the Control Surfaces tab.
* To add manually the control surface, click the “Add manually” button. This brings up a new dialog.
* Select "Arturia Keylab 61 Essential" from the Model pop-up menu. Select `Arturia KeyLab 61 Essential MIDI In` for `In Port` attribute and `Arturia Keylab Essential MIDI Out` for `Out Port` attribute.
* optional: select `Arturia KeyLab 61 Essential` as the master keyboard

<img src="./images/KeyboardSurfaceSelection.png" width="400">

:exclamation: At that point youd should have 2 new control surfaces:

* `Arturia KeyLab 61 Essential Control` map to Arturia DAW Midi in & out ports
* `Arturia KeyLab 61 Essential` map to Arturia Midi in & out ports and defined as master keyboard

<img src="./images/SetupFinal.png" width="400">

### :four: Keyboard Shortcut Variations

The `Part 1` and `Part 2` buttons select the next and the previous keyboard shortcut variation. Since version 1.5 no setup is needed. With older versions, map Previous/Next keyboard shortcut variation to `Arturia KeyLab 61 Essential` - `part2-prev/part1-next`

<img src="./images/SetKeyboardShortcutVariations.png" width="400">

See [Reason doc](https://docs.reasonstudios.com/reason13/introduction) for more information

### :five: Fader pickup

The faders are not motorized. When you select another device, or other channels, a fader is ignored until it reaches the current value in Reason, so the value doesn't jump. While the fader is ignored, the LCD shows the value to reach.

To disable the pickup, set `PICKUP_ENABLED = false` at the top of the two `.lua` files, then restart Reason.

### :six: Parameter display

When you move a fader or an encoder, the LCD shows the name and the value of the parameter for 2 seconds, then the device and patch names again. To change this duration, set `FEEDBACK_MS` (in milliseconds, 0 to disable) at the top of the two `.lua` files, then restart Reason.

Characters that the LCD can't display, such as accents, are replaced by `?`.

### Which device is controlled?

The keyboard controls the device of the track selected in the sequencer, not the device selected in the rack (unless the surface is locked to a device). If a device has no track, such as a Matrix or an RPG-8, right-click it and select `Create Track`. The first line of the LCD shows the device that is controlled.

## Mapping between Arturia control surfaces and Reason

* [DAW commands & Master Section mapping](./daw-mapping.md)
* [Instruments mapping](./instruments-mapping.md)
* [Effects mapping](./effects-mapping.md)
* [Utilities mapping](./utilities-mapping.md)
* [Players mapping](./players-mapping.md)
