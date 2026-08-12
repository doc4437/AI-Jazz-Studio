# Piano Comping Arrangement v0.1

Status: human-confirmed minimal beta arrangement baseline.

## Purpose

This model answers: **How should one piano track realize the selected performance
plan?**

Despite the name, v0.1 is intentionally closer to a dependable chord-guide track
than an idiomatic jazz pianist. Reliability, audible harmony, form verification,
and easy Logic inspection take priority over stylistic sophistication.

## Inputs

- one schema-valid, human-confirmed lead-sheet IR;
- one reviewed performance plan;
- a deterministic variation seed;
- no melody data.

## Output contract

The first renderer produces one Standard MIDI track:

- track name: `Piano Comping`;
- MIDI channel: 1;
- no embedded program change;
- no automatic Logic patch selection;
- no melody notes;
- no bass or drum tracks;
- no notes during reserved count-in bars;
- chord notes aligned to the performance-plan timeline.

Logic assigns or suggests an initial instrument when opening the MIDI file. The
user may then select an acoustic piano patch.

## Voicing policy

For every authoritative chord event:

1. Include the root because no bass track exists yet.
2. Include the third when the chord defines one.
3. Include the seventh when the chord defines one.
4. Include the sixth for sixth chords.
5. Include altered chord tones explicitly printed in the symbol.
6. Add the fifth only when needed for clarity or voicing completeness.
7. Do not invent ninths, elevenths, or thirteenths not present in the chart.

The beta normally targets three or four notes per chord. It may use five when a
single printed symbol contains five defining tones that should not be silently
dropped, as in `C7b9#5`.

## Register and voice leading

- Lowest allowed note: C3 (MIDI 48).
- Highest allowed note: C6 (MIDI 84).
- Preferred center: C4 through C5.
- Avoid crossing voices.
- Prefer common tones.
- Choose the nearest valid inversion from the previous voicing.
- Avoid moving any upper voice more than seven semitones when a closer valid
  solution exists.
- Avoid duplicate roots unless required for a clear final sonority.

## Rhythm policy

- Trigger one voicing at every chord-event onset.
- Hold it until immediately before the next chord event.
- In one-chord measures, hold through the measure.
- In two-chord measures, change on beats 1 and 3.
- In three-chord measures, honor the printed event positions; current fixtures
  include both beats 1-3-4 and beats 1-2-4.
- Use no anticipations, syncopation, swing displacement, or fills in v0.1.
- Leave a 1/64-note release gap before the next chord to prevent overlapping
  notes. At 480 pulses per quarter note this equals 30 ticks.

## Segment behavior

### Head in

- Velocity target: 64.
- Plain sustained chord guide.
- Continuing turnaround selected by the performance plan.

### Practice chorus

- Velocity target: 72.
- Same rhythmic policy, slightly stronger dynamic level.
- Continuing turnaround selected by the performance plan.

### Head out

- Velocity target: 64.
- Same rhythmic policy.
- Omit the optional final Gm7-C7 turnaround.
- Hold the final F6 through the last measure.

## Determinism

The renderer must produce identical notes, timing, and velocities from identical
IR, performance plan, arrangement model, and seed. Variation is reserved for a
later version.

Working seed: `4437`.

## Generic engine and chart overrides

The renderer now has two deliberately separate voicing paths:

1. A generic chord-symbol interpreter builds root-inclusive candidate voicings
   from normalized harmony, then scores register, common tones, and movement
   from the preceding voicing.
2. An arrangement may provide sparse, exact MIDI-note overrides for chords whose
   voicing has been deliberately chosen or accepted by ear.

The generic path supports the normalized qualities across the five golden
fixtures: major and minor triads, dominant and major sevenths, minor sevenths,
minor ninths, half-diminished and diminished sevenths, major and minor sixths,
major ninths, diminished triads, altered dominants (`7b9`, `7#5`, `7b9#5`),
dominant suspensions, ninth and thirteenth chords, and slash basses.

When a separately printed slash bass would push a ninth chord beyond the
four-note beta ceiling, the slash bass remains mandatory and the chord root may
be omitted before any defining third, seventh, alteration, or ninth. Street of
Dreams introduced the first such case: `Fm9/Bb` is voiced as B-flat in the bass
with A-flat, E-flat, and G above it.

Georgia retains exact overrides for every chord symbol in its accepted beta.
This makes it a regression fixture: the generic renderer must reproduce its MIDI
byte-for-byte. Tain't, Street of Dreams, and Do You Know What It Means to Miss
New Orleans use no chart-specific overrides.

## Logic workflow

Use `docs/logic-beta-workflow.md` for the current multi-track import and routing
procedure. Piano remains silent during the two pre-roll bars even when drums
provide a rendered count-in groove.

