# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

## [1.6] - 2026, December 29

### Added

* Add mapping for Bassline Generator from Propellerhead Software, the faders and encoders follow the pattern selected in Reason
* Add mapping for Chord Sequencer from Propellerhead Software
* Add mapping for Quad Note Generator from Propellerhead Software
* Add mapping for Note Tool from Propellerhead Software
* Add mapping for Random Tool from Propellerhead Software

### Changed

* The lint of the remote maps detects a parameter mapped twice in the same device, refused by Reason

### Fixed

* Part1/Part2 buttons: extra presses on the last or first variation are ignored, they had to be undone with as many presses on the other button
* Mimic: the right arrow button changes the play mode, the name of the parameter was wrong

## [1.5] - 2026, December 28

### Added

* Pickup mode on the faders: after a device or channel bank change, a fader is ignored until it reaches the current value in Reason. Set `PICKUP_ENABLED = false` at the top of the `.lua` files to get the previous behaviour
* The name and value of the parameter are displayed on the LCD for 2 seconds when a fader or an encoder is moved
* `Part 1` / `Part 2` buttons select the next / previous keyboard shortcut variation, without manual setup
* macOS installer
* Tests of the codecs, lint of the remote maps and GitHub Action to run them

### Changed

* The jog wheel and the DAW mode encoders take the speed of the rotation into account
* Combinator: the jog wheel only uses `Select Patch Delta`

### Fixed

* The pause/play button and its led follow the playback state in Reason, even when it is changed with the mouse or the record button
* Jog wheel and DAW mode encoder moves lost or slowed down when turning fast
* ID8: the jog wheel sends previous/next category and sound
* Invalid message sent to the LCD when a name contains accents
* Lua errors on Matrix and Quartet when the pattern or the effect is unknown

## [1.4] - 2024, July 6

* Add mapping for Polytone Dual-Layer Synthesizer from Propellerhead Software
* Add mapping for Ripley Space Delay from Propellerhead Software
* Add mapping for Sidechain Tool from Propellerhead Software
* Add mapping for Stereo Tool from Propellerhead Software
* Add mapping for Gain Tool from Propellerhead Software

## [1.3] - 2022, June 26

* Minor fixes: mainly correction of spelling mistakes
* Add mapping for A-List Accoustic Guitarist - Fingerpicking Nylon from Propellerhead Software
* Add mapping for A-List Electric Guitarist - Pop Chords from Propellerhead Software
* Add mapping for A-List Electric Guitarist - Power Chords from Propellerhead Software
* Add mapping for Friktion from Propellerhead Software
* Add mapping for Algoritm FM Synthesizer from Propellerhead Software
* Add mapping for Mimic Creative Sampler from Propellerhead Software
* Reason faders value are now send to the controller when you move between instruments Reason devices.

## [1.2] - 2020, April 19

### Added

* Refactor of the documentation to support git-hub page
* Add mapping for Quartet Chorus Ensemble from Propellerhead Software
* Add mapping for Sweeper Modulation Effect from Propellerhead Software
* Add mapping for Master Bus Compressor from Propellerhead Software
* Add mapping for Channel Dynamics Compressor & Gate from Propellerhead Software
* Add mapping for Beat Map from Propellerhead Software

### Changed

### Removed

## [1.1] - 2019, December 23

* Changelog.md to track changes on this project
* Add support for DAW Map Preset
  * jog wheel is used to change the position of left&right loop locators (press the jog wheel to change the active loop locator)  
  * Left & Right arrow buttons arround the jog wheel are use to change the tempo
  * Master fader is used to change the Master Section level (:warning: the `Arturia KeyLab 61 Essential Control` surface need to be locked to the Reason Master Section to work properlly, see [Reason doc](http://docs.propellerheads.se/reason10/wwhelp/wwhimpl/js/html/wwhelp.htm#context=EngOpManProjectPro&topic=PreferencesControlSurface))
* Refactor documentation mapping
* Add mapping for Propellerhead Software instruments bundle with Reason 10.4
* Add mapping for Propellerhead Sofware utilities bundle with Reason 10.4
* Add mapping for Propellerhead Sofware effects bundle with Reason 10.4
* Add mapping for Propellerhead Sofware players bundle with Reason 10.4
* Add mapping for Saturation Knob from Softube
* Add mapping for Classic Filter from MagmaSonic
* Add mapping for RPSpec Spectogram from Rob Papen
* Add mapping for Morphin XF Crossfader from Groovy Melon
* Add mapping for A-List Accoustic Guitarist from Propellerhead Software
* Add mapping for Parsec Spectral Synthesizer from Propellerhead Software
* Add mapping for AutoTheory Spectral Synthesizer from Pitchblende
* Add mapping for Mercury 4 Voice Polyphonic Arpeggiator Spectral Synthesizer from Quadelectra
* Add mapping for Nautilus Bass Synthesizer from Skrock Music
* Add mapping for Synapse Antidote from Synapse Audio
* Add mapping for Drum Sequencer from Propellerhead Software

## [1.0] - 2019, November 10

Initial release

[Unreleased]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/compare/1.6...HEAD
[1.0]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/v1.0
[1.1]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/1.1
[1.2]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/1.2
[1.3]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/1.3
[1.4]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/1.4
[1.5]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/1.5
[1.6]: https://github.com/tfraudet/Reason-ArturiaKeylabEssential-Remote/releases/tag/1.6
