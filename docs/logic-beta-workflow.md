# Logic Pro Beta Workflow

Status: verified first-use workflow for the Georgia piano beta.

## Generated artifact

`midi/georgia-on-my-mind-piano-beta.mid`

Expected contents:

- Standard MIDI File format 1;
- tempo and marker track;
- one `Piano Comping` musical track;
- 68 BPM;
- 4/4 meter;
- F major key signature;
- two silent count-in bars;
- three 32-bar forms: head in, practice chorus, head out;
- continuing turnaround on the first two forms;
- final F6 without the optional turnaround.

## Open and configure

1. In Logic Pro, choose File > Open and select the MIDI file.
2. Allow Logic to create a new project.
3. Confirm 68 BPM and 4/4 in the control-bar display.
4. Confirm COUNT IN at bar 1 and HEAD IN at bar 3.

## If the piano is silent

The first live test imported the musical region onto `GM Device 1 | Ch1`. This is
an external MIDI destination and does not generate internal audio.

1. Press Option-Command-S to create a software-instrument track.
2. Choose an acoustic piano patch from Logic's Library.
3. Drag the green `Piano Comping` MIDI region onto the new piano track.
4. Mute or remove the original `GM Device 1` track.
5. Play from bar 1.

The first two bars contain no piano notes. Leave Logic's metronome enabled if an
audible count-in is desired.

## What to evaluate

- Are all chords correct?
- Does the register sit comfortably beneath a practicing soloist?
- Are the sustained voicings too dense or too static?
- Do the turnarounds lead naturally into the next form?
- Does the final F6 feel conclusive?
- Are 68 BPM and the three-form session length useful in practice?
- Are the markers sufficient for navigation?

## Verified result

On July 16, 2026, the imported notes, tempo, meter, markers, count-in placement,
complete form, continuing turnarounds, and final ending all survived the render
and import process. After routing the region to a software piano instrument, the
full session played audibly from beginning to end.

This verifies the first complete project path:

```text
confirmed chart IR
-> performance plan
-> arrangement model
-> deterministic MIDI renderer
-> Logic software instrument
-> live practice playback
```

## Tain't verified result

Open `midi/taint-nobodys-biz-ness-if-i-do-piano-beta.mid` and use the same
software-instrument recovery steps if Logic creates a `GM Device 1` track. This
file was initially treated as an experiment. The listening pass evaluated:

- whether 80 BPM feels appropriate for “Med. Slow”;
- whether the 16-bar intro should occur only once;
- whether the optional D7 creates a natural loop after head-in and the practice
  chorus;
- whether the final head-out resolves cleanly to G without that D7;
- any generic piano voicing that is technically correct but awkward by ear.

Report awkward chords by section, measure, and beat when possible. The audit file
records selected MIDI notes, helping us decide whether each fix is chart-specific
or belongs in the generic scoring rules.

On July 17, 2026, both Georgia and Tain't were played through successfully in
Logic. Tain't's 80 BPM tempo, session form, segment balance, final resolution,
and generic voicings were accepted for the current beta. No chart-specific
voicing overrides were required.
