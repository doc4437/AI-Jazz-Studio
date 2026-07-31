# Logic Pro Practice-Session Workflow

Status: verified multi-track workflow for independent piano, bass, and drum MIDI.

## Expected deliverables

A complete session may contain three independent Standard MIDI files:

- `Piano Comping`
- `Bass Phrase Transitions`
- `Brush Drums`

Each file carries the same tempo, meter, key signature, markers, session length,
and performance-plan timeline. Keeping the instruments separate makes routing,
auditioning, replacement, and debugging straightforward.

## Project coordinates

New sessions normally reserve two project bars before the chart begins:

```text
bar 1       pre-roll begins
bar 2       pre-roll continues; a melody pickup may occur here
bar 3       first full harmonic measure
```

For plans using `rendered_drum_groove`, the drum file begins at bar 1 and flows
into bar 3 without restarting. Piano and bass remain silent until bar 3. Logic's
metronome may be disabled once the played pre-roll provides a sufficient cue.

Historical fixtures may use Logic's metronome instead. Do not rewrite an
accepted historical performance plan merely to adopt the newer default.

## Import and route the tracks

1. Open the first MIDI file in Logic Pro and allow Logic to create a project.
2. Confirm that the imported tempo, meter, and markers match the performance
   plan.
3. Add the remaining MIDI files to the same project without changing their
   starting coordinates.
4. Place each MIDI region on its own software-instrument track.
5. Keep all regions aligned at bar 1, including regions whose musical notes do
   not begin until bar 3.

Suggested patches:

- piano: an acoustic-piano software instrument;
- bass: an upright or acoustic-bass software instrument;
- drums: Drum Kit Designer's `Speakeasy` patch using GM input mapping.

The MIDI files do not embed program changes. Patch selection remains a Logic
session decision.

## If an imported track is silent

Logic may initially route an imported MIDI region to an external
`GM Device 1 | Ch1` destination, which produces no internal audio.

1. Press Option-Command-S to create a software-instrument track.
2. Select the intended patch from Logic's Library.
3. Drag the imported MIDI region onto the software-instrument track.
4. Mute or remove the external MIDI track.
5. Play from bar 1.

This recovery path was first verified with the Georgia piano beta and remains
applicable to piano, bass, and drum imports.

## Listening sequence

For a new arrangement, audition in layers:

1. Piano alone: confirm harmony, register, form, turnarounds, and final chord.
2. Bass alone: confirm targets, register, monophony, approaches, and final root.
3. Drums alone: confirm mapped articulations, pre-roll, pulse, phrase colors,
   segment arc, and final release.
4. Full trio: confirm balance, space for the player, chorus contrast, and the
   complete ending.

An individual arrangement remains provisional until the relevant listening pass
succeeds. Structural validity alone does not make it human-confirmed.

## What to evaluate

- Does the pre-roll communicate tempo and feel before the entrance?
- If the chart has a pickup, is its project position obvious?
- Do all tracks reach bar 3 together?
- Are internal repeats and alternate endings traversed correctly?
- Do continuing turnarounds lead naturally into the next chorus?
- Does the final chorus omit the turnaround and resolve cleanly?
- Does the practice chorus grow without crowding the practicing musician?
- Does the bass remain grounded while still creating forward motion?
- Are drum fills tied to musical phrase boundaries?
- Do markers make navigation easy?

## Verified milestones

### Georgia on My Mind

Established the first complete chart-IR to performance-plan to piano-MIDI to
Logic path. It also established the external-`GM Device 1` recovery procedure.

### Tain't Nobody's Biz-ness If I Do

Validated the generic piano engine without chart-specific overrides and
confirmed the intro/head/practice/head-out traversal at 80 BPM.

### Street of Dreams

Validated three independent instruments in Logic:

- generic sustained piano;
- raised-register two-feel bass with phrase approaches;
- calibrated Speakeasy brush drums.

The v0.3 strong brush version and v0.3 phrase-transition bass became the
preferred baselines for subsequent ballad arrangements.

### Do You Know What It Means to Miss New Orleans

Validated the complete 96 BPM three-chorus trio workflow with:

- a melody-only pickup at bar 2, beat 4;
- a two-bar rendered drum pre-roll;
- continuous brush texture across the bar-3 entrance;
- generic piano voicing with no chart-specific overrides;
- a denser but still non-walking bass line;
- continuing turnarounds after choruses one and two;
- a clean final C6/C2 resolution.

The full piano, bass, and drum pass was accepted in Logic. This is the current
reference workflow for new sessions.
