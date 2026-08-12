# Bass Guide Arrangement v0.1

Status: human-confirmed phrase-aware baseline through v0.3.

## Purpose

The bass guide tests whether an independent monophonic renderer can consume the
same confirmed lead-sheet IR and performance plan as the piano renderer. It is a
structural bass foundation, not an idiomatic walking line.

## Pitch policy

- Use the printed slash bass when a normalized chord contains one.
- Otherwise use the chord root.
- Choose the lowest available instance in the configured E1-C3 range.
- Emit exactly one pitch at each authoritative chord onset.
- Do not infer inversions or add approach, passing, enclosure, or pedal tones.

`Fm9/Bb` therefore produces B-flat, not F. The bass renderer does not need to
understand the complete chord quality to identify its authoritative bass target.

## Rhythm policy

- Trigger at every performed chord event.
- Sustain until 1/64 note before the next event.
- Respect beat-3 and beat-4 harmonic changes.
- Emit nothing during reserved count-in bars.
- Do not repeat quarter-note pulses or create walking rhythm in v0.1.

## Diagnostic workflow

The first deliverable is bass-only MIDI. This isolates pitch, register, timing,
form, and Logic instrument selection from interactions with piano voicings. Only
after the bass-only result is accepted should a combined piano-and-bass export be
introduced.

## Acceptance criteria

- One monophonic musical track named `Bass Guide`.
- One bass onset per selected performed chord event.
- Slash bass takes precedence over chord root.
- Optional turnaround policies match the performance plan.
- No notes during the count-in.
- Every pitch remains inside the configured range.
- No overlapping or stuck notes.
- Tempo, meter, markers, and session length match the performance plan.
- Identical inputs produce byte-identical MIDI.

## Explicitly deferred

- walking quarter notes;
- repeated root pulses;
- fifths and octave movement;
- chromatic or diatonic approach notes;
- voice-leading optimization;
- interaction with piano root omission;
- combined multi-track export;
- articulation and velocity humanization.

## v0.2 two-feel experiment

The next renderer mode preserves all v0.1 authoritative targets and adds one
constrained musical behavior:

- In a one-chord measure, play the authoritative root or slash bass on beat 1
  and the chord's perfect fifth on beat 3.
- In a two-chord measure, play the two authoritative bass targets as printed;
  do not add extra notes.
- In the final measure, hold the final root and do not generate a fifth.
- Choose voice-led octaves inside E1-C3 while preferring A1-C3, rather than
  always selecting the lowest available pitch.

The original `sustain_to_next_chord` mode and its v0.1 output remain reproducible.
The two-feel adds no chromatic approaches, walking logic, substitutions, or
harmonic interpretation beyond identifying a perfect fifth from the chord root.

The Street of Dreams two-feel was played with piano in Logic and accepted as a
clear musical improvement over the sustained guide. It is the human-confirmed
baseline for subsequent bass experiments.

## v0.3 phrase-transition experiment

Phrase-aware activity is represented in the bass arrangement, not the
lead-sheet IR. V0.3 retains the complete accepted two-feel and adds explicitly
declared transition windows at selected source-measure boundaries.

The first transition vocabulary is deliberately singular: one quarter-note
chromatic approach from below on beat 4, resolving to the next authoritative
root or slash bass on beat 1. The renderer only adds the note when a next
authoritative event exists, so the final E-flat remains unembellished.

Street of Dreams initially tests transitions after `common-04`, `common-08`,
`common-12`, the first ending, and the continuing second ending. Walking lines,
multi-note approaches, and swung-eighth pickups remain deferred until this
minimal phrase-aware behavior is auditioned.

The complete v0.3 line subsequently played successfully with piano in Logic and
was preferred over both earlier versions. Its phrase-boundary choices,
chromatic-below vocabulary, raised register, form behavior, and final resolution
are human-confirmed. V0.3 is therefore the recommended bass baseline for new
arrangements; v0.1 remains the diagnostic mode and v0.2 the no-approach fallback.

## New Orleans validation

Do You Know What It Means to Miss New Orleans demonstrates that expressiveness
can scale through arrangement data without adding a new renderer version. Its
accepted v0.3 line uses the same single `chromatic_below_quarter` vocabulary as
Street of Dreams but declares eleven transition windows, producing 39 phrase
approaches across the three-chorus session.

The result retains:

- authoritative roots at every chord event;
- beat-3 fifths in eligible one-chord measures;
- silence during the drum pre-roll;
- no continuous walking;
- monophonic output;
- a voice-led A1-B2 preferred register;
- a grounded final C2.

