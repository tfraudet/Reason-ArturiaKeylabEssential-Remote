---
description: Mapping between Reason Studio players and Arturia Keylab Essential
---
# Players mapping

* [Scales & Chords](#mapping-with-scales--chords)
* [Note Echo](#mapping-with-note-echo)
* [Dual Arpeggio](#mapping-with-dual-arpeggio)
* [Drum Sequencer](#mapping-with-drum-sequencer)
* [Beat Map](#mapping-with-beat-map)
* [Bassline Generator](#mapping-with-bassline-generator)
* [Chord Sequencer](#mapping-with-chord-sequencer)
* [Quad Note Generator](#mapping-with-quad-note-generator)
* [Note Tool](#mapping-with-note-tool)
* [Random Tool](#mapping-with-random-tool)

## Mapping with Scales & Chords

![ScalesAndChords](./images/ScalesAndChords.png)

The first line of the Arturia Keyboard LCD should display "Scales & Chords" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Encoder 1 | Key |  |
| Encoder 2 | Scale |  |
| Encoder 3 | Notes |  |
| Encoder 4 | Inversion |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Note Echo

![NoteEcho](./images/NoteEcho.png)

The first line of the Arturia Keyboard LCD should display "Note Echo" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Encoder 1 | Step Length Synced |  |
| Encoder 2 | Repeats |  |
| Encoder 3 | Velocity |  |
| Encoder 4 | Pitch |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Dual Arpeggio

![DualArpeggio](./images/DualArpeggio.png)

The first line of the Arturia Keyboard LCD should display "Dual Arpeggio" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Encoder 1 | Low Key 1 |  |
| Encoder 2 | High Key 1 |  |
| Encoder 3 | Rate 1 |  |
| Encoder 4 | Octaves 1 |  |
| Encoder 5 | Direction 1 |  |
| Encoder 6 | Shift Step 1 |  |
| Encoder 7 | Transpose 1 |  |
| Encoder 8 | Gate Length 1 |  |
| Fader 1 | Low Key 2 |  |
| Fader 2 | High Key 2 |  |
| Fader 3 | Rate 2 |  |
| Fader 4 | Octaves 2 |  |
| Fader 5 | Direction 2 |  |
| Fader 6 | Shift Step 2 |  |
| Fader 7 | Transpose 2 |  |
| Fader 8 | Gate Length 2 |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Drum Sequencer

![DrumSequencer](./images/DrumSequencer.jpg)

The first line of the Arturia Keyboard LCD should display "Drum Sequencer" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Master pan | Pattern Select |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Beat Map

![BeatMap](./images/BeatMap.png)

The first line of the Arturia Keyboard LCD should display "BeatMap" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Encoder 1 | Kick Density |  |
| Encoder 2 | Snare Density |  |
| Encoder 3 | Kick Mirror Velocity |  |
| Encoder 4 | Snare Mirror Velocity |  |
| Encoder 5 | Hat Density |  |
| Encoder 6 | Perc Density |  |
| Encoder 7 | Hat Mirror Velocity |  |
| Encoder 8 | Perc Mirror Velocity |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Bassline Generator

![BasslineGenerator](./images/BasslineGenerator.png)

The first line of the Arturia Keyboard LCD should display "Bassline (Pn)" with n between 1 to 8 depending on the pattern selected in Reason, and the second one, the name of the selected patch.

The faders and encoders always control the pattern selected in Reason. Select it with the Part1 and Part2 buttons, with the master pan or in Reason.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Master pan | Pattern Select |  |
| Fader 1 | Pattern n OnBeat Velocity | n is the selected pattern |
| Fader 2 | Pattern n OnBeat Note Length | n is the selected pattern |
| Fader 3 | Pattern n OnBeat Variator Amount | n is the selected pattern |
| Fader 4 | Pattern n OnBeat Variator Shape | n is the selected pattern |
| Fader 5 | Pattern n OffBeat Velocity | n is the selected pattern |
| Fader 6 | Pattern n OffBeat Note Length | n is the selected pattern |
| Fader 7 | Pattern n OffBeat Variator Amount | n is the selected pattern |
| Fader 8 | Pattern n OffBeat Variator Shape | n is the selected pattern |
| Encoder 1 | Pattern n OnBeat Source | n is the selected pattern |
| Encoder 2 | Pattern n OffBeat Source | n is the selected pattern |
| Encoder 3 | Pattern n Steps | n is the selected pattern |
| Encoder 4 | Pattern n Rate | n is the selected pattern |
| Encoder 5 | Pattern n Shuffle | n is the selected pattern |
| Encoder 6 | Pattern n Shift | n is the selected pattern |
| Encoder 7 | Pattern n Root Note | n is the selected pattern |
| Encoder 8 | Pattern n Note Range | n is the selected pattern |
| Left arrow | On |  |
| Part1 / Next| Pattern Select | Next pattern |
| Part2 / Prev| Pattern Select | Previous pattern |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Chord Sequencer

![ChordSequencer](./images/ChordSequencer.png)

The first line of the Arturia Keyboard LCD should display "Chord Seq (A)" or "Chord Seq (B)" depending which variation is active, and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Master pan | Pattern Select |  |
| Fader <1-8> | P<1-8> Velocity Adjust | When "A" variation is active |
| Fader <1-8> | P<1-8> Remove Bass Below Note | When "B" variation is active |
| Encoder <1-8> | P<1-8> Humanize Velocity | When "A" variation is active |
| Encoder <1-8> | P<1-8> Humanize Timing | When "B" variation is active |
| Left arrow | On |  |
| Jog Wheel | Octave Shift | when "Cat/Char" is selected |
| Part1 / Next| Keyboard Shortcut Variations | To switch between "A" and "B" variations |
| Part2 / Prev| Keyboard Shortcut Variations | To switch between "A" and "B" variations |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Quad Note Generator

![QuadNoteGenerator](./images/QuadNoteGenerator.png)

The first line of the Arturia Keyboard LCD should display "Quad Note (Ln)" with n between 1 to 4 depending which variation is active, and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Master fader | Master Vary |  |
| Master pan | Base Key |  |
| Fader 1 | Line n Velocity | When "Ln" variation is active |
| Fader 2 | Line n Note Length | When "Ln" variation is active |
| Fader 3 | Line n Pitch Range Up | When "Ln" variation is active |
| Fader 4 | Line n Pitch Range Down | When "Ln" variation is active |
| Fader 5 | Line n Pitch Vary | When "Ln" variation is active |
| Fader 6 | Line n Rhythm Vary | When "Ln" variation is active |
| Fader 7 | Line n Velocity Vary | When "Ln" variation is active |
| Fader 8 | Line n Note Length Vary | When "Ln" variation is active |
| Encoder 1 | Line n Rate | When "Ln" variation is active |
| Encoder 2 | Line n Steps | When "Ln" variation is active |
| Encoder 3 | Line n Rhythm Pattern | When "Ln" variation is active |
| Encoder 4 | Line n Rhythm Shift | When "Ln" variation is active |
| Encoder 5 | Line n Rhythm Bias | When "Ln" variation is active |
| Encoder 6 | Line n Pitch Spread | When "Ln" variation is active |
| Encoder 7 | Line n Pitch Offset | When "Ln" variation is active (lines 2 to 4 only) |
| Encoder 8 | Output Octave |  |
| Left arrow | Line n On | When "Ln" variation is active |
| Part1 / Next| Keyboard Shortcut Variations | To select the line 1 to 4 variation |
| Part2 / Prev| Keyboard Shortcut Variations | To select the line 1 to 4 variation |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Note Tool

![NoteTool](./images/NoteTool.png)

The first line of the Arturia Keyboard LCD should display "Note Tool" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Fader 1 | Low Key |  |
| Fader 2 | High Key |  |
| Fader 3 | Low Velocity |  |
| Fader 4 | High Velocity |  |
| Encoder 1 | Pitch Offset |  |
| Encoder 2 | Octave Offset |  |
| Encoder 3 | Velocity Offset |  |
| Encoder 4 | Note Length |  |
| Encoder 5 | Max Notes |  |
| Left arrow | On |  |
| Right arrow | Hold On |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |

## Mapping with Random Tool

![RandomTool](./images/RandomTool.png)

The first line of the Arturia Keyboard LCD should display "Random Tool" and the second one, the name of the selected patch.

| Arturia Keyboard surface | Reason Command | Comment |
| -------------------------- | -------------- | ----------------------- |
| Master fader | Random Chance (Synced) | when the random sections are synced |
| Master pan | Conditional Steps |  |
| Fader 1 | Probability |  |
| Fader 2 | Random Pitch Chance | when the random sections are not synced |
| Fader 3 | Random Velocity Chance | when the random sections are not synced |
| Fader 4 | Random Length Chance | when the random sections are not synced |
| Encoder 1 | Random Pitch Mode |  |
| Encoder 2 | Random Octaves |  |
| Encoder 3 | Random Semitones |  |
| Encoder 4 | Random Velocity Mode |  |
| Encoder 5 | Random Velocity Offset |  |
| Encoder 6 | Random Length Mode |  |
| Encoder 7 | Random Length Min |  |
| Encoder 8 | Random Length Max |  |
| Left arrow | On |  |
| Right arrow | Conditional On |  |
| Jog Wheel | Select Previous/Next Preset | when "Preset" is selected |
