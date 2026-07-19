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

## Street of Dreams listening pass

Open `midi/street-of-dreams-piano-beta.mid` and route the region to a software
piano instrument if Logic initially creates an external `GM Device 1` track.
The plan and arrangement remain `partially_confirmed` until this pass.

Listen for:

- whether 68 BPM feels appropriate for the printed “Ballad” direction;
- whether three complete 32-measure choruses are useful in practice;
- whether each chorus correctly takes the first ending on its first internal
  pass and the second ending on its second internal pass;
- whether the required first-ending C7 and continuing optional second-ending C7
  both lead naturally back to F9;
- whether the head-out omits the optional C7 and resolves cleanly to E-flat 6;
- whether `Fm9/Bb` sounds clear with B-flat in the bass and the chord root
  omitted under the four-note ceiling;
- any other generic voicing that is awkward despite matching the printed chord.

## Street of Dreams bass-guide pass

Open `midi/street-of-dreams-bass-guide-beta.mid` as a separate Logic project for
the first audition. If it imports onto `GM Device 1`, create a software-instrument
track, move the `Bass Guide` region onto it, and choose an upright or acoustic
bass patch from the Library.

This file intentionally contains no piano. Listen for:

- whether the low register is clear on the selected bass patch;
- whether each sustained note changes exactly with the printed harmony;
- whether B-flat, rather than F, sounds under every `Fm9/Bb`;
- whether the first-ending C bass leads naturally into the repeated F;
- whether the optional final C bass works between continuing choruses;
- whether the final head-out stops on E-flat without the optional C;
- whether the stronger practice-chorus velocity is useful or distracting;
- whether sustained structural notes are sufficiently useful to validate the
  bass layer before introducing a rhythmic pulse.

Do not combine this region with piano yet. The bass-only pass is designed to
make register, timing, and pitch-policy problems unmistakable.

### Two-feel comparison

After hearing the sustained guide, open
`midi/street-of-dreams-bass-two-feel-beta.mid` with the same bass patch. Compare
it directly with v0.1 rather than judging it as a finished walking line.

The two-feel should:

- sit somewhat higher on the instrument;
- state roots or slash basses on every authoritative harmony change;
- add a fifth on beat 3 only when the measure contains one printed chord;
- leave two-chord measures unchanged on beats 1 and 3;
- add no chromatic approaches or walking notes;
- hold E-flat as the unembellished final bass note.

Evaluate whether the added beat-3 motion supplies useful pulse without becoming
mechanical, and whether the raised register blends more naturally with piano.

### Phrase-transition comparison

After accepting the two-feel, audition
`midi/street-of-dreams-bass-phrase-transitions-beta.mid` through the same bass
patch. V0.3 should sound identical to v0.2 except at curated phrase endings,
where one new quarter note appears on beat 4 and approaches the following root
chromatically from below.

Listen especially at:

- C7 leading into F9 after common measures 4 and 12;
- E-flat 7 leading into A-flat 6 after common measure 8;
- first-ending C7 leading into the repeated F9;
- second-ending C7 leading into a new chorus;
- the final E-flat, which must remain free of an added approach.

The question is not yet whether the line resembles a complete bassist. Decide
whether activity limited to phrase boundaries creates forward motion while
preserving the spacious two-feel elsewhere.

On July 18, 2026, all three Street of Dreams bass versions played successfully
in Logic. The raised two-feel was a clear improvement over the sustained guide,
and the phrase-transition version was preferred by a wide margin. V0.3 is now
the human-confirmed default for future bass arrangements. Swung-eighth pickups
and longer walking transitions remain separate future experiments.

## Street of Dreams brush-drums pass

Open `midi/street-of-dreams-brush-drums-beta.mid` and move the `Brush Drums`
region onto a software-instrument track using Drum Kit Designer's `Speakeasy`
patch with GM input mapping.

V0.1 contains only:

- one held half-note-circle event per 32-bar chorus;
- soft pedal-hi-hat closures on beats 2 and 4;
- a modest velocity increase in the practice chorus.

It deliberately contains no kick, fills, rimshots, foot splashes, closed-hi-hat
detail, ride, crashes, or humanization.

Listen first with drums soloed to verify that the circle continues through each
chorus and restarts cleanly at bars 35 and 67. Then combine it with the accepted
piano and phrase-transition bass. Evaluate whether the brush texture is smooth,
whether the pedal hi-hat is audible but unobtrusive, whether the practice chorus
grows naturally, and whether the final release is clean.

### Expanded brush-drums comparison

After hearing the minimal brush foundation, audition
`midi/street-of-dreams-brush-drums-expanded-beta.mid` through the same Speakeasy
track. V0.2 deliberately takes a larger musical position:

- smooth half-note circles frame the performance;
- the practice chorus changes to more active quarter-note circles;
- a very soft kick feathers beats 1 and 3;
- pedal hi-hat continues on 2 and 4 except where a phrase color replaces it;
- swung closed-hi-hat pickups, foot splashes, and rimshots distinguish different
  harmonic arrivals;
- the final bar receives one restrained rimshot accent;
- the final ending receives no turnaround fill.

First solo the drums and confirm that every mapped voice triggers correctly.
Then listen with piano and phrase-transition bass. Evaluate the overall arc,
whether the kick is felt rather than foregrounded, whether the practice chorus
opens up convincingly, whether phrase colors feel earned, and whether the final
accent helps or distracts.

### Strong brush-drums comparison

Use `midi/street-of-dreams-brush-drums-strong-beta.mid` as the final exploratory
comparison before choosing a preferred baseline. V0.3 concentrates its added
strength in the practice chorus:

- a full swung closed-hi-hat time pattern;
- four-beat feathered kick rather than half-note kick;
- a stronger quarter-note-circle texture;
- rimshot-plus-swung-note phrase pickups;
- a more assertive final rimshot.

The head-in and head-out remain substantially more spacious, so the session has
a visible dynamic arc. Compare v0.2 and v0.3 through the same Speakeasy patch at
the same track volume. Decide whether v0.3 crosses into crowding, or whether its
practice chorus finally feels like a rhythm section actively supporting a
soloist.

On July 19, 2026, v0.3 played successfully with the accepted Street of Dreams
piano and bass tracks and was selected as the preferred drum arrangement by a
wide margin. The stronger practice-chorus time, feathered kick, phrase colors,
rimshot pickups, and final accent produced the desired full-band result. V0.3 is
now the human-confirmed ballad-brush baseline.