The first audit selected an upper C3 for the final note. Reducing the
arrangement's preferred upper limit from MIDI 48 to 47 preserved the available
range while guiding the voice-leading policy to C2. This is preferred to a
hard-coded final-note override because it records a reusable musical preference.

## Moonlight Serenade validation

Moonlight Serenade applies the accepted v0.3 model to a 44-measure form with
several three-chord measures. Twelve transition windows produce 48 chromatic
approaches across the session, but no approach is added where printed harmony
already changes on beat 4. The line therefore preserves the chart's
Gm-Gdim-Gm events on beats 1-2-4 without competing generated motion.

The structural audit reports 334 monophonic onsets, 250 authoritative targets,
36 generated beat-3 fifths, 48 phrase approaches, twelve slash-bass onsets, and
a MIDI 33-45 range. Bass begins at bar 3 after the drum pre-roll and ends on F2
(MIDI 41) at bar 134. The complete trio played successfully in Logic, and the
transition density, register, and final resolution were accepted by ear.

## Georgia Trio Edition validation

Georgia applies the accepted v0.3 model while protecting its printed slash-bass
motion. No generated approach is inserted into the D-C-sharp-C descent or after
a printed beat-4 chord. Eight source-measure windows create thirty chromatic
approaches elsewhere at structural arrivals.

The audit reports 229 monophonic onsets, 190 authoritative targets, nine
generated fifths, thirty approaches, 24 slash-bass onsets, and a MIDI 33-45
range. Bass begins at bar 3 and ends on F2 at Fine. The complete trio played
successfully in Logic, and its approach density, slash-bass motion, register,
and ending were accepted by ear.

## Tain't Trio Edition provisional application

Tain't applies the accepted v0.3 two-feel to its written intro and three head
passes. Eleven declared source-measure windows generate approaches into selected
four-bar arrivals while authoritative slash basses remain primary. The final
continuing window produces an approach only when a following head actually
exists, leaving the final G unembellished.

The structural audit reports 149 monophonic onsets, 106 authoritative targets,
21 generated fifths, 22 phrase approaches, twelve slash-bass onsets, and a MIDI
33-45 range. Bass is silent through bars 1-2, begins at bar 3, and ends on G2
at bar 66. Musical acceptance remains pending a complete Logic playthrough.

## Supportive root two-feel v0.4

Teacher feedback identified two linked improvements: reduce bass level and make
the note choices function more consistently as foundation. Bass v0.4 therefore
adds an arrangement-selectable `two_feel_root_root` mode without changing the
accepted v0.1-v0.3 outputs.

Its baseline behavior is:

- quieter segment velocities than the earlier phrase-transition model;
- every printed harmonic onset receives its authoritative root or slash bass;
- an eligible one-chord measure repeats the root on beat 3 rather than adding
  the fifth;
- automatic fifths, chromatic approaches, and walking are disabled;
- an explicitly continued chord is not attacked again;
- if a following bar continues the same chord, the preceding beat-3 root pulse
  is suppressed so a long final cadence can sustain naturally.

`A Nightingale Sang in Berkeley Square` is the accepted first fixture. Its
56/62/56 velocity arc produces 228 monophonic events across 116 project bars:
225 authoritative root events, three generated beat-3 roots, no fifths, and no
approaches. The final E-flat sounds at bar 115 beat 1 and sustains through bar
116. Its quieter balance, root-predominant simplicity, register, and final
sustain were accepted in a complete Logic trio playthrough. This model remains
an alternative to the more expressive v0.3 phrase-transition style rather than
a replacement for it.

## Validation contract

`templates/bass-arrangement.schema.json` validates arrangement shape, supported
versions, renderer and rhythm compatibility, track configuration, pitch fields,
transition vocabulary, segment data, and review state.

The renderer also performs semantic validation before generating MIDI:

- the arrangement must reference the supplied performance plan;
- the arrangement must cover exactly the plan's segment IDs;
- configured and preferred ranges must be nested and valid MIDI ranges;
- v0.3 must contain transition windows, while earlier versions must not;
- every transition source must resolve to a real IR measure ID;
- transition source IDs must be unique;
- every transition pattern must belong to the supported vocabulary.

Render-time checks additionally enforce monophony, count-in silence, note range,
contiguous session structure, summary arithmetic, and deterministic output.

The renderer expands both `performance.performed_order` and whole named-section
references such as `sections.intro`. Regression renders of the accepted Street,
New Orleans, and Moonlight bass fixtures remained byte-identical after this
traversal support was generalized.