## Acceptance criteria

- Exactly one musical MIDI track.
- No notes during count-in bars.
- Every performed chord event has one corresponding voicing onset.
- No annotation-layer symbols are rendered.
- No optional final turnaround appears in the head-out segment.
- All notes stay inside the declared register.
- No stuck or overlapping notes at chord boundaries.
- Markers and tempo match the reviewed performance plan.
- Reopening the same MIDI produces the same structure.

## First live-test result

Verified in Logic Pro on July 16, 2026:

- Format 1 MIDI opened successfully.
- Tempo imported at 68 BPM and meter at 4/4.
- COUNT IN and HEAD IN markers were visible at their expected bars.
- Chord notes were visible in the imported region.
- Initial silence was caused by external MIDI routing, not missing note events.
- Moving the region from `GM Device 1` to a software piano instrument restored
  audible playback.
- The entire session played successfully.

## Second-chart validation

Tain't Nobody's Biz-ness If I Do is the first generic-voicing test. Its current
performance plan and arrangement are now `human_confirmed`:

- the source harmony and form remain human-confirmed in the IR;
- 80 BPM was accepted as the practice tempo after listening;
- the intro/head-in/practice-chorus/head-out session shape played successfully;
- the generic chord voicings sounded appropriate for the current beta.

This validates the generic engine on a chart with no voicing overrides while
retaining Georgia as the byte-identical chart-specific regression fixture.

## Additional generic validation

Street of Dreams and Do You Know What It Means to Miss New Orleans both played
successfully using the generic engine with empty override maps. New Orleans
specifically verified:

- `G7#5` with its printed alteration retained;
- `D#dim7` without special-case spelling logic;
- voice leading through A-flat and G-major tonal regions;
- a clean final `C6`;
- a 62/74/66 three-chorus dynamic arc at 96 BPM.

The accepted trio playback also showed that sustained piano can remain musical
when bass and drums provide forward motion. Rhythmic piano comping remains an
optional next layer rather than a correction required by the current baseline.

## Moonlight Serenade validation

Moonlight Serenade extends the generic engine without exact chart overrides.
Automated regression coverage verifies `Fmaj9`, `Gdim`, `Eb13`, `D7sus4`,
`C7b9#5`, and `Cm6/Eb`. The combined altered dominant uses five notes so its
root, third, sharp fifth, minor seventh, and flat ninth all remain present.

The accepted render contains 250 chord onsets across 134 project bars, begins
at bar 3 after the rendered-drum pre-roll, and ends on Fmaj9 at bar 134. The
complete trio played successfully in Logic, and the expanded generic voicings
were accepted without chart-specific overrides.

## Georgia Trio Edition validation

Georgia's original override-based piano MIDI remains frozen as the first live
Logic regression fixture. The Trio Edition renders the same accepted harmony
and 68 BPM form with an empty override map, producing a separately named MIDI
file for direct listening comparison.

The generic render contains the same 190 chord onsets and 733 note-ons across
98 bars, but its voicing choices and track identity differ from the legacy
file. The complete trio played successfully in Logic, and the generic piano's
brighter register and dynamic arc were accepted by ear.

## Tain't Trio Edition provisional comparison

Tain't's original accepted piano and the Trio Edition both use the generic
engine with no exact overrides. The new render keeps the same 80 BPM harmony
and 66-bar coordinates while isolating a trio track name, played-pre-roll plan,
and four-part dynamic arc: soft intro, restrained head-in, stronger practice
chorus, and settled head-out.

The structural audit reports 106 chord onsets and 397 note-ons. Piano remains
silent through bars 1-2, begins with the written intro at bar 3, and ends on G
at bar 66. Musical acceptance remains pending a complete Logic playthrough.

## Nightingale validated vocabulary expansion

`A Nightingale Sang in Berkeley Square` adds `6add9` and `9sus4` to the generic
voicing vocabulary. Printed `Eb6/9` is normalized to `Eb6add9`, preventing its
quality slash from being misread as an inversion; the five-note voicing retains
root, third, fifth, sixth, and upper ninth. `Db9sus4` retains root, suspension,
minor seventh, and ninth.

The accepted render contains 225 chord onsets and 909 piano note-ons across
116 bars. The final `Eb6add9` sounds at bar 115 and sustains through bar 116
without being reattacked. The generic voicings and three-chorus dynamic arc
were accepted in a complete Logic trio playthrough at 72 BPM.

## Explicitly deferred

- idiomatic syncopated comping;
- swing and humanization;
- rootless voicings;
- trio-aware root omission and coordinated rhythmic interaction;
- substitutions and added extensions;
- fills and anticipations;
- pedal-controller data;
- tempo automation;
- Logic patch and effects automation.
