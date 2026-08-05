# Performance Plan v0.1

Status: accepted v0.1 baseline, exercised by five human-confirmed plans.

## Purpose

A performance plan answers: **What should this practice session play?**

It references a confirmed lead-sheet IR and selects tempo, count-in, form order,
chorus roles, turnaround behavior, markers, and the final stopping rule. It does
not decide voicings, instruments, MIDI notes, sounds, or Logic Pro patches.

## Boundary from the lead-sheet IR

The lead-sheet IR remains the authority for what is printed on the chart. The
performance plan may repeat, omit, or select optional chart material, but it
must not rewrite chord symbols or measure contents.

Examples:

- The Georgia IR records a parenthesized Gm7-C7 turnaround as optional.
- A continuing chorus selects that turnaround.
- A final chorus omits it and stops at Fine.

That selection belongs here, not in the lead-sheet IR.

## Top-level fields

- `plan_version`: contract version.
- `plan_id`: stable plan identifier.
- `source_ir`: relative path and expected document ID of the lead-sheet IR.
- `title`: human-facing practice-session name.
- `tempo`: fixed beta tempo and provenance of that choice.
- `meter`: inherited working meter.
- `pickup`: optional placement of a notated chart pickup in the session
  timeline.
- `count_in`: bars reserved before the first chart measure.
- `sequence`: ordered performance segments.
- `markers`: bar-aligned rehearsal markers.
- `session_summary`: calculated bar and chorus counts.
- `review`: confirmation state and unresolved choices.

## Sequence segments

Each segment contains:

- a stable `id`;
- a semantic `role` such as `head_in`, `practice_chorus`, or `head_out`;
- a reference to a named traversal in the lead-sheet IR;
- a repetition count;
- an optional-chord policy;
- an ending policy;
- a starting bar in the expanded session timeline.

The plan references form; it does not copy chord events.

## Count-in

The project default reserves two full bars before the first harmonic measure.
The performance plan selects the realization but does not specify individual
drum notes. Accepted realizations include Logic's metronome, silence, a future
click track, or a rendered drum groove.

For new practice sessions, the preferred realization is
`rendered_drum_groove`: the drum arrangement begins a playable time feel in the
two pre-roll bars and continues it into the first chorus. Piano and bass remain
silent until the first harmonic measure. Historical fixtures may retain their
original metronome realization so accepted MIDI remains reproducible.

## Pickup placement

When the source IR contains a chart-level pickup, the performance plan may place
it within the count-in without creating an additional musical measure. The
pickup object records:

- its source as `chart.pickup`;
- whether it appears only before the first form or before every form;
- its project bar and beat;
- its duration in quarter-note beats;
- whether the event is reserved for the player, rendered by a melody guide, or
  represented by a count-in cue.

For a melody-only pickup reserved for the player, accompaniment renderers remain
silent until the first full harmonic measure except for an explicitly selected
rendered drum groove. The drum pulse may coincide with the pickup beat while
piano and bass remain silent.

## Tempo

When the chart supplies no BPM, a practice tempo is a user-facing plan choice.
It must not be written back into the source IR as though it were printed.

The beta uses a fixed tempo. Tempo ramps, rubato, fermatas, and ritardandos are
deferred.

## Turnaround and ending behavior

Every segment explicitly chooses:

- `continue`: select optional turnaround material leading to the next segment;
- `final`: omit continuing turnaround material and honor the final stop.

The policy must resolve every optional group that affects form continuity.

## Markers

Markers describe musical navigation and should survive into a Standard MIDI
file when supported:

- COUNT IN
- HEAD IN
- PRACTICE CHORUS
- HEAD OUT
- FINE

Markers are session coordinates, not printed rehearsal labels.

## Validation requirements

- The referenced IR document ID must match.
- Every traversal reference must exist.
- Segment start bars must be monotonic.
- Expanded segment lengths must equal the session summary.
- The first musical segment must begin after the reserved count-in.
- A planned pickup must agree with the source IR and fit before its target form.
- All continuing segments must resolve their turnaround policy.
- The final segment must specify a final ending policy.
- Plan tempo must be positive and clearly identified as printed or selected.
- No instrument, voicing, MIDI-note, or Logic-patch fields may appear.

## Explicitly deferred

- instrument selection;
- chord voicings;
- bass and drum behavior;
- MIDI channels and note events;
- swing and humanization;
- Logic Pro patch selection;
- automation and effects;
- tempo ramps and free-time interpretation.

## Verified rendered-pre-roll result

Do You Know What It Means to Miss New Orleans is the first plan to combine all
of the following:

- a chart-level one-beat pickup;
- two pre-roll bars;
- `rendered_drum_groove` realization;
- first harmonic measure at bar 3;
- three complete 32-measure choruses;
- continuing turnarounds after the first two choruses;
- a final chorus with the turnaround omitted.

In the accepted Logic session, brush texture and timekeeping began at bar 1,
continued through the melody pickup at bar 2 beat 4, and crossed the bar-3
harmonic entrance without restarting. Piano and bass remained silent until bar
3. This verifies that pre-roll realization can vary by instrument without
changing the chart form or session coordinates.

Moonlight Serenade reuses this timing model with a longer 44-measure form. Its
three choruses begin at bars 3, 47, and 91, and the final measure lands at bar
134. This confirms that the plan model scales from the 32-bar reference form
without changing pickup or pre-roll semantics.
